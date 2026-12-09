import 'dart:async';

import 'package:sesame_notes/shared/providers/accounting_repositories.dart';
import 'package:drift/drift.dart' show BooleanExpressionOperators; // & 表达式运算符
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sesame_notes/infrastructure/api/api_client_provider.dart';
import 'package:sesame_notes/shared/providers/database_providers.dart';
import 'package:sesame_notes/shared/providers/cloud_ledger_download_providers.dart';
import 'package:sesame_notes/core/storage/shared_preferences_provider.dart';
import 'package:sesame_notes/infrastructure/account/auth_session.dart';
import 'package:sesame_notes/infrastructure/account/jwt_expiry.dart';
import 'package:sesame_notes/infrastructure/account/secure_account_store.dart';
import 'package:sesame_notes/core/logging/logger_service.dart';
import 'package:sesame_notes/features/auth/application/account_providers.dart';
import 'package:sesame_notes/shared/providers/realtime_providers.dart';
import 'package:sesame_notes/shared/providers/sync_state_providers.dart';
import 'package:sesame_notes/shared/providers/sync_providers.dart';
import 'package:sesame_notes/shared/services/seed_service.dart';
import 'package:sesame_notes/data/repositories/support/category_clone.dart';
import 'package:sesame_notes/data/repositories/support/category_scope.dart';
import 'package:sesame_notes/sync/storage/orphan_sync_changes.dart';

/// 账号切换协调器：登录/注册候选凭证的唯一提交点。
///
/// 设计意图（两阶段提交）：
/// 1. `AuthService.login/register` 只返回候选会话，不写安全存储；
/// 2. 本协调器清理设备上其他账号域的残留后，原子写 ActiveCredential 并 signIn；
/// 3. 跨账号登录丢弃旧域未推送变更，同账号重新登录完整保留离线续推数据；
/// 4. 登录成功判定只取决于认证响应与本协调器的原子提交，任一失败都不算成功；
/// 5. 提交完成后的 reconnect 不属于认证成败：失败保持已登录并记录日志；
/// 6. 候选凭证与撤销待办分别持久化；启动恢复重试已隔离账号的服务端撤销。
class AccountSwitchCoordinator {
  final Ref ref;

  /// 已登记的账号过渡数量，连续换号只在最后一个过渡结束后恢复通知。
  int _pendingTransitions = 0;

  AccountSwitchCoordinator(this.ref);

  /// 提交登录/注册候选凭证（A→B 两阶段提交的 B 提交路径）。
  ///
  /// 顺序：hold sync gate → 停 realtime → PendingCredential(B) →
  /// 清理其它账号域残留 → 原子写 ActiveCredential(B) → signIn B →
  /// 清 PendingCredential → 释放本机写屏障 → 后台撤销 A → await reconnect。
  /// 写 B ActiveCredential 前失败不会覆盖 A 凭证；提交后的缓存/会话写入失败
  /// 不在此回滚，只尽力撤销 B Token 并清候选槽。
  Future<bool> commitLogin({
    required CandidateSession candidate,
    required Future<void> Function()? onReconnect,
    bool initializeNewAccount = false,
  }) async {
    final config = ref.read(apiConfigProvider);
    _pendingTransitions++;
    try {
      ref.read(realtimeCoordinatorProvider).setAccountTransitionPending(true);
      final result = await ref
          .read(syncCoordinatorProvider)
          .runAccountTransition(
            () => _commitLogin(
              candidate: candidate,
              initializeNewAccount: initializeNewAccount,
              config: config,
            ),
          );
      // 撤销材料已持久化，网络处理必须等账号闸门和本机写屏障全部释放后启动。
      if (result.revocation != null &&
          ref.mounted &&
          identical(ref.read(apiConfigProvider), config)) {
        unawaited(_revokeInBackground(result.revocation!));
      }
      if (!result.committed) return false;
      // 账号提交已离开串行任务，恢复可安全进入同一队列，不会等待自身完成。
      if (onReconnect != null &&
          ref.read(authSessionProvider)?.userId == candidate.session.userId &&
          ref.read(authSessionProvider)?.deviceId ==
              candidate.session.deviceId) {
        try {
          await onReconnect();
        } catch (error, stackTrace) {
          logger.warning(
            'AccountSwitch',
            '已登录，云数据将在网络恢复后同步（reconnect 失败）',
            '$error\n$stackTrace',
          );
        }
      }
      return true;
    } finally {
      _pendingTransitions--;
      _reconcileRealtime();
    }
  }

