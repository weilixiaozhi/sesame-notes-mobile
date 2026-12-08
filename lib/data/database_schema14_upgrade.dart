part of 'db.dart';

/// 待删列的名称、SQL 类型、非空标记和 SQL 默认值。
typedef _RetiredColumn = (String, String, int, String?);

const _schema10RemovedColumns = <String, List<_RetiredColumn>>{
  'ledgers': [('origin_last_revision', 'INTEGER', 0, null)],
  'sync_state': [
    ('last_push_at', 'INTEGER', 0, null),
    ('last_pull_at', 'INTEGER', 0, null),
  ],
  'sync_pull_errors': [
    ('user_action', 'TEXT', 0, null),
    ('error_message', 'TEXT', 0, null),
  ],
};

const _schema11RemovedColumns = <String, List<_RetiredColumn>>{
  'ledger_members': [('origin_account_id', 'TEXT', 0, null)],
  'sync_pull_errors': [
    ('first_seen_at', 'INTEGER', 1, null),
    ('last_attempt_at', 'INTEGER', 1, null),
    ('attempt_count', 'INTEGER', 1, '1'),
  ],
};

/// 结构 13 新增的云端历史缓存表；12 及更早来源都不存在此表。
const _cloudHistoryCacheTable = 'cloud_record_edit_histories';

/// 结构 14 新增的备忘录图片表；13 及更早来源都不存在此表。
const _memoMediaTable = 'memo_media';

/// 结构 15 新增的服务端分摊 UUID 列；14 及更早来源都不存在此列。
const _splitIdColumn = 'split_id';

/// 指定来源版本需要移除的停用列；结构 12 起这些列已不存在。
List<Map<String, List<_RetiredColumn>>> _retiredColumnsFor(int from) => [
  if (from == 10) _schema10RemovedColumns,
  if (from == 10 || from == 11) _schema11RemovedColumns,
];

/// 活动库使用单一受支持的结构升级入口；备份恢复用同一入口升级隔离副本，只读连接不迁移。
extension _Schema14DatabaseUpgrade on SesameDatabase {
  /// 来源校验、结构增量、版本提交和完整性核验共用事务，任何失败都恢复原结构和所有记录。
  ///
  /// 支持 10..15 来源：10..13 先补齐结构 14 的删列与建表，再由结构 15 步骤补分摊 UUID 列；
  /// 14、15 逐级执行对应增量，最后统一重建备忘录表以支持普通笔记手动顺序。
  Future<void> _upgradeDatabase(Migrator migrator, int from, int to) async {
    try {
      if (from < 10 || from > 15 || to != currentSchemaVersion) {
        throw StateError('本机数据库版本不受支持，请保留原文件并使用受支持的版本处理；当前数据未修改。');
      }
      final hasRecoveryLogs = from == 10;
      final retiredColumns = _retiredColumnsFor(from);
      // 来源必须恰好是当前结构缺少这些表/列的状态，多余或缺失结构都拒绝。
      final absentTables = {
        if (from < 13) _cloudHistoryCacheTable,
        if (from < 14) _memoMediaTable,
      };
      final absentColumns = {
        if (from < 15) 'transaction_splits': {_splitIdColumn},
      };
      await transaction(() async {
        // 来源校验先按“待建表尚未创建、后续列尚未添加”核对，避免合法旧库被新增结构误判为缺表。
        await _requireColumnCleanupStructure(
          retiredColumns,
          hasRecoveryLogs,
          absentTables: absentTables,
          absentColumns: absentColumns,
        );
        // 15 与 16 的列集合相同，只能靠普通笔记旧 CHECK 识别伪装成 15 的当前结构。
        await _requireMemoEntryOrderCheck(legacy: true);
        await _requireColumnCleanupIntegrity();

        // 结构 14 的删列与建表先于结构 15 的增量执行，顺序决定最终结构的唯一形态。
        if (from < 14) await _applySchema14Upgrade(migrator, from);
        if (from < 15) await _applySchema15Upgrade();
        await _applySchema16Upgrade(migrator);

        await customStatement('PRAGMA user_version=$to');
        await _requireColumnCleanupStructure(const [], false);
        // 重建后必须已经是结构 16 的普通笔记约束，避免事务留下半迁移结构。
        await _requireMemoEntryOrderCheck(legacy: false);
        await _requireColumnCleanupIntegrity();
        final version = await customSelect('PRAGMA user_version').getSingle();
        if (version.read<int>('user_version') != to) {
          throw StateError(incompleteSchemaMessage);
        }
      });
    } catch (error, stack) {
      logger.error(
        'Database',
        '本机数据库结构升级失败：来源版本=$from，目标版本=$to',
        safeErrorSummary(error),
        stack,
      );
      rethrow;
    }
  }

