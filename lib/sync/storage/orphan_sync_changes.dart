import 'package:drift/drift.dart' as d;

import 'package:sesame_notes/core/logging/logger_service.dart';
import 'package:sesame_notes/data/db.dart';

/// 解析变更所归属的云端本账号：仅当父本确为云本且存在时返回账号 id。
///
/// 本机本、缺失父本和账号级实体一律返回 null；调用方据此决定是否认领或拒绝登记，
/// 不能把本机本数据误认成可同步数据。
Future<String?> cloudChangeAccountId(
  SesameDatabase db, {
  required String entityType,
  required String entityId,
  String? ledgerId,
  String? dayBookId,
  String? memoBookId,
  String? fitnessSpaceId,
}) async {
  try {
    // 账本自身的父本边界就是 entity_id，不是 ledger_id。
    if (entityType == 'ledger') {
      final ledger = await (db.select(
        db.ledgers,
      )..where((l) => l.id.equals(entityId))).getSingleOrNull();
      return ledger != null && ledger.storageMode == 'cloud'
          ? ledger.scopeAccountId
          : null;
    }
    if (ledgerId != null) {
      final ledger = await (db.select(
        db.ledgers,
      )..where((l) => l.id.equals(ledgerId))).getSingleOrNull();
      return ledger != null && ledger.storageMode == 'cloud'
          ? ledger.scopeAccountId
          : null;
    }
    if (dayBookId != null) {
      final book = await (db.select(
        db.dayBooks,
      )..where((b) => b.id.equals(dayBookId))).getSingleOrNull();
      return book != null && book.storageMode == 'cloud'
          ? book.scopeAccountId
          : null;
    }
    if (memoBookId != null) {
      final book = await (db.select(
        db.memoBooks,
      )..where((b) => b.id.equals(memoBookId))).getSingleOrNull();
      return book != null && book.storageMode == 'cloud'
          ? book.scopeAccountId
          : null;
    }
    if (fitnessSpaceId != null) {
      final space = await (db.select(
        db.fitnessSpaces,
      )..where((s) => s.id.equals(fitnessSpaceId))).getSingleOrNull();
      return space != null && space.storageMode == 'cloud'
          ? space.scopeAccountId
          : null;
    }
    return null;
  } catch (error, stackTrace) {
    logger.error(
      'SyncClaim',
      '解析变更父本归属失败: $entityType/$entityId',
      safeErrorSummary(error),
      stackTrace,
    );
    rethrow;
  }
}

/// 认领历史无归属变更：父本确为当前账号云本时写入 account_id，其余保持原样。
///
/// 只处理尚未推送的队列行；本机本、缺失父本或他账号云本的变更保留在本地，
/// 不推送到当前账号，也不删除用户数据。
Future<int> claimOrphanSyncChanges(
  SesameDatabase db, {
  required String accountId,
}) async {
  if (accountId.isEmpty) return 0;
  try {
    return await db.transaction(() async {
      final rows = await (db.select(
        db.syncChanges,
      )..where((c) => c.accountId.isNull() & c.pushedAt.isNull())).get();
      var claimed = 0;
      var retained = 0;
      for (final row in rows) {
        final owner = await cloudChangeAccountId(
          db,
          entityType: row.entityType,
          entityId: row.entityId,
          ledgerId: row.ledgerId,
          dayBookId: row.dayBookId,
          memoBookId: row.memoBookId,
          fitnessSpaceId: row.fitnessSpaceId,
        );
        // 只有父本账号与当前登录账号一致才认领，避免跨账号推送历史残留。
        if (owner != accountId) {
          retained++;
          continue;
        }
        await (db.update(db.syncChanges)..where((c) => c.id.equals(row.id)))
            .write(SyncChangesCompanion(accountId: d.Value(accountId)));
        claimed++;
      }
      if (retained > 0) {
        logger.warning('SyncClaim', '保留 $retained 条无法归属当前账号的变更，不参与推送');
      }
      return claimed;
    });
  } catch (error, stackTrace) {
    logger.error(
      'SyncClaim',
      '认领历史无归属变更失败，原队列保持',
      safeErrorSummary(error),
      stackTrace,
    );
    rethrow;
  }
}