  /// 在同步队列内提交候选账号，闸门只覆盖实际账号域清理与凭证提交。
  Future<({bool committed, ActiveCredential? revocation})> _commitLogin({
    required CandidateSession candidate,
    required bool initializeNewAccount,
    required ApiConfig config,
  }) async {
    /// 本次提交固定服务配置，异步等待期间配置变化则停止激活迟到结果。
    void verifyService() {
      if (!ref.mounted || !identical(ref.read(apiConfigProvider), config)) {
        throw StateError('服务配置已变化，请重新登录；本机数据已保留');
      }
    }

    verifyService();
    final store = ref.read(secureAccountStoreProvider);
    final credential = ActiveCredential(
      userId: candidate.session.userId,
      deviceId: candidate.session.deviceId,
      refreshToken: candidate.refreshToken,
      accessToken: candidate.session.accessToken,
      accessExpiresAt: jwtExpiry(candidate.session.accessToken),
      refreshedAt: DateTime.now(),
    );
    final gate = ref.read(syncGateProvider.notifier);
    ActiveCredential? revocation;
    gate.hold();
    try {
      // 停旧账号通知与重连；gate 阻止新同步轮次，但不取消在途 HTTP 请求。
      await ref.read(realtimeCoordinatorProvider).stop();
      // 将已认证候选写入独立槽位，启动恢复可撤销未提交的候选会话。
      verifyService();
      await store.savePending(credential);
      // 读取故障不能冒充空账号，否则会跳过旧账号撤销材料保护。
      final active = await store.load(requireReadable: true);
      verifyService();
      final sameAccount =
          active != null && active.userId == candidate.session.userId;
      // 跨账号登录丢弃设备上其他账号域的全部残留；同账号重新登录完整保留，
      // 供离线期间的待推送变更继续补推。
      final staleAccountIds = await _residualAccountIds(
        exclude: candidate.session.userId,
      );
      if (active != null && !sameAccount) {
        staleAccountIds.add(active.userId);
        // 撤销材料先落盘，清理失败也不丢失旧账号服务端会话的撤销入口。
        await store.saveLogoutMarker(LogoutMarker(credential: active));
        revocation = active;
      }
      for (final accountId in staleAccountIds) {
        await _purgeAccountDomain(userId: accountId);
      }
      // 历史账号可能已没有数据库行，资料缓存按缓存键枚举清理。
      await ref.read(sharedPreferencesProvider.future);
      await ref
          .read(cloudProfileCacheProvider)
          .clearAllExcept(credential.userId);
      if (initializeNewAccount) {
        await SeedService.ensureAccountSeed(
          ref.read(databaseProvider),
          credential.userId,
        );
      }
      // 原子提交 B：先落安全存储，再生效内存会话
      verifyService();
      await store.save(credential);
      verifyService();
      final cache = ref.read(cloudProfileCacheProvider);
      await cache.write(candidate.profile);
      verifyService();
      ref
          .read(accountStateProvider.notifier)
          .signIn(session: candidate.session, profile: candidate.profile);
      // 历史无归属变更按父本账号认领；失败不阻断登录，下一次启动继续修复。
      try {
        await claimOrphanSyncChanges(
          ref.read(databaseProvider),
          accountId: credential.userId,
        );
      } catch (error, stackTrace) {
        logger.error(
          'AccountSwitch',
          '历史无归属变更认领失败，保留原队列',
          safeErrorSummary(error),
          stackTrace,
        );
      }
      await store.clearPending();
    } catch (error, stackTrace) {
      // 提交失败：尽力撤销 B 并清候选槽，不回滚已完成的凭证或缓存写入。
      logger.error('AccountSwitch', '候选凭证提交失败，登录不成立', error, stackTrace);
      try {
        if (await _persistRevocation(credential)) {
          revocation = credential;
          await store.clearPending();
        }
      } catch (cleanupError, cleanupStackTrace) {
        logger.warning(
          'AccountSwitch',
          'B 候选凭证清理失败',
          '$cleanupError\n$cleanupStackTrace',
        );
      }
      return (committed: false, revocation: revocation);
    } finally {
      gate.release();
    }

    return (committed: true, revocation: revocation);
  }

