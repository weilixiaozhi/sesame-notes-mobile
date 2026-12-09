import 'package:drift/drift.dart' as d; // & 表达式运算符（drift 扩展）
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sesame_notes/core/logging/logger_service.dart';
import 'package:sesame_notes/infrastructure/account/cloud_profile_cache.dart';
import 'package:sesame_notes/shared/providers/account_state_provider.dart';
import 'package:sesame_notes/shared/providers/database_providers.dart';
import 'package:sesame_notes/shared/providers/database_signals.dart';

/// 已退出账号的云端本所属业务域。
enum UnavailableBookDomain { ledgers, dayBooks, memoBooks, fitnessSpaces }

/// 设备上残留的其它账号云端本：账号已退出，只允许展示与清理，不能选中。
class UnavailableCloudBook {
  final String id;
  final String name;
  final String accountId;

  /// 账号资料缓存仍存在时的展示名，用于提示“这是谁的云端本”。
  final String? accountLabel;

  const UnavailableCloudBook({
    required this.id,
    required this.name,
    required this.accountId,
    this.accountLabel,
  });
}

/// 四个业务域的不可用云端本目录；供本子目录、本子切换弹层与清理入口共用。
class UnavailableAccountBooks {
  final List<UnavailableCloudBook> ledgers;
  final List<UnavailableCloudBook> dayBooks;
  final List<UnavailableCloudBook> memoBooks;
  final List<UnavailableCloudBook> fitnessSpaces;

  const UnavailableAccountBooks({
    required this.ledgers,
    required this.dayBooks,
    required this.memoBooks,
    required this.fitnessSpaces,
  });

  static const empty = UnavailableAccountBooks(
    ledgers: <UnavailableCloudBook>[],
    dayBooks: <UnavailableCloudBook>[],
    memoBooks: <UnavailableCloudBook>[],
    fitnessSpaces: <UnavailableCloudBook>[],
  );

  int get total =>
      ledgers.length +
      dayBooks.length +
      memoBooks.length +
      fitnessSpaces.length;

  bool get isEmpty => total == 0;

  List<UnavailableCloudBook> forDomain(UnavailableBookDomain domain) =>
      switch (domain) {
        UnavailableBookDomain.ledgers => ledgers,
        UnavailableBookDomain.dayBooks => dayBooks,
        UnavailableBookDomain.memoBooks => memoBooks,
        UnavailableBookDomain.fitnessSpaces => fitnessSpaces,
      };
}

/// 设备上其它账号的云端本残留。
///
/// 只在当前无有效账号（local 模式）时返回；这些本子无法同步、无法打开，
/// 由用户通过一键清理显式删除。账号重新登录自己的域后不再属于残留。
final unavailableAccountBooksProvider = FutureProvider<UnavailableAccountBooks>(
  (ref) async {
    final account = ref.watch(currentAccountIdProvider);
    // 任一业务表变化都会改变残留目录，清理后本 provider 自动重算。
    ref.watch(dataChangeSignalProvider);
    if (account != null) return UnavailableAccountBooks.empty;
    final db = ref.read(databaseProvider);
    try {
      final ledgers =
          await (db.select(db.ledgers)..where(
                (row) =>
                    row.storageMode.equals('cloud') &
                    row.scopeAccountId.isNotNull(),
              ))
              .get();
      final dayBooks =
          await (db.select(db.dayBooks)..where(
                (row) =>
                    row.storageMode.equals('cloud') &
                    row.scopeAccountId.isNotNull() &
                    row.deletedAt.isNull(),
              ))
              .get();
      final memoBooks =
          await (db.select(db.memoBooks)..where(
                (row) =>
                    row.storageMode.equals('cloud') &
                    row.scopeAccountId.isNotNull() &
                    row.deletedAt.isNull(),
              ))
              .get();
      final fitnessSpaces =
          await (db.select(db.fitnessSpaces)..where(
                (row) =>
                    row.storageMode.equals('cloud') &
                    row.scopeAccountId.isNotNull() &
                    row.deletedAt.isNull(),
              ))
              .get();

      final labels = <String, String?>{};
      String? labelOf(String accountId) => labels.putIfAbsent(
        accountId,
        () => _readAccountLabel(ref, accountId),
      );
      UnavailableCloudBook map(String id, String name, String accountId) =>
          UnavailableCloudBook(
            id: id,
            name: name,
            accountId: accountId,
            accountLabel: labelOf(accountId),
          );

      List<UnavailableCloudBook> sorted(Iterable<UnavailableCloudBook> values) {
        final result = values.toList();
        result.sort((a, b) {
          final byAccount = a.accountId.compareTo(b.accountId);
          return byAccount != 0 ? byAccount : a.name.compareTo(b.name);
        });
        return result;
      }

      return UnavailableAccountBooks(
        ledgers: sorted(
          ledgers.map((row) => map(row.id, row.name, row.scopeAccountId!)),
        ),
        dayBooks: sorted(
          dayBooks.map((row) => map(row.id, row.name, row.scopeAccountId!)),
        ),
        memoBooks: sorted(
          memoBooks.map((row) => map(row.id, row.name, row.scopeAccountId!)),
        ),
        fitnessSpaces: sorted(
          fitnessSpaces.map(
            (row) => map(row.id, row.name, row.scopeAccountId!),
          ),
        ),
      );
    } catch (error, stackTrace) {
      logger.error('UnavailableBooks', '读取已退出账号的云端本失败', error, stackTrace);
      rethrow;
    }
  },
);

/// 账号资料缓存只用于展示归属；缓存未就绪或缺失时由界面退回通用文案。
String? _readAccountLabel(Ref ref, String accountId) {
  try {
    final profile = ref.read(cloudProfileCacheProvider).read(accountId);
    final displayName = profile?.displayName?.trim();
    if (displayName != null && displayName.isNotEmpty) return displayName;
    final sesameNumber = profile?.sesameNumber?.trim();
    return sesameNumber == null || sesameNumber.isEmpty ? null : sesameNumber;
  } catch (error, stackTrace) {
    logger.warning(
      'UnavailableBooks',
      '读取账号展示名失败，使用通用文案',
      '${safeErrorSummary(error)}\n$stackTrace',
    );
    return null;
  }
}
