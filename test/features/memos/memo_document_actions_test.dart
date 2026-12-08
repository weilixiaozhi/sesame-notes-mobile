import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/data/db.dart';
import 'package:sesame_notes/data/models/memo.dart';
import 'package:sesame_notes/data/repositories/local/memo_repository.dart';
import 'package:sesame_notes/features/memos/application/memo_document_actions.dart';
import 'package:sesame_notes/features/memos/application/memo_providers.dart';
import 'package:sesame_notes/shared/providers/memo_repository_provider.dart';

/// 当前普通本由用例直接切换，导出任务据此验证是否跟随当前选择。
class _FixedCurrentBook extends CurrentMemoBookNotifier {
  _FixedCurrentBook(this.current);

  final String? Function() current;

  @override
  Future<String?> build() async => current();
}

/// 账号密码本不参与本组用例，固定返回空。
class _EmptyCredentialBook extends CurrentCredentialBookNotifier {
  @override
  Future<String?> build() async => null;
}

/// 单篇导出固定条目所属本子：详情页可能从日历等入口打开其他本子的笔记。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SesameDatabase db;
  late MemoRepository repository;
  late ProviderContainer container;
  late MemoDocumentActions actions;
  String? currentBook;
  const firstId = '11111111-1111-4111-8111-111111111111';
  const secondId = '22222222-2222-4222-8222-222222222222';
  const firstEntry = '33333333-3333-4333-8333-333333333333';
  const secondEntry = '44444444-4444-4444-8444-444444444444';

  /// 普通笔记需要合法正文，本组只改变宿主本子与内容时间。
  MemoEntry note(String id, String bookId, {DateTime? updatedAt}) => MemoEntry(
    id: id,
    memoBookId: bookId,
    bookType: 'normal',
    title: '笔记$id',
    bodyJson: jsonEncode({
      'ops': [
        {'insert': '正文\n'},
      ],
    }),
    createdAt: DateTime.utc(2026, 12, 8),
    updatedAt: updatedAt ?? DateTime.utc(2026, 12, 8),
  );

  setUp(() async {
    db = SesameDatabase.withExecutor(NativeDatabase.memory());
    repository = MemoRepository(db);
    currentBook = firstId;
    container = ProviderContainer(
      overrides: [
        memoEntryRepositoryProvider.overrideWithValue(repository),
        currentMemoBookIdProvider.overrideWith(
          () => _FixedCurrentBook(() => currentBook),
        ),
        currentCredentialBookIdProvider.overrideWith(_EmptyCredentialBook.new),
      ],
    );
    await container.read(currentMemoBookIdProvider.future);
    await container.read(currentCredentialBookIdProvider.future);
    actions = container.read(memoDocumentActionsProvider);
    await repository.createBook(id: firstId, name: '当前本', type: 'normal');
    await repository.createBook(id: secondId, name: '详情本', type: 'normal');
    await repository.saveEntry(
      note(firstEntry, firstId),
      await repository.target(firstId),
    );
    await repository.saveEntry(
      note(secondEntry, secondId),
      await repository.target(secondId),
    );
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  /// 切换当前本并等待选择状态刷新，导出代次在重建后递增。
  Future<void> selectBook(String? id) async {
    currentBook = id;
    container.invalidate(currentMemoBookIdProvider);
    await container.read(currentMemoBookIdProvider.future);
  }

  test('详情页固定条目所属本，当前本不同也能捕获并复核', () async {
    await selectBook(secondId);
    final job = await actions.capture(
      firstEntry,
      MemoDocumentFormat.pdf,
      bookId: firstId,
    );
    expect(job.book.id, firstId);
    expect(job.followsCurrentBook, isFalse);
    await actions.validate(job);
  });

  test('未固定本子时仍按当前本捕获，条目属于其他本时拒绝', () async {
    await expectLater(
      actions.capture(secondEntry, MemoDocumentFormat.md),
      throwsA(isA<StateError>()),
    );
  });

  test('当前本导出在切本后失效，固定本导出只复核本子与正文版本', () async {
    final currentJob = await actions.capture(
      firstEntry,
      MemoDocumentFormat.pdf,
    );
    final fixedJob = await actions.capture(
      secondEntry,
      MemoDocumentFormat.md,
      bookId: secondId,
    );
    await selectBook(secondId);
    await expectLater(actions.validate(currentJob), throwsStateError);
    await actions.validate(fixedJob);
  });

  test('固定本导出在条目正文变化后拒绝交付旧快照', () async {
    final job = await actions.capture(
      firstEntry,
      MemoDocumentFormat.docx,
      bookId: firstId,
    );
    await repository.saveEntry(
      note(firstEntry, firstId, updatedAt: DateTime.utc(2026, 12, 9)),
      await repository.target(firstId),
    );
    await expectLater(actions.validate(job), throwsStateError);
  });
}
