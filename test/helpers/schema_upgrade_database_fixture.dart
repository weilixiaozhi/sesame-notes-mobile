import 'dart:convert';
import 'dart:io';

import 'package:sesame_notes/core/logging/logger_service.dart';
import 'package:sesame_notes/data/db.dart' show memoEntryObjectsSql;
import 'package:sqlite3/sqlite3.dart' as sql;

const schemaTenAccount = '10000000-0000-4000-8000-000000000001';
const schemaTenDevice = '10000000-0000-4000-8000-000000000002';
const schemaTenSeconds = 1792371723;
const schemaTenMilliseconds = 1792371723947;
const schemaTenAmount = '12345678901234567890.1234567890';
const schemaTenFrozen =
    '{\n  "mutation_id": "unchanged-mutation",\n'
    '  "payload": {"amount":"12.3400","exclude_from_stats":true,"extra":[1,2]}\n}';

/// 结构 16 之前的备忘录表定义：普通笔记顺序键只允许为空，其余约束与当前一致。
const legacyMemoEntriesTableSql =
    'CREATE TABLE "memo_entries" ("id" TEXT NOT NULL, '
    '"memo_book_id" TEXT NOT NULL, "book_type" TEXT NOT NULL, '
    '"title" TEXT NOT NULL, "body_format" TEXT NULL, "body" TEXT NULL, '
    '"order_key" INTEGER NULL, "server_revision" INTEGER NULL, '
    '"created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, '
    '"deleted_at" INTEGER NULL, "source_entry_id" TEXT NULL, '
    '"source_conflict_id" TEXT NULL UNIQUE, PRIMARY KEY ("id"), '
    'FOREIGN KEY (memo_book_id,book_type) REFERENCES memo_books(id,type) '
    'ON DELETE CASCADE, CHECK (server_revision IS NULL OR server_revision >= 0), '
    "CHECK ((book_type='normal' AND body_format IS NOT NULL AND "
    "body_format = 'delta_v1' AND body IS NOT NULL AND json_valid(body) AND "
    "order_key IS NULL) OR (book_type='credentials' AND body_format IS NOT NULL "
    "AND body_format = 'fields_v1' AND body IS NOT NULL AND json_valid(body) AND "
    'order_key IS NOT NULL AND order_key >= 0)))';

/// 把当前结构 16 的备忘录表按结构 15 的发布形态重建，供旧备份与旧版本来源夹具使用。
///
/// 普通笔记顺序键在旧结构中必须为空；账号卡片顺序键原样保留。索引与触发器
/// 使用与首次建库相同的语句重建，其他列逐字段原样拷贝。
void downgradeMemoEntriesToLegacyStructure(sql.Database raw) {
  try {
    raw.execute('PRAGMA foreign_keys=OFF');
    raw.execute(
      "UPDATE memo_entries SET order_key=NULL WHERE book_type='normal'",
    );
    raw.execute('ALTER TABLE memo_entries RENAME TO memo_entries_previous');
    for (final row in raw.select(
      "SELECT type,name FROM sqlite_master WHERE tbl_name='memo_entries_previous' "
      "AND type IN ('index','trigger') AND name NOT LIKE 'sqlite_autoindex_%'",
    )) {
      raw.execute(
        'DROP ${row['type'].toString().toUpperCase()} "${row['name']}"',
      );
    }
    raw.execute(legacyMemoEntriesTableSql);
    const columns =
        'id,memo_book_id,book_type,title,body_format,body,order_key,'
        'server_revision,created_at,updated_at,deleted_at,source_entry_id,'
        'source_conflict_id';
    raw.execute(
      'INSERT INTO memo_entries ($columns) '
      'SELECT $columns FROM memo_entries_previous',
    );
    raw.execute('DROP TABLE memo_entries_previous');
    for (final statement in memoEntryObjectsSql) {
      raw.execute(statement);
    }
  } catch (error, stack) {
    logger.error(
      'SchemaUpgradeFixture',
      '重建结构15备忘录表失败',
      safeErrorSummary(error),
      stack,
    );
    rethrow;
  }
}

