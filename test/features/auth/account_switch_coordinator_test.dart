import 'package:sesame_notes/features/auth/application/local_book_migration.dart';
import '../../helpers/fitness_space_fixture.dart';
import '../../helpers/fitness_running_fixture.dart';
import 'dart:async';
import 'dart:convert';
import 'package:sesame_notes/data/models/fitness.dart' as fitness;

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' as d;
import 'package:drift/native.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sesame_notes/infrastructure/api/api_client_provider.dart';
import 'package:sesame_notes/infrastructure/account/auth_session.dart';
import 'package:sesame_notes/infrastructure/account/auth_service.dart';
import 'package:sesame_notes/infrastructure/account/cloud_profile_cache.dart';
import 'package:sesame_notes/infrastructure/account/secure_account_store.dart';
import 'package:sesame_notes/sync/storage/change_recorder_impl.dart';
import 'package:sesame_notes/data/db.dart';
import 'package:sesame_notes/data/repositories/local/local_repository.dart';
import 'package:sesame_notes/features/auth/application/account_providers.dart';
import 'package:sesame_notes/shared/providers/account_state_provider.dart'
    show AccountStatus, currentAccountIdProvider;
import 'package:sesame_notes/features/auth/application/account_switch_coordinator.dart';
import 'package:sesame_notes/shared/providers/database_providers.dart';
import 'package:sesame_notes/shared/providers/day_repository_provider.dart';
import 'package:sesame_notes/shared/providers/memo_repository_provider.dart';
import 'package:sesame_notes/data/models/memo.dart' as memos;
import 'package:sesame_notes/features/days/domain/day_date_rules.dart';
import 'package:sesame_notes/shared/providers/cloud_ledger_download_providers.dart';
import 'package:sesame_notes/shared/providers/sync_providers.dart';
import 'package:sesame_notes/shared/providers/sync_state_providers.dart';
import 'package:sesame_notes/shared/providers/realtime_providers.dart';
import 'package:sesame_notes/sync/realtime_client.dart';
import 'package:sesame_notes/providers/app_init_providers.dart';
import 'package:sesame_notes/sync/sync_service.dart';
import 'package:sesame_api_client/sesame_api_client.dart';
import 'package:sesame_notes/data/repositories/local/local_ledger_repository.dart';
import 'package:sesame_notes/features/ledgers/application/ledger_actions.dart';
import '../../helpers/bound_ledger_seed.dart';

class _MemorySecureStore implements SecureStore {
  String? value;
  bool failWrite = false;
  bool failRead = false;

  /// 独立模拟读取失败，后续写入仍可成功，覆盖不能把平台故障视为凭证缺失的边界。
  @override
  Future<String?> read() async {
    if (failRead) throw StateError('安全凭证暂时无法读取');
    return value;
  }

  /// 模拟原子安全写入及平台存储不可用。
  @override
  Future<void> write(String v) async {
    if (failWrite) throw StateError('安全存储不可用');
    value = v;
  }

  @override
  Future<void> delete() async => value = null;
}

class _MockAuthService extends Mock implements AuthService {}

/// 内存通知通道用于验证真实协调器的启停，不发起网络请求。
class _AccountRealtimeSocket implements RealtimeSocket {
  final controller = StreamController<dynamic>();

  @override
  Stream<dynamic> get messages => controller.stream;

  /// 关闭当前账号的通知通道。
  @override
  Future<void> close() async => controller.close();
}

const userA = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
const userB = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';

ActiveCredential credentialA() => ActiveCredential(
  userId: userA,
  deviceId: 'device-a',
  refreshToken: 'refresh-a',
);