  /// 登出：写 marker → purge → 清缓存 → 删凭证 → 开闸 → 后台撤销服务端会话。
  ///
  /// 主动退出不再因未同步修改阻断：清理会丢弃旧账号域未推送的本地修改，
  /// UI 已在确认时告知；远端暂时失败保留安全撤销材料，本地退出仍然完成，
  /// 后续启动继续尝试直到收到确定结果。
  Future<void> logout() async {
    final session = ref.read(authSessionProvider);
    _pendingTransitions++;
    try {
      ref.read(realtimeCoordinatorProvider).setAccountTransitionPending(true);
      final credential = await ref
          .read(syncCoordinatorProvider)
          .runAccountTransition(() async {
            final current = ref.read(authSessionProvider);
            if (session?.userId != current?.userId ||
                session?.deviceId != current?.deviceId) {
              throw StateError('账号已变更，请重新操作');
            }
            return _logout();
          });
      if (credential != null) unawaited(_revokeInBackground(credential));
    } catch (error, stackTrace) {
      logger.error('AccountSwitch', '退出账号失败', error, stackTrace);
      rethrow;
    } finally {
      _pendingTransitions--;
      _reconcileRealtime();
    }
  }

  /// 账号队列与本机写屏障结束后，统一按最终有效会话恢复或关闭实时通知。
  void _reconcileRealtime() {
    if (!ref.mounted || _pendingTransitions != 0) return;
    final coordinator = ref.read(realtimeCoordinatorProvider);
    coordinator.setAccountTransitionPending(false);
    // 通知服务处理自己的连接失败，账号操作不等待取票；只恢复最终有效身份。
    unawaited(
      ref.read(authSessionProvider) == null
          ? coordinator.stop()
          : coordinator.start(),
    );
  }

  /// 等待在途操作完成后清理账号，保证迟到快照先完成再统一删除。
  Future<ActiveCredential?> _logout() async {
    final store = ref.read(secureAccountStoreProvider);
    // 只有系统确认槽位为空才能按无账号退出；读取失败必须保留身份并提示重试。
    final credential = await store.load(requireReadable: true);
    if (credential == null) {
      // 没有已认证账号时只清理内存会话，持久化账号数据保持隔离。
      ref.read(accountStateProvider.notifier).signOut();
      return null;
    }
    final gate = ref.read(syncGateProvider.notifier);
    gate.hold();
    try {
      await ref.read(realtimeCoordinatorProvider).stop();
      // 写登出标记，保存启动恢复尝试服务端撤销所需的凭证。
      await store.saveLogoutMarker(LogoutMarker(credential: credential));
      // 主动退出按用户确认丢弃账号域未推送修改；本地本与其它账号不受影响。
      await _purgeAccountDomain(userId: credential.userId);
      await store.clear();
      ref.read(accountStateProvider.notifier).signOut();
      return credential;
    } finally {
      gate.release();
    }
  }

  /// 用户显式清理设备上所有已退出账号的云端本残留。
  ///
  /// 仅在无有效凭证（local 模式）时可用：清理范围与主动退出一致，
  /// 包含四业务域、队列、同步状态、冲突、资料缓存与下载标记；
  /// 账号的云端数据不受影响。返回清理的账号域数量。
  Future<int> clearUnavailableAccountDomains() async {
    final store = ref.read(secureAccountStoreProvider);
    final credential = await store.load(requireReadable: true);
    if (credential != null) {
      throw StateError('当前仍处于登录状态，请退出后再清理旧账号数据');
    }
    final accountIds = await _residualAccountIds(exclude: '');
    for (final accountId in accountIds) {
      await _purgeAccountDomain(userId: accountId);
    }
    // 覆盖数据库已无行、只剩资料缓存的历史账号。
    await ref.read(cloudProfileCacheProvider).clearAllExcept(null);
    return accountIds.length;
  }