/// 按固定 SQL 结构创建指定版本的独立文件，并写入覆盖各业务域的原始数据。
Future<void> createSchemaUpgradeDatabaseFixture(File file, int version) async {
  sql.Database? raw;
  try {
    if (version < 10 || version > 15) {
      throw ArgumentError.value(version, 'version', '无对应的数据库测试夹具');
    }
    final fixture =
        jsonDecode(
              await File(
                'test/fixtures/database_schema10/schema.json',
              ).readAsString(),
            )
            as Map<String, dynamic>;
    if (fixture['schema_version'] != 10) {
      throw StateError('测试结构版本不符');
    }
    raw = sql.sqlite3.open(file.path);
    raw.execute('PRAGMA foreign_keys=OFF');
    raw.execute('BEGIN');
    try {
      for (final object in fixture['objects'] as List<dynamic>) {
        raw.execute((object as Map<String, dynamic>)['sql'] as String);
      }
      _seedSchemaTenRows(raw);
      raw.execute('UPDATE ledgers SET origin_last_revision=7');
      raw.execute("UPDATE sync_pull_errors SET user_action='retry_requested'");
      for (final table in [
        'ledgers',
        'recurring_transactions',
        'exchange_rate_overrides',
      ]) {
        raw.execute(
          'UPDATE $table SET updated_at=updated_at*1000,deleted_at=deleted_at*1000',
        );
      }
      raw.execute('UPDATE ledger_members SET updated_at=updated_at*1000');
      if (version >= 11) {
        // 用固定 DDL 构造已发布的版本 11，测试来源独立于当前迁移代码。
        for (final statement in [
          'ALTER TABLE ledgers DROP COLUMN origin_last_revision',
          'ALTER TABLE sync_state DROP COLUMN last_push_at',
          'ALTER TABLE sync_state DROP COLUMN last_pull_at',
          'ALTER TABLE sync_pull_errors DROP COLUMN user_action',
          'ALTER TABLE sync_pull_errors DROP COLUMN error_message',
          'DROP TABLE recovery_logs',
        ]) {
          raw.execute(statement);
        }
      }
      if (version >= 12) {
        // 版本 12 继续移除成员来源缓存和拉取错误的展示字段。
        for (final statement in [
          'ALTER TABLE ledger_members DROP COLUMN origin_account_id',
          'ALTER TABLE sync_pull_errors DROP COLUMN first_seen_at',
          'ALTER TABLE sync_pull_errors DROP COLUMN last_attempt_at',
          'ALTER TABLE sync_pull_errors DROP COLUMN attempt_count',
        ]) {
          raw.execute(statement);
        }
      }
      if (version >= 13) {
        // 版本 13 新增可重建的云端历史缓存表。
        raw.execute(
          'CREATE TABLE cloud_record_edit_histories('
          'id TEXT NOT NULL,'
          'record_id TEXT NOT NULL,'
          'version INTEGER NOT NULL,'
          'operator_member_id TEXT NULL,'
          'operator_display_name TEXT NULL,'
          'changes TEXT NOT NULL,'
          'created_at INTEGER NOT NULL,'
          'PRIMARY KEY(id),'
          'UNIQUE(record_id,version),'
          'FOREIGN KEY(record_id) REFERENCES transactions(id) ON DELETE CASCADE)',
        );
        raw.execute(
          'CREATE INDEX idx_cloud_record_edit_histories_record_id '
          'ON cloud_record_edit_histories(record_id)',
        );
      }
      if (version >= 14) {
        // 版本 14 新增可重建的备忘录图片表，业务行不依赖该表。
        raw.execute(
          'CREATE TABLE memo_media('
          'id TEXT NOT NULL,'
          'scope_account_id TEXT NULL,'
          'entry_id TEXT NULL,'
          'mime TEXT NOT NULL,'
          'byte_size INTEGER NOT NULL,'
          'sha256 TEXT NOT NULL,'
          'bytes BLOB NOT NULL,'
          'upload_state TEXT NOT NULL,'
          'created_at INTEGER NOT NULL,'
          'PRIMARY KEY(id))',
        );
        raw.execute(
          'CREATE INDEX idx_memo_media_scope '
          'ON memo_media(scope_account_id,created_at,id)',
        );
        raw.execute(
          'CREATE INDEX idx_memo_media_entry ON memo_media(entry_id)',
        );
      }
      if (version >= 15) {
        // 版本 15 给分摊行补服务端 UUID 列和查询索引。
        raw.execute('ALTER TABLE transaction_splits ADD COLUMN split_id TEXT');
        raw.execute(
          'CREATE INDEX idx_transaction_splits_split '
          'ON transaction_splits(transaction_id,split_id)',
        );
      }
      raw.execute('PRAGMA user_version=$version');
      if (raw.select('PRAGMA foreign_key_check').isNotEmpty) {
        throw StateError('测试夹具存在未满足的外键');
      }
      raw.execute('COMMIT');
    } catch (_) {
      raw.execute('ROLLBACK');
      rethrow;
    }
  } catch (error, stack) {
    logger.error(
      'SchemaUpgradeFixture',
      '创建本机数据库测试夹具失败：版本=$version',
      safeErrorSummary(error),
      stack,
    );
    rethrow;
  } finally {
    raw?.close();
  }
}