CandidateSession candidateB() => CandidateSession(
  session: const AuthSession(
    accessToken: 'token-b',
    userId: userB,
    deviceId: 'device-b',
  ),
  refreshToken: 'refresh-b',
  profile: const CloudProfile(
    userId: userB,
    sesameNumber: '222222222',
    displayName: 'B',
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() {
    registerFallbackValue(credentialA());
  });

  late SesameDatabase db;
  late LocalRepository repo;
  late _MemorySecureStore rawStore;
  late _MemorySecureStore rawPending;
  late _MemorySecureStore rawMarker;
  late _MockAuthService auth;
  late SyncService service;
  late ProviderContainer container;
  late List<String?> realtimeAccounts;
  late List<_AccountRealtimeSocket> realtimeSockets;
  late Future<String> Function()? pendingRealtimeTicket;
  late bool verifyRealtimeWriteBarrier;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = SesameDatabase.withExecutor(NativeDatabase.memory());
    repo = LocalRepository(
      db,
      accountIdGetter: () => container.read(currentAccountIdProvider),
      changeTracker: ChangeRecorderImpl(
        db,
        accountIdGetter: () => container.read(currentAccountIdProvider),
      ),
    );
    rawStore = _MemorySecureStore();
    rawPending = _MemorySecureStore();
    rawMarker = _MemorySecureStore();
    auth = _MockAuthService();
    service = SyncService(
      client: SesameApiClient(),
      db: db,
      deviceId: 'device-a',
      currentAccountIdGetter: () => container.read(authSessionProvider)?.userId,
    );
    final prefs = await SharedPreferences.getInstance();
    realtimeAccounts = [];
    realtimeSockets = [];
    pendingRealtimeTicket = null;
    verifyRealtimeWriteBarrier = false;
    container = ProviderContainer(
      overrides: [
        realtimeClientProvider.overrideWith((ref) {
          final client = RealtimeClient(
            ticketProvider: () async {
              expect(ref.read(syncGateProvider), isFalse);
              if (verifyRealtimeWriteBarrier) {
                // 生命周期用例通过本机动作确认账号写屏障已释放。
                await ref
                    .read(syncCoordinatorProvider)
                    .runDataMutation(() async {});
              }
              realtimeAccounts.add(ref.read(authSessionProvider)?.userId);
              if (pendingRealtimeTicket != null) {
                return pendingRealtimeTicket!();
              }
              return 'ticket-${realtimeAccounts.length}';
            },
            connect: (_) {
              final socket = _AccountRealtimeSocket();
              realtimeSockets.add(socket);
              return socket;
            },
          );
          ref.onDispose(client.dispose);
          return client;
        }),
        apiConfigProvider.overrideWithValue(
          const ApiConfig(baseUrl: 'https://example.test'),
        ),
        authServiceProvider.overrideWithValue(auth),
        syncServiceProvider.overrideWith((ref) => service),
        databaseProvider.overrideWithValue(db),
        dayDefinitionValidatorProvider.overrideWithValue(validateAndProject),
        repositoryProvider.overrideWithValue(repo),
        secureAccountStoreProvider.overrideWithValue(
          SecureAccountStore(
            rawStore,
            pendingStore: rawPending,
            logoutMarkerStore: rawMarker,
          ),
        ),
        cloudProfileCacheProvider.overrideWithValue(CloudProfileCache(prefs)),
      ],
    );
    container.read(accountAuthFailureCleanupProvider);
  });

  tearDown(() async {
    await container.read(realtimeCoordinatorProvider).stop();
    await pumpEventQueue();
    container.dispose();
    await db.close();
  });

  test('登录提交保留本机本，显式确认后才迁移', () async {
    final memosRepo = container.read(memoRepositoryProvider);
    final before = const Uuid().v4();
    await memosRepo.createBook(id: before, name: '注册之前', type: 'normal');
    final coordinator = container.read(accountSwitchCoordinatorProvider);
    expect(
      await coordinator.commitLogin(candidate: candidateB(), onReconnect: null),
      isTrue,
    );
    expect(
      (await memosRepo.getBook(before, accountId: userB))!.isCloud,
      isFalse,
    );
    final migration = container.read(localBookMigrationProvider);
    await migration.migrate(await migration.preview());
    expect(
      (await memosRepo.getBook(before, accountId: userB))!.isCloud,
      isTrue,
    );
    final after = const Uuid().v4();
    await memosRepo.createBook(id: after, name: '明确本机', type: 'normal');
    expect(
      await coordinator.commitLogin(candidate: candidateB(), onReconnect: null),
      isTrue,
    );
    expect(
      (await memosRepo.getBook(after, accountId: userB))!.isCloud,
      isFalse,
    );
  });

  test('拒绝迁移后退出仍保留全部业务域的本机本', () async {
    final ledger = await repo.createLedger(name: '本机账本', storageMode: 'local');
    final dayId = const Uuid().v4(), memoId = const Uuid().v4();
    await container
        .read(dayRepositoryProvider)
        .createBook(id: dayId, name: '本机纪念日');
    await container
        .read(memoRepositoryProvider)
        .createBook(id: memoId, name: '本机备忘录', type: 'normal');
    final fitnessRepo = await createFitnessTestRepository(db);
    final coordinator = container.read(accountSwitchCoordinatorProvider);
    expect(
      await coordinator.commitLogin(candidate: candidateB(), onReconnect: null),
      isTrue,
    );
    final plan = await container
        .read(localBookMigrationProvider)
        .previewForPrompt();
    expect(plan!.count, 4);
    when(
      () => auth.revokeServerSession(
        any(),
        persistRotatedCredential: any(named: 'persistRotatedCredential'),
      ),
    ).thenAnswer((_) async => SessionRevocationResult.revoked);
    await coordinator.logout();
    expect((await repo.getLedgerById(ledger))!.storageMode, 'local');
    expect(
      (await container.read(dayRepositoryProvider).getBook(dayId))!.isCloud,
      isFalse,
    );
    expect(
      (await container.read(memoRepositoryProvider).getBook(memoId))!.isCloud,
      isFalse,
    );
    expect(
      (await (db.select(
            db.fitnessSpaces,
          )..where((s) => s.id.equals(fitnessRepo.spaceId))).getSingle())
          .storageMode,
      'local',
    );
    expect(await db.select(db.syncChanges).get(), isEmpty);
  });

  /// 保存明确账号归属的云账本，验证切换账号时不会越过数据边界。
  Future<String> seedAccountCloudLedger(String name, String accountId) async {
    final id = const Uuid().v4();
    await db
        .into(db.ledgers)
        .insert(
          LedgersCompanion.insert(
            id: id,
            name: name,
            storageMode: const d.Value('cloud'),
            scopeAccountId: d.Value(accountId),
            ownerAccountId: d.Value(accountId),
            updatedAt: DateTime.now().toUtc(),
          ),
        );
    return id;
  }

  /// A 已登录 + 云端账本（scope A）+ 一条未推送变更。
  Future<void> seedAccountA({bool withPending = true}) async {
    await rawStore.write(credentialA().encode());
    container
        .read(authSessionProvider.notifier)
        .signIn(
          const AuthSession(
            accessToken: 'token-a',
            userId: userA,
            deviceId: 'device-a',
          ),
        );
    container
        .read(accountStateProvider.notifier)
        .signIn(
          session: const AuthSession(
            accessToken: 'token-a',
            userId: userA,
            deviceId: 'device-a',
          ),
          profile: const CloudProfile(
            userId: userA,
            sesameNumber: '111111111',
            displayName: 'A',
          ),
        );
    const ledgerId = 'ledger-a';
    await seedBoundLedger(
      db,
      accountId: userA,
      id: ledgerId,
      name: 'A 云账本',
      syncId: 'sync-a',
      ownerAccountId: userA,
    );
    if (withPending) {
      await db
          .into(db.syncChanges)
          .insert(
            SyncChangesCompanion.insert(
              entityType: 'ledger',
              entityId: ledgerId,
              ledgerId: d.Value(ledgerId),
              action: 'upsert',
              payload: '{}',
              updatedAt: DateTime.now().toUtc(),
              mutationId: const Uuid().v4(),
              accountId: d.Value(userA),
            ),
          );
    }
  }

  for (final switchAccount in [false, true]) {
    test('主凭证读取失败时${switchAccount ? '换号' : '退出'}不能绕过A未同步预检或报告成功', () async {
      await seedAccountA();
      final credentialBefore = rawStore.value;
      rawStore.failRead = true;
      final coordinator = container.read(accountSwitchCoordinatorProvider);
      if (switchAccount) {
        expect(
          await coordinator.commitLogin(
            candidate: candidateB(),
            onReconnect: null,
          ),
          isFalse,
        );
      } else {
        await expectLater(coordinator.logout(), throwsStateError);
      }
      await pumpEventQueue();
      expect(rawStore.value, credentialBefore, reason: '无法确认A身份时不能覆盖或清除现存凭证');
      expect(container.read(authSessionProvider)?.userId, userA);
      expect(container.read(accountStateProvider).profile?.userId, userA);
      expect(await repo.getLedgerById('ledger-a'), isNotNull);
      expect(
        await (db.select(db.syncChanges)..where(
              (row) => row.ledgerId.equals('ledger-a') & row.pushedAt.isNull(),
            ))
            .get(),
        hasLength(1),
      );
    });
  }

  test('主凭证确实不存在时退出仍成功，隔离A而保留其未上传数据', () async {
    await seedAccountA();
    await rawStore.delete();
    await container.read(accountSwitchCoordinatorProvider).logout();
    expect(rawStore.value, isNull);
    expect(container.read(authSessionProvider), isNull);
    expect(container.read(accountStateProvider).isAuthenticated, isFalse);
    expect(await repo.getLedgerById('ledger-a'), isNotNull);
    expect(
      await (db.select(db.syncChanges)..where(
            (row) => row.ledgerId.equals('ledger-a') & row.pushedAt.isNull(),
          ))
          .get(),
      hasLength(1),
    );
  });

  for (final switchAccount in [false, true]) {
    test('${switchAccount ? '换号' : '退出'}不再被未推送修改阻断，旧账号域按确认丢弃', () async {
      verifyRealtimeWriteBarrier = true;
      await seedAccountA();
      await container.read(realtimeCoordinatorProvider).start();
      when(
        () => auth.revokeServerSession(
          any(),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      ).thenAnswer((_) async => SessionRevocationResult.revoked);
      final coordinator = container.read(accountSwitchCoordinatorProvider);
      if (switchAccount) {
        expect(
          await coordinator.commitLogin(
            candidate: candidateB(),
            onReconnect: null,
          ),
          isTrue,
        );
        expect(container.read(authSessionProvider)?.userId, userB);
        expect(await rawStore.read(), contains('refresh-b'));
      } else {
        await coordinator.logout();
        expect(container.read(authSessionProvider), isNull);
        expect(await rawStore.read(), isNull);
      }
      await pumpEventQueue();
      // 未推送修改随账号域丢弃，账号操作本身必须成功。
      expect(await repo.getLedgerById('ledger-a'), isNull);
      expect(await db.select(db.syncChanges).get(), isEmpty);
    });
  }

  test('退出持久化失败后恢复原账号连接', () async {
    verifyRealtimeWriteBarrier = true;
    await seedAccountA(withPending: false);
    await container.read(realtimeCoordinatorProvider).start();
    rawMarker.failWrite = true;
    await expectLater(
      container.read(accountSwitchCoordinatorProvider).logout(),
      throwsStateError,
    );
    await pumpEventQueue();
    expect(realtimeAccounts, [userA, userA]);
    expect(
      realtimeSockets.where((socket) => !socket.controller.isClosed),
      hasLength(1),
    );
  });

  test('当前凭证原子提交失败后恢复原账号连接', () async {
    verifyRealtimeWriteBarrier = true;
    await seedAccountA(withPending: false);
    await container.read(realtimeCoordinatorProvider).start();
    rawStore.failWrite = true;
    expect(
      await container
          .read(accountSwitchCoordinatorProvider)
          .commitLogin(candidate: candidateB(), onReconnect: null),
      isFalse,
    );
    await pumpEventQueue();
    expect(realtimeAccounts, [userA, userA]);
    expect(
      realtimeSockets.where((socket) => !socket.controller.isClosed),
      hasLength(1),
    );
  });

  for (final switchAccount in [false, true]) {
    test('成功${switchAccount ? '换号只建立新账号连接' : '退出保持连接关闭'}', () async {
      verifyRealtimeWriteBarrier = true;
      await seedAccountA(withPending: false);
      await container.read(realtimeCoordinatorProvider).start();
      container.read(appSessionLifecycleProvider);
      when(
        () => auth.revokeServerSession(
          any(),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      ).thenAnswer((_) async => SessionRevocationResult.revoked);
      final coordinator = container.read(accountSwitchCoordinatorProvider);
      if (switchAccount) {
        expect(
          await coordinator.commitLogin(
            candidate: candidateB(),
            onReconnect: null,
          ),
          isTrue,
        );
      } else {
        await coordinator.logout();
      }
      await pumpEventQueue();
      expect(realtimeAccounts, switchAccount ? [userA, userB] : [userA]);
      expect(
        realtimeSockets.where((socket) => !socket.controller.isClosed),
        hasLength(switchAccount ? 1 : 0),
      );
    });
  }

  test('无凭证退出保留失效A的残留账本与未上传修改', () async {
    await seedAccountA();
    await rawStore.delete();
    container.read(accountStateProvider.notifier).signOut();
    await container.read(accountSwitchCoordinatorProvider).logout();
    expect(await repo.getLedgerById('ledger-a'), isNotNull);
    expect(
      await (db.select(db.syncChanges)
            ..where((c) => c.ledgerId.equals('ledger-a') & c.pushedAt.isNull()))
          .get(),
      hasLength(1),
    );
  });

  test('无凭证后同账号重新登录完整保留旧账号域', () async {
    await seedAccountA();
    await rawStore.delete();
    container.read(accountStateProvider.notifier).signOut();
    final ok = await container
        .read(accountSwitchCoordinatorProvider)
        .commitLogin(
          candidate: CandidateSession(
            session: const AuthSession(
              accessToken: 'token-a2',
              userId: userA,
              deviceId: 'device-a',
            ),
            refreshToken: 'refresh-a2',
            profile: const CloudProfile(
              userId: userA,
              sesameNumber: '111111111',
              displayName: 'A',
            ),
          ),
          onReconnect: null,
        );
    expect(ok, isTrue);
    expect(await repo.getLedgerById('ledger-a'), isNotNull);
    expect(
      await (db.select(db.syncChanges)
            ..where((c) => c.ledgerId.equals('ledger-a') & c.pushedAt.isNull()))
          .get(),
      hasLength(1),
      reason: '同账号重新登录必须完整保留离线待推送变更',
    );
  });

  test('登录B清理无凭证残留的A账号域', () async {
    await seedAccountA();
    final prefs = await SharedPreferences.getInstance();
    final cache = CloudProfileCache(prefs);
    await cache.write(
      const CloudProfile(userId: userA, sesameNumber: '111111111'),
    );
    // 只有资料缓存、没有数据库行的历史账号同样不能在设备上残留。
    await cache.write(
      const CloudProfile(userId: 'user-c', sesameNumber: '333333333'),
    );
    final downloads = container.read(cloudLedgerDownloadStoreProvider);
    await downloads.markPending(userA, 'ledger-a');
    await db
        .into(db.syncState)
        .insert(
          SyncStateCompanion.insert(
            accountId: const d.Value(userA),
            deviceId: 'device-a',
            serverCursor: const d.Value('9'),
          ),
        );
    await db
        .into(db.syncConflicts)
        .insert(
          SyncConflictsCompanion.insert(
            id: 'open-a',
            accountId: const d.Value(userA),
            ledgerId: const d.Value('ledger-a'),
            entityType: 'transaction',
            entityId: 'tx-a',
            localPayload: '{}',
            remotePayload: '{}',
            baseRevision: 1,
            remoteRevision: 2,
            localMutationId: 'mutation-a',
          ),
        );
    await db
        .into(db.syncPullErrors)
        .insert(
          SyncPullErrorsCompanion.insert(
            changeId: 'pull-a',
            accountId: const d.Value(userA),
            ledgerId: const d.Value('ledger-a'),
            entityType: 'transaction',
            entityId: 'tx-a',
            action: 'upsert',
            rawChangeJson: '{}',
          ),
        );
    // 模拟自动失效后凭证已清、账号域仍残留。
    await rawStore.delete();
    container.read(accountStateProvider.notifier).signOut();
    when(
      () => auth.revokeServerSession(
        any(),
        persistRotatedCredential: any(named: 'persistRotatedCredential'),
      ),
    ).thenAnswer((_) async => SessionRevocationResult.revoked);

    expect(
      await container
          .read(accountSwitchCoordinatorProvider)
          .commitLogin(candidate: candidateB(), onReconnect: null),
      isTrue,
    );

    expect(await repo.getLedgerById('ledger-a'), isNull);
    expect(await db.select(db.syncChanges).get(), isEmpty);
    expect(await db.select(db.syncConflicts).get(), isEmpty);
    expect(await db.select(db.syncPullErrors).get(), isEmpty);
    expect(await db.select(db.syncState).get(), isEmpty);
    expect(cache.read(userA), isNull, reason: '旧账号云资料缓存随账号域清理');
    expect(cache.read('user-c'), isNull, reason: '无数据库行的历史资料缓存同样清理');
    expect(cache.read(userB)?.userId, userB, reason: '新账号资料缓存正常写入');
    expect(await downloads.pending(userA), isEmpty);
    expect(container.read(authSessionProvider)?.userId, userB);
  });

  test('跨账号登录丢弃旧账号未同步的健身修改，其他账号数据保留', () async {
    await seedAccountA(withPending: false);
    final fitnessRepo = await createFitnessTestRepository(
      db,
      accountIdGetter: () => userA,
      changeRecorder: ChangeRecorderImpl(db, accountIdGetter: () => userA),
    );
    await runningWorkoutFixture(fitnessRepo, name: '尚未确认的训练');
    await fitnessRepo.savePreferences(
      const fitness.FitnessPreferences(defaultRestSeconds: 75),
    );
    final other = await createFitnessTestRepository(
      db,
      accountIdGetter: () => userB,
      changeRecorder: ChangeRecorderImpl(db, accountIdGetter: () => userB),
    );
    final otherTemplate = await other.saveTemplate(
      fitness.FitnessTemplate(
        exercises: const [
          fitness.FitnessExercise(
            id: '66666666-6666-4666-8666-666666666666',
            exerciseId: '0025',
          ),
        ],
        name: '隔离模板',
      ),
    );
    when(
      () => auth.revokeServerSession(
        any(),
        persistRotatedCredential: any(named: 'persistRotatedCredential'),
      ),
    ).thenAnswer((_) async => SessionRevocationResult.revoked);

    expect(
      await container
          .read(accountSwitchCoordinatorProvider)
          .commitLogin(candidate: candidateB(), onReconnect: null),
      isTrue,
    );

    final rows = await db.select(db.fitnessEntities).get();
    expect(rows.where((e) => e.scopeAccountId == userA), isEmpty);
    expect(
      rows.singleWhere((e) => e.id == otherTemplate.id).scopeAccountId,
      userB,
    );
    expect(
      await (db.select(
        db.syncChanges,
      )..where((c) => c.accountId.equals(userA))).get(),
      isEmpty,
    );
  });

  for (final switchAccount in [false, true]) {
    test('${switchAccount ? '换号' : '退出'}完成账号清库后仅移除旧账号下载标记', () async {
      await seedAccountA(withPending: false);
      final downloads = container.read(cloudLedgerDownloadStoreProvider);
      await downloads.markPending(userA, 'ledger-a');
      await downloads.markPending(userB, 'ledger-b');
      when(
        () => auth.revokeServerSession(
          any(),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      ).thenAnswer((_) async => SessionRevocationResult.revoked);

      if (switchAccount) {
        expect(
          await container
              .read(accountSwitchCoordinatorProvider)
              .commitLogin(candidate: candidateB(), onReconnect: null),
          isTrue,
        );
      } else {
        await container.read(accountSwitchCoordinatorProvider).logout();
      }

      expect(await repo.getLedgerById('ledger-a'), isNull);
      expect(await downloads.pending(userA), isEmpty);
      expect(await downloads.pending(userB), {'ledger-b'});
    });
  }

  test('账号数据库清理失败时保留下载标记，不能把未清账本误认为已下载', () async {
    await seedAccountA(withPending: false);
    final downloads = container.read(cloudLedgerDownloadStoreProvider);
    await downloads.markPending(userA, 'ledger-a');
    await db.customStatement(
      "CREATE TRIGGER fail_purge BEFORE DELETE ON ledgers BEGIN SELECT RAISE(ABORT, 'purge failed'); END",
    );

    await expectLater(
      container.read(accountSwitchCoordinatorProvider).logout(),
      throwsA(anything),
    );

    expect(await repo.getLedgerById('ledger-a'), isNotNull);
    expect(await downloads.pending(userA), {'ledger-a'});
  });

  test('无凭证退出只清理内存会话，各账号下载标记与其他偏好保留', () async {
    final downloads = container.read(cloudLedgerDownloadStoreProvider);
    await downloads.markPending(userA, '尚未建库的账本');
    await downloads.markPending(userB, '已清库的账本');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('local-test-preference', '保留');

    await container.read(accountSwitchCoordinatorProvider).logout();

    expect(await downloads.pending(userA), {'尚未建库的账本'});
    expect(await downloads.pending(userB), {'已清库的账本'});
    expect(prefs.getString('local-test-preference'), '保留');
  });

  test('无凭证启动只隔离身份，保留缓存、下载任务、未发布事实及其他偏好', () async {
    const cachedId = 'cached-cloud-ledger-a';
    await db
        .into(db.ledgers)
        .insert(
          LedgersCompanion.insert(
            id: cachedId,
            name: 'A 的未完整缓存账本',
            storageMode: const d.Value('cloud'),
            scopeAccountId: const d.Value(userA),
            updatedAt: DateTime.now().toUtc(),
          ),
        );
    final downloads = container.read(cloudLedgerDownloadStoreProvider);
    await downloads.markPending(userA, cachedId);
    await downloads.markPending(userA, '尚未建库的账本');
    await downloads.markPending(userB, 'ledger-b');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('local-test-preference', '保留');

    await container.read(accountBootstrapProvider.future);

    // 必需本地初始化完成后，由就绪生命周期触发会话恢复。

    unawaited(container.read(accountStartupRefreshProvider.future));

    expect(await repo.getLedgerById(cachedId), isNotNull);
    expect(await downloads.pending(userA), {cachedId, '尚未建库的账本'});
    expect(await downloads.unpublished(userA), {cachedId, '尚未建库的账本'});
    expect(await downloads.pending(userB), {'ledger-b'});
    expect(await downloads.unpublished(userB), {'ledger-b'});
    expect(prefs.getString('local-test-preference'), '保留');
    expect(container.read(syncGateProvider), isFalse);
  });

  test('运行期401只隔离身份，保留缓存、各账号下载任务、未发布事实及其他偏好', () async {
    await seedAccountA(withPending: false);
    final downloads = container.read(cloudLedgerDownloadStoreProvider);
    await downloads.markPending(userA, 'ledger-a');
    await downloads.markPending(userB, 'ledger-b');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('local-test-preference', '保留');
    final isolated = Completer<void>();
    final subscription = container.listen(syncGateProvider, (_, held) {
      if (!held && !isolated.isCompleted) {
        isolated.complete();
      }
    });
    addTearDown(subscription.close);

    container.read(authSessionProvider.notifier).signOut();
    await isolated.future;

    expect(await repo.getLedgerById('ledger-a'), isNotNull);
    expect(await downloads.pending(userA), {'ledger-a'});
    expect(await downloads.unpublished(userA), {'ledger-a'});
    expect(await downloads.pending(userB), {'ledger-b'});
    expect(await downloads.unpublished(userB), {'ledger-b'});
    expect(prefs.getString('local-test-preference'), '保留');
    expect(container.read(syncGateProvider), isFalse);
  });

  test('A 的重新下载在途时换号排队，迟到快照先落 A 域再清理，旧点击不得写 B 域', () async {
    await seedAccountA(withPending: false);
    await (db.update(db.ledgers)..where((row) => row.id.equals('ledger-a')))
        .write(const LedgersCompanion(bindingStatus: d.Value('stale')));
    final requested = Completer<void>();
    final response = Completer<void>();
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          requested.complete();
          await response.future;
          handler.resolve(
            Response(
              requestOptions: options,
              data: {
                'ledger': {
                  'id': 'ledger-a',
                  'owner_id': userA,
                  'sync_id': 'timeline-new',
                  'name': 'A 迟到快照',
                  'currency': 'CNY',
                  'month_start_day': 1,
                  'aa_enabled': false,
                  'updated_at': '2026-09-06T00:00:00.000Z',
                },
                'members': <Object>[],
                'transactions': <Object>[],
                'categories': <Object>[],
                'recurring_transactions': <Object>[],
                'exchange_rate_overrides': <Object>[],
                'server_cursor': '42',
              },
            ),
          );
        },
      ),
    );
    // 使用真实同步服务和数据库，网络响应在换号请求发出后才返回。
    service = SyncService(
      client: SesameApiClient(dio: dio),
      db: db,
      deviceId: 'device-a',
      repo: LocalLedgerRepository(db),
      localSelfIdLoader: () async => 'local-self',
      currentAccountIdGetter: () => container.read(authSessionProvider)?.userId,
    );
    container.invalidate(syncServiceProvider);
    final actions = container.read(ledgerActionsProvider);
    final abandon = actions.abandonLocalChanges(ledgerId: 'ledger-a');
    await requested.future;
    final switching = container
        .read(accountSwitchCoordinatorProvider)
        .commitLogin(candidate: candidateB(), onReconnect: null);
    final oldClick = actions.resolveConflictAdoptRemote('old-conflict');
    await Future<void>.delayed(Duration.zero);
    expect(container.read(authSessionProvider)?.userId, userA);
    expect(
      container.read(syncGateProvider),
      isFalse,
      reason: '等待在途 HTTP 时不得暂停刷新造成互相等待',
    );
    response.complete();
    expect((await abandon).ok, isTrue);
    expect(await switching, isTrue);
    expect((await oldClick).error, contains('账号'));
    expect(container.read(authSessionProvider)?.userId, userB);
    expect(
      await db.select(db.ledgers).get(),
      isEmpty,
      reason: 'A 的迟到快照必须被换号清理，不能留在 B 域',
    );
    expect(await db.select(db.syncChanges).get(), isEmpty);
    expect(await db.select(db.syncState).get(), isEmpty);
  });

  test('旧账号排队的退出请求不得清理或撤销后来提交的新账号', () async {
    verifyRealtimeWriteBarrier = true;
    await seedAccountA(withPending: false);
    when(
      () => auth.revokeServerSession(
        any(),
        persistRotatedCredential: any(named: 'persistRotatedCredential'),
      ),
    ).thenAnswer((_) async => SessionRevocationResult.revoked);
    final release = Completer<void>();
    final waiting = container
        .read(syncCoordinatorProvider)
        .runAccountTransition(() => release.future);
    final accountSwitch = container.read(accountSwitchCoordinatorProvider);
    final switching = accountSwitch.commitLogin(
      candidate: candidateB(),
      onReconnect: null,
    );
    final oldLogout = accountSwitch.logout();
    final rejection = expectLater(oldLogout, throwsA(isA<StateError>()));
    release.complete();
    await waiting;
    expect(await switching, isTrue);
    await rejection;
    await pumpEventQueue();
    expect(container.read(authSessionProvider)?.userId, userB);
    expect(realtimeAccounts, [userB], reason: '过期退出只收尾最终有效身份');
    verifyNever(
      () => auth.revokeServerSession(
        any(
          that: isA<ActiveCredential>().having(
            (value) => value.userId,
            'userId',
            userB,
          ),
        ),
        persistRotatedCredential: any(named: 'persistRotatedCredential'),
      ),
    );
  });

  test('连续提交 B 和 C 后，C 的首次恢复不能被 B 的过期恢复吞掉', () async {
    verifyRealtimeWriteBarrier = true;
    await seedAccountA(withPending: false);
    when(
      () => auth.revokeServerSession(
        any(),
        persistRotatedCredential: any(named: 'persistRotatedCredential'),
      ),
    ).thenAnswer((_) async => SessionRevocationResult.revoked);
    final restoredAccounts = <String?>[];
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (options.path.endsWith('/sync/accounting/full')) {
            restoredAccounts.add(container.read(authSessionProvider)?.userId);
            handler.resolve(
              Response(
                requestOptions: options,
                data: {
                  'ledger_snapshots': [],
                  'categories': [],
                  'exchange_rate_overrides': [],
                  'deleted_exchange_rate_override_ids': [],
                  'server_cursor': '0',
                },
              ),
            );
          } else {
            handler.resolve(
              Response(
                requestOptions: options,
                data: {
                  'changes': <Object>[],
                  'server_cursor': '0',
                  'has_more': false,
                },
              ),
            );
          }
        },
      ),
    );
    service = SyncService(
      client: SesameApiClient(dio: dio),
      db: db,
      deviceId: 'device-c',
      currentAccountIdGetter: () => container.read(authSessionProvider)?.userId,
    );
    container.invalidate(syncServiceProvider);
    final coordinator = container.read(syncCoordinatorProvider);
    final release = Completer<void>();
    final waiting = coordinator.runAccountTransition(() => release.future);
    final accountSwitch = container.read(accountSwitchCoordinatorProvider);
    final committingB = accountSwitch.commitLogin(
      candidate: candidateB(),
      onReconnect: coordinator.reconnect,
    );
    final committingC = accountSwitch.commitLogin(
      candidate: CandidateSession(
        session: const AuthSession(
          accessToken: 'token-c',
          userId: 'user-c',
          deviceId: 'device-c',
        ),
        refreshToken: 'refresh-c',
        profile: const CloudProfile(
          userId: 'user-c',
          sesameNumber: '333333333',
          displayName: 'C',
        ),
      ),
      onReconnect: coordinator.reconnect,
    );
    release.complete();
    await waiting;
    expect(await committingB, isTrue);
    expect(await committingC, isTrue);
    await coordinator.run();
    expect(container.read(authSessionProvider)?.userId, 'user-c');
    expect(restoredAccounts, contains('user-c'));
    expect(restoredAccounts, isNot(contains(userB)));
    await pumpEventQueue();
    expect(realtimeAccounts, ['user-c'], reason: '连续账号过渡只恢复最后生效的身份');
  });

  test('零财务云本时日子 OPEN 冲突随跨账号登录丢弃', () async {
    await seedAccountA(withPending: false);
    await (db.delete(
      db.ledgers,
    )..where((l) => l.storageMode.equals('cloud'))).go();
    const dayId = '11111111-1111-4111-8111-111111111111';
    await container
        .read(dayRepositoryProvider)
        .createBook(
          id: dayId,
          name: '日子',
          storageMode: 'cloud',
          accountId: userA,
        );
    await db.delete(db.syncChanges).go();
    await db
        .into(db.syncConflicts)
        .insert(
          SyncConflictsCompanion.insert(
            id: 'day-conflict',
            accountId: d.Value(userA),
            dayBookId: const d.Value(dayId),
            entityType: 'day_book',
            entityId: dayId,
            localPayload: '{}',
            remotePayload: '{}',
            baseRevision: 0,
            remoteRevision: 1,
            localMutationId: 'day-mutation',
          ),
        );
    when(
      () => auth.revokeServerSession(
        any(),
        persistRotatedCredential: any(named: 'persistRotatedCredential'),
      ),
    ).thenAnswer((_) async => SessionRevocationResult.revoked);
    final accepted = await container
        .read(accountSwitchCoordinatorProvider)
        .commitLogin(candidate: candidateB(), onReconnect: null);
    expect(accepted, isTrue);
    expect(
      (await container.read(secureAccountStoreProvider).load())!.userId,
      userB,
    );
    expect(await db.select(db.dayBooks).get(), isEmpty);
    expect(await db.select(db.syncConflicts).get(), isEmpty);
  });

  test('主动退出丢弃云备忘录与队列，本机本保留', () async {
    await seedAccountA(withPending: false);
    final memoRepo = container.read(memoRepositoryProvider);
    const cloud = '11111111-1111-4111-8111-111111111111';
    const local = '22222222-2222-4222-8222-222222222222';
    await memoRepo.createBook(
      id: cloud,
      name: '云端本',
      type: 'normal',
      storageMode: 'cloud',
    );
    await memoRepo.createBook(id: local, name: '本机', type: 'normal');
    await memoRepo.saveEntry(
      memos.MemoEntry(
        id: '33333333-3333-4333-8333-333333333333',
        memoBookId: cloud,
        bookType: 'normal',
        title: '待推送',
        bodyJson: jsonEncode({
          'ops': [
            {'insert': '待推送正文\n'},
          ],
        }),
        createdAt: DateTime.utc(2026, 9, 8),
        updatedAt: DateTime.utc(2026, 9, 8),
      ),
      await memoRepo.target(cloud),
    );
    when(
      () => auth.revokeServerSession(
        any(),
        persistRotatedCredential: any(named: 'persistRotatedCredential'),
      ),
    ).thenAnswer((_) async => SessionRevocationResult.revoked);
    await container.read(accountSwitchCoordinatorProvider).logout();
    final books = await db.select(db.memoBooks).get();
    expect(books.map((b) => b.id), [local]);
    expect(await db.select(db.memoEntries).get(), isEmpty);
    expect(await db.select(db.syncChanges).get(), isEmpty);
  });

  test('主动退出丢弃云日子本，本机日子本保留', () async {
    await seedAccountA(withPending: false);
    await (db.delete(
      db.ledgers,
    )..where((l) => l.storageMode.equals('cloud'))).go();
    final dayRepo = container.read(dayRepositoryProvider);
    const cloud = '11111111-1111-4111-8111-111111111111';
    const local = '22222222-2222-4222-8222-222222222222';
    await dayRepo.createBook(
      id: cloud,
      name: '云端日子',
      storageMode: 'cloud',
      accountId: userA,
    );
    await dayRepo.createBook(id: local, name: '本机日子');
    when(
      () => auth.revokeServerSession(
        any(),
        persistRotatedCredential: any(named: 'persistRotatedCredential'),
      ),
    ).thenAnswer((_) async => SessionRevocationResult.revoked);
    await container.read(accountSwitchCoordinatorProvider).logout();
    final books = await db.select(db.dayBooks).get();
    expect(books.map((b) => b.id), [local]);
    expect(books.single.storageMode, 'local');
    expect(await db.select(db.syncChanges).get(), isEmpty);
  });

  group('A→B 两阶段提交', () {
    test('A 有 pending 时跨账号登录丢弃旧域并提交 B', () async {
      await seedAccountA();
      when(
        () => auth.revokeServerSession(
          any(),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      ).thenAnswer((_) async => SessionRevocationResult.revoked);
      final ok = await container
          .read(accountSwitchCoordinatorProvider)
          .commitLogin(candidate: candidateB(), onReconnect: null);
      expect(ok, isTrue, reason: '未推送修改不再阻断登录');
      expect(await rawStore.read(), contains('refresh-b'));
      expect(await rawPending.read(), isNull);
      expect(container.read(accountStateProvider).profile?.userId, userB);
      expect(
        await repo.getLedgerById('ledger-a'),
        isNull,
        reason: 'A 云数据域与未推送队列一并丢弃',
      );
      expect(await db.select(db.syncChanges).get(), isEmpty);
    });

    test('A 无 pending 时直接切换：purge A 域 → 原子提交 B', () async {
      await seedAccountA(withPending: false);
      when(
        () => auth.revokeServerSession(
          any(),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      ).thenAnswer((_) async => SessionRevocationResult.revoked);
      final ok = await container
          .read(accountSwitchCoordinatorProvider)
          .commitLogin(candidate: candidateB(), onReconnect: null);
      expect(ok, isTrue);
      // B 凭证提交、会话生效
      expect(await rawStore.read(), contains('refresh-b'));
      expect(container.read(authSessionProvider)?.userId, userB);
      expect(container.read(accountStateProvider).profile?.userId, userB);
      // A 数据域已清（重登 A 从云端恢复）
      expect(await repo.getLedgerById('ledger-a'), isNull);
      // A 会话撤销调用
      verify(
        () => auth.revokeServerSession(
          any(),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      ).called(1);
    });

    test('A→B 切换只清理 A 的云账本，B 的缓存保留', () async {
      await seedAccountA(withPending: false);
      final otherId = await seedAccountCloudLedger('B 云账本', userB);
      when(
        () => auth.revokeServerSession(
          any(),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      ).thenAnswer((_) async => SessionRevocationResult.revoked);
      final ok = await container
          .read(accountSwitchCoordinatorProvider)
          .commitLogin(candidate: candidateB(), onReconnect: null);
      expect(ok, isTrue);
      expect(await repo.getLedgerById('ledger-a'), isNull, reason: 'A 域云账本已清');
      expect(
        await repo.getLedgerById(otherId),
        isNotNull,
        reason: '其他账号的云账本缓存保持隔离',
      );
    });

    test('同账号重新登录：不 purge 数据域，只原子轮换凭证束', () async {
      await seedAccountA(withPending: false);
      final candidate = CandidateSession(
        session: const AuthSession(
          accessToken: 'token-a2',
          userId: userA,
          deviceId: 'device-a',
        ),
        refreshToken: 'refresh-a2',
        profile: const CloudProfile(
          userId: userA,
          sesameNumber: '111111111',
          displayName: 'A2',
        ),
      );
      final ok = await container
          .read(accountSwitchCoordinatorProvider)
          .commitLogin(candidate: candidate, onReconnect: null);
      expect(ok, isTrue);
      expect(
        await rawStore.read(),
        contains('refresh-a2'),
        reason: '同账号只轮换凭证束',
      );
      expect(
        await repo.getLedgerById('ledger-a'),
        isNotNull,
        reason: '同账号不 purge 数据域',
      );
      verifyNever(
        () => auth.revokeServerSession(
          any(),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      );
    });
  });

  group('登出顺序', () {
    for (final switchAccount in [false, true]) {
      test('${switchAccount ? '切号' : '退出'}已提交时远端撤销挂起不阻塞本机写入', () async {
        await seedAccountA(withPending: false);
        final entered = Completer<void>();
        final response = Completer<SessionRevocationResult>();
        when(
          () => auth.revokeServerSession(
            any(),
            persistRotatedCredential: any(named: 'persistRotatedCredential'),
          ),
        ).thenAnswer((_) {
          expect(container.read(syncGateProvider), isFalse);
          entered.complete();
          return response.future;
        });
        final coordinator = container.read(accountSwitchCoordinatorProvider);
        final transition = switchAccount
            ? coordinator.commitLogin(
                candidate: candidateB(),
                onReconnect: null,
              )
            : coordinator.logout();
        try {
          await entered.future;
          // 服务端回执仍挂起，本地账号提交必须已经返回且写入屏障已经释放。
          await expectLater(
            transition.timeout(const Duration(seconds: 1)),
            completes,
          );
          expect(response.isCompleted, isFalse);
          expect(
            container.read(currentAccountIdProvider),
            switchAccount ? userB : null,
          );
          expect(await rawMarker.read(), isNotNull);
          final localId = await container
              .read(syncCoordinatorProvider)
              .runDataMutation(
                () =>
                    repo.createLedger(name: '撤销期间的本机账本', storageMode: 'local'),
              );
          expect((await repo.getLedgerById(localId))!.storageMode, 'local');
        } finally {
          response.complete(SessionRevocationResult.revoked);
          await transition;
          await pumpEventQueue();
        }
        expect(await rawMarker.read(), isNull);
      });
    }

    test('候选撤销待办写失败时保留候选槽，启动后仍能撤销且不影响当前账号', () async {
      await seedAccountA();
      rawMarker.failWrite = true;
      expect(
        await container
            .read(accountSwitchCoordinatorProvider)
            .commitLogin(candidate: candidateB(), onReconnect: null),
        isFalse,
      );
      expect(
        await rawPending.read(),
        contains('refresh-b'),
        reason: '尚无持久撤销待办时，候选槽是唯一安全重试材料',
      );
      rawMarker.failWrite = false;
      when(
        () => auth.revokeServerSession(
          any(),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      ).thenAnswer((_) async => SessionRevocationResult.revoked);
      await container.read(accountRecoveryProvider.future);
      expect(await rawPending.read(), isNull);
      expect(await rawMarker.read(), isNull);
      expect(await rawStore.read(), contains('refresh-a'));
      expect(container.read(authSessionProvider)?.userId, userA);
      verify(
        () => auth.revokeServerSession(
          any(
            that: isA<ActiveCredential>().having(
              (value) => value.userId,
              'userId',
              userB,
            ),
          ),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      ).called(1);
    });

    test('撤销材料落盘失败时保留当前凭证和账号数据，允许用户重试', () async {
      await seedAccountA(withPending: false);
      rawMarker.failWrite = true;
      await expectLater(
        container.read(accountSwitchCoordinatorProvider).logout(),
        throwsA(isA<StateError>()),
      );
      expect(await rawStore.read(), contains('refresh-a'));
      expect(await repo.getLedgerById('ledger-a'), isNotNull);
      expect(container.read(authSessionProvider)?.userId, userA);
    });

    test('本地清理未完成时启动恢复不能撤销仍在使用的账号', () async {
      await seedAccountA(withPending: false);
      await container
          .read(secureAccountStoreProvider)
          .saveLogoutMarker(LogoutMarker(credential: credentialA()));
      await container.read(accountRecoveryProvider.future);
      expect(await rawStore.read(), contains('refresh-a'));
      expect(await rawMarker.read(), contains('refresh-a'));
      verifyNever(
        () => auth.revokeServerSession(
          any(),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      );
    });

    test('撤销暂时失败时安全槽保留轮换凭证，当前账号凭证仍为空', () async {
      await seedAccountA(withPending: false);
      when(
        () => auth.revokeServerSession(
          any(),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      ).thenAnswer((invocation) async {
        final persist =
            invocation.namedArguments[#persistRotatedCredential]
                as Future<void> Function(ActiveCredential);
        await persist(
          const ActiveCredential(
            userId: userA,
            deviceId: 'device-a',
            refreshToken: 'rotated-a',
          ),
        );
        throw StateError('网络不可用');
      });
      await container.read(accountSwitchCoordinatorProvider).logout();
      await pumpEventQueue();
      expect(await rawStore.read(), isNull);
      expect(await rawMarker.read(), contains('rotated-a'));
      expect(await rawMarker.read(), isNot(contains('refresh-a')));
      expect(container.read(authSessionProvider), isNull);
    });

    test('离线退出后跨启动保留撤销材料，服务端确认后才删除', () async {
      await seedAccountA(withPending: false);
      when(
        () => auth.revokeServerSession(
          any(),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/api/v1/auth/logout'),
          type: DioExceptionType.connectionError,
        ),
      );
      await container.read(accountSwitchCoordinatorProvider).logout();
      await pumpEventQueue();
      expect(await rawStore.read(), isNull);
      expect(await repo.getLedgerById('ledger-a'), isNull);
      expect(container.read(authSessionProvider), isNull);

      /// 重新装配启动恢复，仅复用落盘数据，不复用内存状态。
      Future<void> restartRecovery() async {
        final restarted = ProviderContainer(
          overrides: [
            apiConfigProvider.overrideWithValue(
              const ApiConfig(baseUrl: 'https://example.test'),
            ),
            authServiceProvider.overrideWithValue(auth),
            repositoryProvider.overrideWithValue(repo),
            secureAccountStoreProvider.overrideWithValue(
              SecureAccountStore(
                rawStore,
                pendingStore: rawPending,
                logoutMarkerStore: rawMarker,
              ),
            ),
          ],
        );
        try {
          await restarted.read(accountRecoveryProvider.future);
          expect(restarted.read(authSessionProvider), isNull);
        } finally {
          restarted.dispose();
        }
      }

      await restartRecovery();
      expect(
        await rawMarker.read(),
        contains('refresh-a'),
        reason: '重启仍离线时不能丢掉唯一的安全撤销材料',
      );
      when(
        () => auth.revokeServerSession(
          any(),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      ).thenAnswer((_) async => SessionRevocationResult.revoked);
      await restartRecovery();
      expect(await rawMarker.read(), isNull);
      expect(await rawStore.read(), isNull);
      verify(
        () => auth.revokeServerSession(
          any(),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      ).called(3);
    });

    test('离线切换后退出另一个账号，两个待撤销会话都可恢复', () async {
      await seedAccountA(withPending: false);
      when(
        () => auth.revokeServerSession(
          any(),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      ).thenThrow(StateError('网络不可用'));
      expect(
        await container
            .read(accountSwitchCoordinatorProvider)
            .commitLogin(candidate: candidateB(), onReconnect: null),
        isTrue,
      );
      expect(await rawMarker.read(), contains('refresh-a'));
      await container.read(accountSwitchCoordinatorProvider).logout();
      await pumpEventQueue();
      expect(await rawMarker.read(), contains('refresh-a'));
      expect(await rawMarker.read(), contains('refresh-b'));
      expect(await rawStore.read(), isNull);
      when(
        () => auth.revokeServerSession(
          any(),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      ).thenAnswer((_) async => SessionRevocationResult.revoked);
      await container.read(accountRecoveryProvider.future);
      expect(await rawMarker.read(), isNull);
      verify(
        () => auth.revokeServerSession(
          any(
            that: isA<ActiveCredential>().having(
              (value) => value.userId,
              'userId',
              userA,
            ),
          ),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      ).called(2);
      verify(
        () => auth.revokeServerSession(
          any(
            that: isA<ActiveCredential>().having(
              (value) => value.userId,
              'userId',
              userB,
            ),
          ),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      ).called(2);
    });

    test('正常登出：本机清理完成后后台撤销并清除 marker', () async {
      await seedAccountA(withPending: false);
      final localId = await repo.createLedger(
        name: '本机账本',
        storageMode: 'local',
        localSelfId: 'local-self',
      );
      final membersBefore = await (db.select(
        db.ledgerMembers,
      )..where((member) => member.ledgerId.equals(localId))).get();
      when(
        () => auth.revokeServerSession(
          any(),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      ).thenAnswer((_) async => SessionRevocationResult.revoked);
      await container.read(accountSwitchCoordinatorProvider).logout();
      expect(await rawStore.read(), isNull, reason: 'ActiveCredential 已删除');
      await pumpEventQueue();
      expect(await rawMarker.read(), isNull, reason: '撤销成功后 marker 清除');
      expect(container.read(accountStateProvider).status, AccountStatus.local);
      expect(
        await (db.select(
          db.ledgerMembers,
        )..where((member) => member.ledgerId.equals(localId))).get(),
        membersBefore,
        reason: '退出不重写本机成员身份、绑定或修改时间',
      );
      expect(
        await repo.getLedgerById('ledger-a'),
        isNull,
        reason: 'A 云数据域已 purge',
      );
      verify(
        () => auth.revokeServerSession(
          any(),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      ).called(1);
    });

    test('正常登出：未推送修改随账号域丢弃', () async {
      await seedAccountA();
      when(
        () => auth.revokeServerSession(
          any(),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      ).thenAnswer((_) async => SessionRevocationResult.revoked);
      await container.read(accountSwitchCoordinatorProvider).logout();
      expect(await rawStore.read(), isNull);
      expect(await repo.getLedgerById('ledger-a'), isNull);
      expect(await db.select(db.syncChanges).get(), isEmpty);
      expect(container.read(accountStateProvider).status, AccountStatus.local);
    });

    test('正常登出：云账本删除后同步冲突与拉取错误也必须清理', () async {
      await seedAccountA(withPending: false);
      final now = DateTime.now().toUtc();
      await db
          .into(db.syncConflicts)
          .insert(
            SyncConflictsCompanion.insert(
              id: 'resolved-conflict-a',
              accountId: d.Value(userA),
              ledgerId: d.Value('ledger-a'),
              entityType: 'transaction',
              entityId: 'tx-a',
              localPayload: '{}',
              remotePayload: '{}',
              baseRevision: 1,
              remoteRevision: 2,
              localMutationId: 'mutation-a',
              status: const d.Value('RESOLVED_REMOTE'),
              resolvedAt: d.Value(now),
            ),
          );
      await db
          .into(db.syncPullErrors)
          .insert(
            SyncPullErrorsCompanion.insert(
              changeId: 'change-a',
              accountId: d.Value(userA),
              ledgerId: const d.Value('ledger-a'),
              entityType: 'transaction',
              entityId: 'tx-a',
              action: 'upsert',
              rawChangeJson: '{}',
            ),
          );
      when(
        () => auth.revokeServerSession(
          any(),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      ).thenAnswer((_) async => SessionRevocationResult.revoked);

      await container.read(accountSwitchCoordinatorProvider).logout();

      expect(await db.select(db.syncConflicts).get(), isEmpty);
      expect(await db.select(db.syncPullErrors).get(), isEmpty);
    });

    test('服务端撤销失败：本地登出完成，marker 保留为 pending revocation', () async {
      await seedAccountA(withPending: false);
      when(
        () => auth.revokeServerSession(
          any(),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      ).thenThrow(StateError('网络不可用'));
      await container.read(accountSwitchCoordinatorProvider).logout();
      expect(await rawStore.read(), isNull, reason: '本地登出完成');
      expect(container.read(accountStateProvider).status, AccountStatus.local);
      final marker = await rawMarker.read();
      expect(marker, isNotNull, reason: '撤销失败保留 marker（pending revocation）');
      expect(marker, contains('refresh-a'));
    });

    test('登出只清理 A 的云账本，B 的账本及交易保留', () async {
      await seedAccountA(withPending: false);
      final otherId = await seedAccountCloudLedger('B 云账本', userB);
      // 直接落库交易（不登记同步变更）：保持无 pending 状态以便登出直达 purge。
      await db
          .into(db.transactions)
          .insert(
            TransactionsCompanion.insert(
              id: const Uuid().v4(),
              ledgerId: otherId,
              txType: 'expense',
              amount: '5.00',
              currencyCode: 'CNY',
              nativeAmount: '5.00',
              happenedAt: DateTime(2026, 7, 5),
              createdAt: DateTime.now().toUtc(),
              updatedAt: DateTime.now().toUtc(),
            ),
          );
      when(
        () => auth.revokeServerSession(
          any(),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      ).thenAnswer((_) async => SessionRevocationResult.revoked);

      await container.read(accountSwitchCoordinatorProvider).logout();

      expect(await repo.getLedgerById('ledger-a'), isNull, reason: 'A 域云账本已清');
      expect(
        await repo.getLedgerById(otherId),
        isNotNull,
        reason: '其他账号的云账本缓存保持隔离',
      );
      expect(
        await (db.select(
          db.transactions,
        )..where((t) => t.ledgerId.equals(otherId))).get(),
        hasLength(1),
        reason: '其他账号的交易不会随当前账号退出而删除',
      );
    });

    test('LOCAL 本地账本与 null scope 数据在任何清理中不动', () async {
      final localId = await repo.createLedger(
        name: '本地账本',
        storageMode: 'local',
        localSelfId: 'self-x',
      );
      await db
          .into(db.categories)
          .insert(
            CategoriesCompanion.insert(
              id: 'local-cat',
              name: '本地分类',
              kind: 'expense',
              level: 1,
              updatedAt: DateTime.now().toUtc(),
            ),
          );
      // 无 A 凭证：直接清内存状态
      await container.read(accountSwitchCoordinatorProvider).logout();
      expect(
        await repo.getLedgerById(localId),
        isNotNull,
        reason: 'LOCAL 账本绝不触碰',
      );
      expect(
        await repo.categoryStore.getCategoryById('local-cat'),
        isNotNull,
        reason: 'null scope 分类保留',
      );
    });

    test('登出：已确认A来源的历史本地引用复制分类原ID，无引用账号分类清除', () async {
      await seedAccountA(withPending: false);
      when(
        () => auth.revokeServerSession(
          any(),
          persistRotatedCredential: any(named: 'persistRotatedCredential'),
        ),
      ).thenAnswer((_) async => SessionRevocationResult.revoked);
      // 本地账本 + 交易引用账号域子分类（父链同属账号域）
      final localId = await repo.createLedger(
        name: '本地账本',
        storageMode: 'local',
        localSelfId: 'self-x',
      );
      await (db.update(db.ledgers)..where((l) => l.id.equals(localId))).write(
        const LedgersCompanion(originAccountId: d.Value(userA)),
      );
      final now = DateTime.now().toUtc();
      await db.batch((b) {
        b.insertAll(db.categories, [
          CategoriesCompanion.insert(
            id: 'acct-parent',
            name: '购物',
            kind: 'expense',
            level: 1,
            scopeAccountId: d.Value(userA),
            updatedAt: now,
          ),
          CategoriesCompanion.insert(
            id: 'acct-child',
            name: '服装',
            kind: 'expense',
            level: 2,
            parentId: d.Value('acct-parent'),
            scopeAccountId: d.Value(userA),
            updatedAt: now,
          ),
          CategoriesCompanion.insert(
            id: 'acct-unused',
            name: '无引用',
            kind: 'expense',
            level: 1,
            scopeAccountId: d.Value(userA),
            updatedAt: now,
          ),
        ]);
      });
      // 直接构造已有明确来源的历史弱引用，现代记账入口只接受该账本本地目录。
      await db
          .into(db.transactions)
          .insert(
            TransactionsCompanion.insert(
              id: 'legacy-local-reference',
              ledgerId: localId,
              txType: 'expense',
              amount: '1.00',
              happenedAt: DateTime(2026, 7, 5),
              categoryId: const d.Value('acct-child'),
              currencyCode: 'CNY',
              nativeAmount: '1.00',
              createdAt: now,
              updatedAt: now,
            ),
          );

      await container.read(accountSwitchCoordinatorProvider).logout();

      // 本地副本连同父链保留原 UUID，账号原目录按退出清理规则独立处理。
      final child = await (db.select(
        db.categories,
      )..where((c) => c.id.equals('acct-child'))).getSingle();
      expect(
        child.scopeAccountId,
        isNull,
        reason: '本地账本引用的账号域分类登出后迁回本地域，交易引用不悬空',
      );
      final parent = await (db.select(
        db.categories,
      )..where((c) => c.id.equals('acct-parent'))).getSingle();
      expect(parent.scopeAccountId, isNull, reason: '父链随子分类一并保留，避免父级悬空');
      // 无引用的账号域分类照旧删除（账号隔离）
      expect(
        await (db.select(
          db.categories,
        )..where((c) => c.id.equals('acct-unused'))).getSingleOrNull(),
        isNull,
        reason: '无本地引用的账号域分类随登出清除',
      );
      // 本地账本交易引用完好
      final tx = await (db.select(
        db.transactions,
      )..where((t) => t.ledgerId.equals(localId))).getSingle();
      expect(tx.categoryId, 'acct-child', reason: '交易分类引用在登出后仍有效');
    });
  });

  /// 无凭证时用户主动清理：四业务域残留全清，本机本与账号云端数据无关。
  test('一键清理已退出账号域清空四业务域残留并保留本机本', () async {
    final now = DateTime.now().toUtc();
    await seedBoundLedger(
      db,
      accountId: userA,
      id: 'orphan-ledger-a',
      name: 'A云账本',
    );
    await seedBoundLedger(
      db,
      accountId: userB,
      id: 'orphan-ledger-b',
      name: 'B云账本',
    );
    await db
        .into(db.dayBooks)
        .insert(
          DayBooksCompanion.insert(
            id: 'orphan-day-a',
            name: 'A日子',
            storageMode: const d.Value('cloud'),
            scopeAccountId: const d.Value(userA),
            serverRevision: const d.Value(0),
            createdAt: now,
            updatedAt: now,
          ),
        );
    await db
        .into(db.memoBooks)
        .insert(
          MemoBooksCompanion.insert(
            id: 'orphan-memo-a',
            name: 'A备忘',
            type: 'normal',
            storageMode: const d.Value('cloud'),
            scopeAccountId: const d.Value(userA),
            serverRevision: const d.Value(0),
            createdAt: now,
            updatedAt: now,
          ),
        );
    await db
        .into(db.fitnessSpaces)
        .insert(
          FitnessSpacesCompanion.insert(
            id: 'orphan-fitness-b',
            name: 'B健身',
            storageMode: const d.Value('cloud'),
            scopeAccountId: const d.Value(userB),
            serverRevision: const d.Value(0),
            createdAt: now,
            updatedAt: now,
          ),
        );
    await db
        .into(db.syncChanges)
        .insert(
          SyncChangesCompanion.insert(
            entityType: 'ledger',
            entityId: 'orphan-ledger-a',
            ledgerId: const d.Value('orphan-ledger-a'),
            action: 'upsert',
            payload: '{}',
            updatedAt: now,
            mutationId: const Uuid().v4(),
            accountId: const d.Value(userA),
          ),
        );
    final localId = await repo.createLedger(name: '本机账本', storageMode: 'local');
    final cache = container.read(cloudProfileCacheProvider);
    await cache.write(const CloudProfile(userId: userA, displayName: 'A'));
    await cache.write(const CloudProfile(userId: userB, displayName: 'B'));
    final downloads = container.read(cloudLedgerDownloadStoreProvider);
    await downloads.markPending(userA, 'orphan-ledger-a');

    final cleared = await container
        .read(accountSwitchCoordinatorProvider)
        .clearUnavailableAccountDomains();

    expect(cleared, 2);
    expect(await repo.getLedgerById('orphan-ledger-a'), isNull);
    expect(await repo.getLedgerById('orphan-ledger-b'), isNull);
    expect(
      await repo.getLedgerById(localId),
      isNotNull,
      reason: '本机本不属于任何账号域，清理旧账号不能删除',
    );
    expect(
      await (db.select(
        db.dayBooks,
      )..where((b) => b.id.equals('orphan-day-a'))).getSingleOrNull(),
      isNull,
    );
    expect(
      await (db.select(
        db.memoBooks,
      )..where((b) => b.id.equals('orphan-memo-a'))).getSingleOrNull(),
      isNull,
    );
    expect(
      await (db.select(
        db.fitnessSpaces,
      )..where((b) => b.id.equals('orphan-fitness-b'))).getSingleOrNull(),
      isNull,
    );
    expect(await db.select(db.syncChanges).get(), isEmpty);
    expect(cache.read(userA), isNull);
    expect(cache.read(userB), isNull);
    expect(await downloads.pending(userA), isEmpty);
  });

  test('存在有效凭证时一键清理拒绝执行', () async {
    await rawStore.write(credentialA().encode());
    await expectLater(
      container
          .read(accountSwitchCoordinatorProvider)
          .clearUnavailableAccountDomains(),
      throwsA(isA<StateError>()),
    );
  });
}