  /// 枚举设备上其它账号域的残留：任一账号数据都意味着跨账号登录需要清理。
  ///
  /// [exclude] 为本次登录账号；同账号重新登录必须完整保留该域供离线续推。
  Future<Set<String>> _residualAccountIds({required String exclude}) async {
    final db = ref.read(databaseProvider);
    final ids = <String>{};
    void collect(Iterable<String?> values) {
      for (final value in values) {
        if (value != null && value.isNotEmpty && value != exclude) {
          ids.add(value);
        }
      }
    }

    try {
      collect((await db.select(db.ledgers).get()).map((r) => r.scopeAccountId));
      collect(
        (await db.select(db.dayBooks).get()).map((r) => r.scopeAccountId),
      );
      collect(
        (await db.select(db.memoBooks).get()).map((r) => r.scopeAccountId),
      );
      collect(
        (await db.select(db.memoMedia).get()).map((r) => r.scopeAccountId),
      );
      collect(
        (await db.select(db.fitnessSpaces).get()).map((r) => r.scopeAccountId),
      );
      collect(
        (await db.select(db.categories).get()).map((r) => r.scopeAccountId),
      );
      collect(
        (await db.select(db.exchangeRateOverrides).get()).map(
          (r) => r.scopeAccountId,
        ),
      );
      collect((await db.select(db.syncChanges).get()).map((r) => r.accountId));
      collect((await db.select(db.syncState).get()).map((r) => r.accountId));
      collect(
        (await db.select(db.syncConflicts).get()).map((r) => r.accountId),
      );
      collect(
        (await db.select(db.syncPullErrors).get()).map((r) => r.accountId),
      );
    } catch (error, stackTrace) {
      logger.error(
        'AccountSwitch',
        '枚举残留账号域失败，本次未清理',
        safeErrorSummary(error),
        stackTrace,
      );
      rethrow;
    }
    return ids;
  }

  /// 持久化撤销材料，返回是否已安全接管候选槽，账号清理期间不等待网络。
  Future<bool> _persistRevocation(ActiveCredential credential) async {
    try {
      await ref
          .read(secureAccountStoreProvider)
          .saveLogoutMarker(LogoutMarker(credential: credential));
      return true;
    } catch (error, stackTrace) {
      logger.error(
        'AccountSwitch',
        '服务端撤销待办保存失败',
        error.runtimeType,
        stackTrace,
      );
      return false;
    }
  }

  /// 本地账号切换结束后静默撤销旧会话；失败保留安全材料供启动恢复继续处理。
  Future<void> _revokeInBackground(ActiveCredential credential) async {
    try {
      if (!ref.mounted) return;
      await revokePendingCredential(ref, credential);
    } catch (error, stackTrace) {
      logger.error(
        'AccountSwitch',
        '服务端会话撤销尚未完成，已保留安全材料',
        error.runtimeType,
        stackTrace,
      );
    }
  }