/// 同时保留本地与账号域、原始金额文本、毫秒正文及秒时间字段。
void _seedSchemaTenRows(sql.Database raw) {
  raw.execute(
    'INSERT INTO ledgers(id,name,updated_at,deleted_at,self_member_id,created_at) '
    "VALUES('ledger','本地账本',?,?,'local-member',?)",
    [schemaTenSeconds, schemaTenSeconds + 20, schemaTenSeconds - 100],
  );
  raw.execute(
    'INSERT INTO ledgers(id,name,storage_mode,scope_account_id,owner_account_id,'
    'sync_id,updated_at,created_at,self_member_id) '
    "VALUES('cloud-ledger','账号账本','cloud',?,?,'cloud-binding',?,?,'cloud-member')",
    [
      schemaTenAccount,
      schemaTenAccount,
      schemaTenSeconds + 1,
      schemaTenSeconds - 100,
    ],
  );
  for (final (id, ledger, type, linked, deleted) in [
    ('local-member', 'ledger', 'LOCAL', null, null),
    ('deleted-member', 'ledger', 'PLACEHOLDER', null, schemaTenSeconds + 20),
    ('cloud-member', 'cloud-ledger', 'REGISTERED', schemaTenAccount, null),
  ]) {
    raw.execute(
      'INSERT INTO ledger_members(id,ledger_id,display_name,member_type,'
      'linked_account_id,origin_member_id,origin_account_id,joined_at,created_at,updated_at,deleted_at) '
      'VALUES(?,?,?,?,?,?,?,?,?,?,?)',
      [
        id,
        ledger,
        '保留成员 $id',
        type,
        linked,
        '保留成员来源 $id',
        '待清理成员来源账号 $id',
        schemaTenSeconds - 50,
        schemaTenSeconds - 100,
        schemaTenSeconds,
        deleted,
      ],
    );
  }
  for (final scope in ['', schemaTenAccount]) {
    raw.execute(
      'INSERT INTO categories(id,name,kind,level,scope_account_id,updated_at,'
      'deleted_at,observed_cloud_state) '
      "VALUES('category','保留分类','expense',1,?,?,?,?)",
      [
        scope,
        schemaTenMilliseconds,
        schemaTenMilliseconds + 20,
        '{ "extra": "保留分类证据" }',
      ],
    );
  }
  raw.execute(
    'INSERT INTO transactions(id,ledger_id,tx_type,amount,happened_at,currency_code,'
    'native_amount,created_at,updated_at,deleted_at,created_by_member_id,'
    'payer_member_id,aa_mode,note,category_id) '
    "VALUES('transaction','ledger','expense',? ,?,'CNY',?,?,?,?,"
    "'local-member','deleted-member',2,'保留账单原文','category')",
    [
      schemaTenAmount,
      schemaTenSeconds - 10,
      schemaTenAmount,
      schemaTenSeconds - 100,
      schemaTenSeconds,
      schemaTenSeconds + 20,
    ],
  );
  raw.execute(
    'INSERT INTO transaction_splits(transaction_id,member_id,amount) '
    "VALUES('transaction','deleted-member','12.3400')",
  );
  raw.execute(
    'INSERT INTO record_edit_histories(record_id,version,operator_member_id,summary,created_at) '
    "VALUES('transaction',2,'local-member','保留编辑历史',?)",
    [schemaTenSeconds],
  );
  raw.execute(
    'INSERT INTO recurring_transactions(id,ledger_id,tx_type,amount,currency_code,'
    'frequency,start_date,updated_at,deleted_at,created_at) '
    "VALUES('rule','ledger','expense','12.3400','CNY','monthly',?,?,?,?)",
    [
      schemaTenSeconds - 100,
      schemaTenSeconds,
      schemaTenSeconds + 20,
      schemaTenSeconds - 100,
    ],
  );
  raw.execute(
    'INSERT INTO exchange_rate_overrides(id,base_currency,quote_currency,rate,'
    "updated_at,deleted_at) VALUES('rate','USD','CNY','7.123456789123456789',?,?)",
    [schemaTenSeconds, schemaTenSeconds + 20],
  );
  raw.execute(
    'INSERT INTO exchange_rates(base_currency,quote_currency,rate_date,rate,source,fetched_at) '
    "VALUES('USD','CNY','2026-11-03','7.123456789123456789','server',?)",
    [schemaTenSeconds],
  );
  raw.execute(
    'INSERT INTO shared_ledger_categories(ledger_id,category_id,name,kind,updated_at,deleted_at) '
    "VALUES('cloud-ledger','category','共享分类','expense',?,?)",
    [schemaTenMilliseconds, schemaTenMilliseconds + 20],
  );
  raw.execute(
    'INSERT INTO day_books(id,name,created_at,updated_at,deleted_at) '
    "VALUES('day-book','保留日子本',?,?,?)",
    [
      schemaTenMilliseconds,
      schemaTenMilliseconds + 1,
      schemaTenMilliseconds + 20,
    ],
  );
  raw.execute(
    'INSERT INTO day_events(id,day_book_id,category,name,repeat_type,statistic_type,'
    'event_calendar_type,event_original_year,event_original_month,event_original_day,'
    'event_is_leap_month,event_solar_date,created_at,updated_at,deleted_at) '
    "VALUES('day-event','day-book','birthday','保留生日','yearly','year',"
    "'solar',2026,11,3,0,'2026-11-03',?,?,?)",
    [
      schemaTenMilliseconds,
      schemaTenMilliseconds + 1,
      schemaTenMilliseconds + 20,
    ],
  );
  raw.execute(
    'INSERT INTO day_import_receipts(target_day_book_id,export_id,source_entry_id,local_event_id,imported_at) '
    "VALUES('day-book','day-export','source-day','day-event',?)",
    [schemaTenMilliseconds],
  );
  raw.execute(
    'INSERT INTO memo_books(id,name,type,created_at,updated_at,deleted_at) '
    "VALUES('memo-book','保留备忘录','normal',?,?,?)",
    [
      schemaTenMilliseconds,
      schemaTenMilliseconds + 1,
      schemaTenMilliseconds + 20,
    ],
  );
  raw.execute(
    'INSERT INTO memo_entries(id,memo_book_id,book_type,title,body_format,body,'
    'created_at,updated_at,deleted_at) '
    "VALUES('memo-entry','memo-book','normal','保留标题','delta_v1',?,?,?,?)",
    [
      '{ "ops": [{"insert":"保留正文\\n"}], "extra": "原样" }',
      schemaTenMilliseconds,
      schemaTenMilliseconds + 1,
      schemaTenMilliseconds + 20,
    ],
  );
  raw.execute(
    'INSERT INTO memo_import_receipts(target_memo_book_id,export_id,source_book_id,'
    'source_entry_id,fingerprint,local_entry_id,imported_at) '
    "VALUES('memo-book','memo-export','source-book','source-entry','fingerprint','memo-entry',?)",
    [schemaTenSeconds],
  );
  raw.execute(
    'INSERT INTO fitness_spaces(id,name,created_at,updated_at,deleted_at) '
    "VALUES('fitness-space','保留健身空间',?,?,?)",
    [
      schemaTenMilliseconds,
      schemaTenMilliseconds + 1,
      schemaTenMilliseconds + 20,
    ],
  );
  raw.execute(
    'INSERT INTO fitness_entities(id,fitness_space_id,entity_type,payload,'
    'created_at,updated_at,deleted_at) '
    "VALUES('fitness-template','fitness-space','fitness_template',?,?,?,?)",
    [
      '{ "name":"保留训练", "sets":[{"weight":"12.3400"}], "extra":true }',
      schemaTenMilliseconds,
      schemaTenMilliseconds + 1,
      schemaTenMilliseconds + 20,
    ],
  );
  raw.execute(
    'INSERT INTO fitness_import_receipts(fitness_space_id,export_id,entity_type,'
    'source_id,target_id,imported_at) '
    "VALUES('fitness-space','fitness-export','fitness_template','source-fitness','fitness-template',?)",
    [schemaTenMilliseconds],
  );
  for (final (entity, id, frozen, reason, code, pushed) in [
    ('transaction', 'transaction', schemaTenFrozen, null, null, null),
    ('category', 'unknown', '{ 未确认冻结原字节', null, null, null),
    ('category', 'rejected', null, '保留拒收原因', 'INVALID_CATEGORY', null),
    ('day_event', 'day-event', null, null, null, schemaTenSeconds - 1),
    ('memo_entry', 'memo-entry', null, null, null, null),
    ('fitness_template', 'fitness-template', null, null, null, null),
  ]) {
    raw.execute(
      'INSERT INTO sync_changes(entity_type,entity_id,ledger_id,day_book_id,memo_book_id,'
      'fitness_space_id,action,payload,updated_at,mutation_id,account_id,'
      'frozen_request,rejection_reason,rejection_code,base_revision,pushed_at) '
      'VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)',
      [
        entity,
        id,
        entity == 'transaction' ? 'ledger' : null,
        entity == 'day_event' ? 'day-book' : null,
        entity == 'memo_entry' ? 'memo-book' : null,
        entity == 'fitness_template' ? 'fitness-space' : null,
        'upsert',
        '{ "entity": "$id", "extra": [1,2,3] }\n',
        schemaTenMilliseconds,
        'mutation-$id',
        schemaTenAccount,
        frozen,
        reason,
        code,
        9007199254740991,
        pushed,
      ],
    );
  }
  for (final device in [schemaTenDevice, 'second-device']) {
    raw.execute(
      'INSERT INTO sync_state(account_id,device_id,server_cursor,day_events_cursor,'
      'memos_cursor,fitness_cursor,last_push_at,last_pull_at) VALUES(?,?,?,?,?,?,?,?)',
      [
        schemaTenAccount,
        device,
        '900719925474099312345',
        '0',
        '123',
        '999',
        schemaTenSeconds - 2,
        schemaTenSeconds - 1,
      ],
    );
  }
  raw.execute(
    'INSERT INTO sync_conflicts(id,account_id,entity_type,entity_id,local_payload,'
    'remote_payload,base_revision,remote_revision,local_mutation_id,resolution_request) '
    "VALUES('conflict',?,'category','category',?, ?,1,2,'source-mutation',?)",
    [
      schemaTenAccount,
      '{ "local": true }',
      '{ "remote": true }',
      '{ "decision": "未确认", "extra": [1,2] }',
    ],
  );
  raw.execute(
    'INSERT INTO sync_pull_errors(account_id,change_id,entity_type,entity_id,action,raw_change_json,'
    'error_message,error_class,stack_trace,first_seen_at,last_attempt_at,attempt_count,resolved_at) '
    "VALUES(?,'900719925474099312346','transaction','transaction','upsert',?,"
    "'保留拉取错误','FormatException',?, ?,?,4,?)",
    [
      schemaTenAccount,
      '{ "action":"upsert", "evidence":"保留" }\n',
      '完整堆栈原文\n#0 触发位置',
      schemaTenSeconds - 10,
      schemaTenSeconds,
      schemaTenSeconds + 1,
    ],
  );
  raw.execute(
    "UPDATE sqlite_sequence SET seq=42 WHERE name='sync_pull_errors'",
  );
  raw.execute(
    'INSERT INTO backup_state(id,dirty_since,last_success_at,current_provider) '
    "VALUES(0,?,?,'s3')",
    [schemaTenSeconds, schemaTenSeconds - 10],
  );
  raw.execute(
    'INSERT INTO recovery_logs(source_backup_name,action,result,detail,created_at) '
    "VALUES('保留来源.snbak','restore_local','success','保留恢复审计',?)",
    [schemaTenSeconds],
  );
}

