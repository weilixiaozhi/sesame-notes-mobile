part of 'db.dart';

/// 普通笔记的本类型标识；结构迁移不依赖领域模型，按 SQL 值直接筛选。
const _normalBookType = 'normal';

/// 结构 16 重建 memo_entries：放宽普通笔记顺序键约束，并为历史普通笔记回填展示顺序。
extension _Schema16DatabaseUpgrade on SesameDatabase {
  /// 15 -> 16 的结构增量：重建表后按当前定义创建索引与触发器。
  ///
  /// SQLite 不能原地修改 CHECK 约束，只能改名旧表后按 drift 当前定义新建。
  /// 所有语句由调用方的事务包裹，任一失败都恢复原表、原版本和原数据。
  Future<void> _applySchema16Upgrade(Migrator migrator) async {
    // 旧表的索引与触发器随改名保留在临时表上，先移除才能重建同名对象。
    await customStatement(
      'ALTER TABLE memo_entries RENAME TO memo_entries_schema15',
    );
    for (final row in await customSelect(
      "SELECT type,name FROM sqlite_master WHERE tbl_name='memo_entries_schema15' "
      "AND type IN ('index','trigger') AND name NOT LIKE 'sqlite_autoindex_%'",
    ).get()) {
      final type = row.read<String>('type').toUpperCase();
      final name = row.read<String>('name');
      await customStatement('DROP $type "$name"');
    }
    await migrator.createTable(memoEntries);
    // 列集合不变，显式列名拷贝避免列序变化影响数据；rowid 顺序保持旧行相对先后。
    const columns =
        'id,memo_book_id,book_type,title,body_format,body,order_key,'
        'server_revision,created_at,updated_at,deleted_at,source_entry_id,'
        'source_conflict_id';
    await customStatement(
      'INSERT INTO memo_entries ($columns) '
      'SELECT $columns FROM memo_entries_schema15 ORDER BY rowid',
    );
    await _backfillNormalOrder();
    await customStatement('DROP TABLE memo_entries_schema15');
    for (final statement in memoEntryObjectsSql) {
      await customStatement(statement);
    }
  }

  /// 为每个普通本的活动条目回填顺序：最近的编辑排在最上，分配 n-1..0。
  ///
  /// 展示规则是 order_key 越大越靠上，因此 `updated_at DESC, id ASC` 的第一条
  /// 得到最大键，升级后视觉顺序与升级前按最近编辑排列一致。
  Future<void> _backfillNormalOrder() async {
    final totalRows = await customSelect(
      'SELECT memo_book_id,count(*) AS total FROM memo_entries '
      'WHERE book_type=? AND deleted_at IS NULL GROUP BY memo_book_id',
      variables: [Variable(_normalBookType)],
    ).get();
    final totals = <String, int>{
      for (final row in totalRows)
        row.read<String>('memo_book_id'): row.read<int>('total'),
    };
    if (totals.isEmpty) return;
    final rows = await customSelect(
      'SELECT id,memo_book_id FROM memo_entries '
      'WHERE book_type=? AND deleted_at IS NULL '
      'ORDER BY memo_book_id,updated_at DESC,id ASC',
      variables: [Variable(_normalBookType)],
    ).get();
    final offsets = <String, int>{};
    for (final row in rows) {
      final bookId = row.read<String>('memo_book_id');
      final offset = offsets[bookId] ?? 0;
      offsets[bookId] = offset + 1;
      await customStatement('UPDATE memo_entries SET order_key=? WHERE id=?', [
        totals[bookId]! - 1 - offset,
        row.read<String>('id'),
      ]);
    }
  }
}