  /// 按已发布结构核验 memo_entries 的普通笔记顺序键约束形态。
  Future<void> _requireMemoEntryOrderCheck({required bool legacy}) async {
    final rows = await customSelect(
      "SELECT sql FROM sqlite_master WHERE type='table' AND name='memo_entries'",
    ).get();
    final sql = rows.isEmpty
        ? ''
        : rows.single.readNullable<String>('sql') ?? '';
    final marker = legacy
        ? legacyMemoEntryNormalOrderCheck
        : memoEntryNormalOrderCheck;
    if (!sql.contains(marker)) throw StateError(incompleteSchemaMessage);
  }

  /// 10..13 -> 14 的结构增量：删除停用列、移除恢复日志、创建云端历史缓存与图片表。
  Future<void> _applySchema14Upgrade(Migrator migrator, int from) async {
    final hasRecoveryLogs = from == 10;
    final retiredColumns = _retiredColumnsFor(from);

    // 原生 DROP COLUMN 保留行身份、其余字段、索引及触发器；依赖目标列的未知对象使事务失败。
    for (final group in retiredColumns) {
      for (final entry in group.entries) {
        for (final (name, _, _, _) in entry.value) {
          await customStatement(
            'ALTER TABLE "${entry.key}" DROP COLUMN "$name"',
          );
        }
      }
    }
    if (hasRecoveryLogs) await customStatement('DROP TABLE recovery_logs');

    // 缓存表只承载可重新获取的云端历史，不影响任何既有业务行。
    if (from < 13) {
      await migrator.createTable(cloudRecordEditHistories);
      await customStatement(
        'CREATE INDEX idx_cloud_record_edit_histories_record_id '
        'ON cloud_record_edit_histories (record_id)',
      );
    }

    // 图片字节随笔记保存在同一数据库，备份、恢复和账号域清理共用既有约束。
    await migrator.createTable(memoMedia);
    await customStatement(
      'CREATE INDEX idx_memo_media_scope ON memo_media (scope_account_id,created_at,id)',
    );
    await customStatement(
      'CREATE INDEX idx_memo_media_entry ON memo_media (entry_id)',
    );
  }

  /// 核验全部表、列类型、空值、默认值和主键；来源只接受声明的待删列、待删表、待建表和后续新增列。
  Future<void> _requireColumnCleanupStructure(
    List<Map<String, List<_RetiredColumn>>> retiredColumns,
    bool hasRecoveryLogs, {
    Set<String> absentTables = const {},
    Map<String, Set<String>> absentColumns = const {},
  }) async {
    try {
      final tables = (await customSelect(
        "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'",
      ).get()).map((row) => row.read<String>('name')).toSet();
      final expectedTables = allTables
          .map((table) => table.actualTableName)
          .toSet();
      if (hasRecoveryLogs) expectedTables.add('recovery_logs');
      expectedTables.removeAll(absentTables);
      if (tables.length != expectedTables.length ||
          !tables.containsAll(expectedTables)) {
        throw StateError(incompleteSchemaMessage);
      }
      for (final table in allTables) {
        final name = table.actualTableName;
        // 待建表在升级前不存在，跳过列核验；其余表必须逐列匹配。
        if (absentTables.contains(name)) continue;
        final columns = await customSelect('PRAGMA table_info("$name")').get();
        final actual = {
          for (final column in columns) column.read<String>('name'): column,
        };
        final absentForTable = absentColumns[name] ?? const <String>{};
        // 后续版本新增的列在来源中必须不存在；来源结构不能提前携带目标列。
        if (absentForTable.any(actual.containsKey)) {
          throw StateError(incompleteSchemaMessage);
        }
        final expectedNames = table.$columns
            .map((column) => column.$name)
            .where((column) => !absentForTable.contains(column))
            .toSet();
        for (final group in retiredColumns) {
          for (final (column, type, notNull, defaultValue)
              in group[name] ?? const <_RetiredColumn>[]) {
            expectedNames.add(column);
            final stored = actual[column];
            if (stored == null ||
                stored.read<String>('type').toUpperCase() != type ||
                stored.read<int>('notnull') != notNull ||
                stored.readNullable<String>('dflt_value') != defaultValue ||
                stored.read<int>('pk') != 0) {
              throw StateError(incompleteSchemaMessage);
            }
          }
        }
        if (actual.length != expectedNames.length ||
            !actual.keys.toSet().containsAll(expectedNames)) {
          throw StateError(incompleteSchemaMessage);
        }
        for (final column in table.$columns) {
          // 来源尚未添加的列已在上面确认不存在，不参与来源类型核验。
          if (absentForTable.contains(column.$name)) continue;
          final stored = actual[column.$name]!;
          final context = GenerationContext.fromDb(
            this,
            supportsVariables: false,
          );
          final expectedType = column.type.sqlTypeName(context).toUpperCase();
          final defaultExpression = column.defaultValue;
          defaultExpression?.writeInto(context);
          final expectedDefault = defaultExpression == null
              ? null
              : context.sql;
          final actualDefault = stored.readNullable<String>('dflt_value');
          final defaultMatches =
              actualDefault == expectedDefault ||
              actualDefault != null &&
                  expectedDefault != null &&
                  (actualDefault == '($expectedDefault)' ||
                      expectedDefault == '($actualDefault)');
          if (stored.read<String>('type').toUpperCase() != expectedType ||
              stored.read<int>('notnull') != (column.$nullable ? 0 : 1) ||
              !defaultMatches ||
              (stored.read<int>('pk') > 0) !=
                  table.$primaryKey.contains(column)) {
            throw StateError(incompleteSchemaMessage);
          }
        }
      }
      if (hasRecoveryLogs) await _requireRetiredRecoveryTable();
    } catch (error, stack) {
      logger.error('Database', '本机数据库结构核验失败', safeErrorSummary(error), stack);
      rethrow;
    }
  }