  /// 单事务清理一个账号域：云账本（级联子表）、账号域分类/汇率、
  /// 该账号 mutation 队列、同步状态、冲突与拉取错误。
  ///
  /// 用于账号退出与跨账号登录：未推送的本地修改随账号域丢弃，账号已退出后
  /// 不会再发送；本机本与其它账号域的数据不受影响。
  Future<void> _purgeAccountDomain({required String userId}) async {
    final db = ref.read(databaseProvider);
    try {
      await db.transaction(() async {
        // 必须在删除账本前保存目标 id；账本删除后再查询会得到空集，遗留的
        // 冲突与拉取错误会污染下一账号的同步状态。
        final cloudLedgerIds =
            (await (db.select(db.ledgers)..where(
                      (l) =>
                          l.storageMode.equals('cloud') &
                          l.scopeAccountId.equals(userId),
                    ))
                    .get())
                .map((ledger) => ledger.id)
                .toList();
        // 云账本整本删除（交易/编辑历史/成员/共享分类镜像/待推送变更级联）
        await ref
            .read(accountDataAccessProvider)
            .purgeAllCloudLedgers(accountId: userId);
        // 仅处理退出账号自己的目录，不根据其他账号或本地相同 UUID 推断分类归属。
        final accountCats = await (db.select(
          db.categories,
        )..where((c) => categoryScopePredicate(c, userId))).get();
        if (accountCats.isNotEmpty) {
          final localLedgers =
              await (db.select(db.ledgers)..where(
                    (l) =>
                        l.storageMode.equals('local') &
                        l.scopeAccountId.isNull(),
                  ))
                  .get();
          final localLedgerIds = localLedgers.map((l) => l.id).toSet();
          final ownOriginIds = localLedgers
              .where((l) => l.originAccountId == userId)
              .map((l) => l.id)
              .toSet();
          final localTxRows =
              await (db.select(db.transactions)..where(
                    (t) =>
                        t.categoryId.isNotNull() &
                        t.ledgerId.isIn(localLedgerIds),
                  ))
                  .get();
          final localRecRows =
              await (db.select(db.recurringTransactions)..where(
                    (r) =>
                        r.categoryId.isNotNull() &
                        r.ledgerId.isIn(localLedgerIds),
                  ))
                  .get();
          final referencedIds = <String>{
            for (final t in localTxRows)
              if (ownOriginIds.contains(t.ledgerId)) t.categoryId!,
            for (final r in localRecRows)
              if (ownOriginIds.contains(r.ledgerId)) r.categoryId!,
          };
          final localIds =
              (await (db.select(
                    db.categories,
                  )..where((c) => categoryScopePredicate(c, null))).get())
                  .map((c) => c.id)
                  .toSet();
          final ownIds = accountCats.map((c) => c.id).toSet();
          final toCopy = referencedIds
              .difference(localIds)
              .intersection(ownIds);
          if (toCopy.isNotEmpty) {
            await cloneCategoryReferences(
              source: db,
              target: db,
              categoryIds: toCopy,
              sourceAccountId: userId,
              targetAccountId: null,
            );
          }
          // 账号域分类随账号退出清除；被本机本引用的分类已在上面复制。
          await (db.delete(
            db.categories,
          )..where((c) => categoryScopePredicate(c, userId))).go();
        }
        await (db.delete(
          db.exchangeRateOverrides,
        )..where((r) => r.scopeAccountId.equals(userId))).go();
        // 账号已退出，未推送修改不会再发送，队列与冲突随账号域一起丢弃。
        await (db.delete(
          db.syncChanges,
        )..where((c) => c.accountId.equals(userId))).go();
        await (db.delete(
          db.syncState,
        )..where((s) => s.accountId.equals(userId))).go();
        await (db.delete(
          db.syncConflicts,
        )..where((c) => c.accountId.equals(userId))).go();
        await (db.delete(
          db.syncPullErrors,
        )..where((c) => c.accountId.equals(userId))).go();
        await (db.delete(
          db.dayBooks,
        )..where((b) => b.scopeAccountId.equals(userId))).go();
        await (db.delete(
          db.memoBooks,
        )..where((b) => b.scopeAccountId.equals(userId))).go();
        // 退出前复制出的本机副本已改为本地图片，剩余账号域图片随账号清理。
        await (db.delete(
          db.memoMedia,
        )..where((m) => m.scopeAccountId.equals(userId))).go();
        await (db.delete(
          db.fitnessSpaces,
        )..where((s) => s.scopeAccountId.equals(userId))).go();
        if (cloudLedgerIds.isEmpty) return;
        // 无账号归属但指向已删除云本的行随账本清理，避免污染下一账号。
        await (db.delete(
          db.syncConflicts,
        )..where((c) => c.ledgerId.isIn(cloudLedgerIds))).go();
        await (db.delete(
          db.syncPullErrors,
        )..where((c) => c.ledgerId.isIn(cloudLedgerIds))).go();
      });
      // 云资料缓存与下载标记同样属于账号域：跨账号登录前必须清除。
      await ref.read(sharedPreferencesProvider.future);
      await ref.read(cloudProfileCacheProvider).clear(userId);
      await ref.read(cloudLedgerDownloadStoreProvider).forgetAccount(userId);
    } catch (error, stackTrace) {
      logger.error('AccountSwitch', '清理账号数据域失败', error, stackTrace);
      rethrow;
    }
  }
}

/// 账号切换协调器装配。
final accountSwitchCoordinatorProvider = Provider<AccountSwitchCoordinator>(
  (ref) => AccountSwitchCoordinator(ref),
);
