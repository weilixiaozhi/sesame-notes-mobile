part of 'db.dart';

/// 结构 15 只给分摊行补服务端 UUID 列和查询索引，不改动其他表。
extension _Schema15DatabaseUpgrade on SesameDatabase {
  /// 14 -> 15 的结构增量：可空列让本地既有行保持未同步状态，索引按交易与 UUID 定位。
  ///
  /// 由 [SesameDatabase._upgradeDatabase] 在来源核验通过后按需调用，更早来源
  /// 先经结构 14 步骤补齐前序结构；所有结构增量与版本提交处于同一事务，
  /// 任一语句失败都回滚。
  Future<void> _applySchema15Upgrade() async {
    await customStatement(
      'ALTER TABLE transaction_splits ADD COLUMN split_id TEXT',
    );
    await customStatement(transactionSplitsSplitIndexSql);
  }
}