  /// 待移除表必须具备完整已知列，且不能被其他表、视图或触发器依赖。
  Future<void> _requireRetiredRecoveryTable() async {
    try {
      const expected = {
        'id': ('INTEGER', 1, 1),
        'created_at': ('INTEGER', 1, 0),
        'source_backup_name': ('TEXT', 1, 0),
        'target_ledger_id': ('TEXT', 0, 0),
        'action': ('TEXT', 1, 0),
        'result': ('TEXT', 1, 0),
        'detail': ('TEXT', 0, 0),
      };
      final columns = await customSelect(
        'PRAGMA table_info(recovery_logs)',
      ).get();
      if (columns.length != expected.length) {
        throw StateError(incompleteSchemaMessage);
      }
      for (final column in columns) {
        final name = column.read<String>('name');
        final shape = expected[name];
        final defaultValue = column.readNullable<String>('dflt_value');
        if (shape == null ||
            column.read<String>('type').toUpperCase() != shape.$1 ||
            column.read<int>('notnull') != shape.$2 ||
            column.read<int>('pk') != shape.$3 ||
            (name == 'created_at'
                ? defaultValue !=
                          "CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)" &&
                      defaultValue !=
                          "(CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))"
                : defaultValue != null)) {
          throw StateError(incompleteSchemaMessage);
        }
      }
      final dependencies = await customSelect(
        "SELECT name FROM sqlite_master WHERE sql IS NOT NULL AND "
        "((tbl_name='recovery_logs' AND type IN ('index','trigger')) OR "
        "(type IN ('trigger','view') AND lower(sql) LIKE '%recovery_logs%'))",
      ).get();
      if (dependencies.isNotEmpty) throw StateError(incompleteSchemaMessage);
      for (final table in allTables) {
        final references = await customSelect(
          'PRAGMA foreign_key_list("${table.actualTableName}")',
        ).get();
        if (references.any(
          (row) => row.read<String>('table').toLowerCase() == 'recovery_logs',
        )) {
          throw StateError(incompleteSchemaMessage);
        }
      }
    } catch (error, stack) {
      logger.error(
        'Database',
        '本机待清理表结构或依赖核验失败',
        safeErrorSummary(error),
        stack,
      );
      rethrow;
    }
  }

  /// 升级前后均验收数据库页与外键，损坏或悬空引用不得进入已完成状态。
  Future<void> _requireColumnCleanupIntegrity() async {
    try {
      final rows = await customSelect('PRAGMA quick_check').get();
      if (rows.length != 1 ||
          rows.single.data.values.single != 'ok' ||
          (await customSelect('PRAGMA foreign_key_check').get()).isNotEmpty) {
        throw StateError(incompleteSchemaMessage);
      }
    } catch (error, stack) {
      logger.error('Database', '本机数据库完整性核验失败', safeErrorSummary(error), stack);
      rethrow;
    }
  }
}