/// 固定逐表内容，包含自增序号，以核验所有非目标字段保持原值。
Map<String, List<Map<String, Object?>>> databaseRows(sql.Database raw) {
  try {
    return {
      for (final entry in raw.select(
        "SELECT name FROM sqlite_master WHERE type='table' ORDER BY name",
      ))
        entry['name'] as String: raw
            .select('SELECT * FROM "${entry['name']}" ORDER BY rowid')
            .map((row) => Map<String, Object?>.from(row))
            .toList(),
    };
  } catch (error, stack) {
    logger.error('SchemaUpgradeFixture', '读取逐表校验快照失败', error, stack);
    rethrow;
  }
}

/// 版本、结构对象和全部行共同组成回滚证据，不能只比较行数。
String databaseSnapshot(sql.Database raw) {
  try {
    return jsonEncode({
      'version': raw.select('PRAGMA user_version').single.values.single,
      'schema': raw
          .select('SELECT * FROM sqlite_master ORDER BY type,name')
          .map((row) => Map<String, Object?>.from(row))
          .toList(),
      'rows': databaseRows(raw),
    });
  } catch (error, stack) {
    logger.error('SchemaUpgradeFixture', '读取数据库完整校验快照失败', error, stack);
    rethrow;
  }
}

/// 预期只移除明确停用的列，并补齐后续版本新增的可空列，其余字段与原始字节保持一致。
Map<String, List<Map<String, Object?>>> expectedUpgradedRows(
  Map<String, List<Map<String, Object?>>> source,
) {
  const removedColumns = {
    'ledgers': {'origin_last_revision'},
    'ledger_members': {'origin_account_id'},
    'sync_state': {'last_push_at', 'last_pull_at'},
    'sync_pull_errors': {
      'user_action',
      'error_message',
      'first_seen_at',
      'last_attempt_at',
      'attempt_count',
    },
  };
  return {
    for (final entry in source.entries)
      if (entry.key != 'recovery_logs')
        entry.key: [
          for (final row in entry.value)
            if (!(entry.key == 'sqlite_sequence' &&
                row['name'] == 'recovery_logs'))
              {
                for (final field in row.entries)
                  if (removedColumns[entry.key]?.contains(field.key) != true)
                    field.key: field.value,
                // 结构 15 新增的可空列在既有行上全部为空；图片表与缓存表升级后存在且为空。
                if (entry.key == 'transaction_splits') 'split_id': null,
              },
        ],
    'cloud_record_edit_histories': <Map<String, Object?>>[],
    'memo_media': <Map<String, Object?>>[],
  };
}
