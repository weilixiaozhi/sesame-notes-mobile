import 'package:drift/drift.dart' as d;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sesame_notes/data/db.dart';
import 'package:sesame_notes/shared/providers/account_state_provider.dart';
import 'package:sesame_notes/shared/providers/database_providers.dart';
import 'package:sesame_notes/shared/providers/unavailable_account_books_provider.dart';

import '../helpers/bound_ledger_seed.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SesameDatabase db;
  late ProviderContainer container;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = SesameDatabase.withExecutor(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  /// 四个业务域各插入一个已退出账号的云端本，并混入本机本与已删除行。
  Future<void> seedResidualBooks() async {
    final now = DateTime.now().toUtc();
    await seedBoundLedger(db, accountId: 'user-a', id: 'ledger-a', name: 'A账本');
    await seedBoundLedger(db, accountId: 'user-b', id: 'ledger-b', name: 'B账本');
    await db
        .into(db.dayBooks)
        .insert(
          DayBooksCompanion.insert(
            id: 'day-a',
            name: 'A日子',
            storageMode: const d.Value('cloud'),
            scopeAccountId: const d.Value('user-a'),
            serverRevision: const d.Value(0),
            createdAt: now,
            updatedAt: now,
          ),
        );
    await db
        .into(db.memoBooks)
        .insert(
          MemoBooksCompanion.insert(
            id: 'memo-b',
            name: 'B备忘',
            type: 'normal',
            storageMode: const d.Value('cloud'),
            scopeAccountId: const d.Value('user-b'),
            serverRevision: const d.Value(0),
            createdAt: now,
            updatedAt: now,
          ),
        );
    await db
        .into(db.fitnessSpaces)
        .insert(
          FitnessSpacesCompanion.insert(
            id: 'fitness-a',
            name: 'A健身',
            storageMode: const d.Value('cloud'),
            scopeAccountId: const d.Value('user-a'),
            serverRevision: const d.Value(0),
            createdAt: now,
            updatedAt: now,
          ),
        );
    // 本机本与已删除本子都不属于“不可用云端本”。
    await db
        .into(db.dayBooks)
        .insert(
          DayBooksCompanion.insert(
            id: 'day-local',
            name: '本机日子',
            createdAt: now,
            updatedAt: now,
          ),
        );
    await db
        .into(db.memoBooks)
        .insert(
          MemoBooksCompanion.insert(
            id: 'memo-deleted',
            name: '已删除备忘',
            type: 'normal',
            storageMode: const d.Value('cloud'),
            scopeAccountId: const d.Value('user-a'),
            serverRevision: const d.Value(0),
            deletedAt: d.Value(now),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  test('本地模式列出四个业务域的已退出账号云端本，登录后不展示', () async {
    await seedResidualBooks();

    final books = await container.read(unavailableAccountBooksProvider.future);
    expect(books.total, 5);
    expect(books.ledgers.map((book) => book.name), ['A账本', 'B账本']);
    expect(books.dayBooks.single.name, 'A日子');
    expect(books.memoBooks.single.name, 'B备忘');
    expect(books.fitnessSpaces.single.name, 'A健身');
    expect(
      books.forDomain(UnavailableBookDomain.dayBooks).single.accountId,
      'user-a',
    );

    container
        .read(accountStateProvider.notifier)
        .restorePending(userId: 'user-a');
    container.invalidate(unavailableAccountBooksProvider);
    final loggedIn = await container.read(
      unavailableAccountBooksProvider.future,
    );
    expect(loggedIn.isEmpty, isTrue, reason: '登录后该账号的云端本恢复可用');
  });
}
