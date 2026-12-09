import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/data/models/app_mode.dart';
import 'package:sesame_notes/data/models/memo.dart';
import 'package:sesame_notes/features/memos/application/memo_providers.dart';
import 'package:sesame_notes/features/memos/presentation/memo_credentials_page.dart';
import 'package:sesame_notes/features/memos/presentation/memo_export_sheet.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/shared/providers/default_book_actions_provider.dart';
import 'package:sesame_notes/shared/widgets/app_sheet.dart';
import 'package:sesame_notes/shared/widgets/primary_header.dart';
import 'package:sesame_notes/theme/app_theme.dart';

/// 账号密码本只提供类型与名称，导出范围由列表复选态决定。
MemoBook _book() => MemoBook(
  id: 'book',
  name: '账号密码本',
  type: memoBookTypeCredentials,
  createdAt: DateTime.utc(2026, 12, 8),
  updatedAt: DateTime.utc(2026, 12, 8),
);

/// 列表只需要标识与标题，导出时再由用例读取完整正文。
MemoEntry _entry(String id, String title, {String type = memoBookTypeNormal}) =>
    MemoEntry(
      id: id,
      memoBookId: 'book',
      bookType: type,
      title: title,
      bodyJson: jsonEncode({'fields': <Object>[]}),
      createdAt: DateTime.utc(2026, 12, 8),
      updatedAt: DateTime.utc(2026, 12, 8),
    );

/// 默认本创建能力：账号密码本页初始化会补正历史默认名称，测试替身不触达仓储。
class _FakeDefaultBookActions implements DefaultBookActions {
  @override
  Future<String?> ensureDefault(AppMode mode, AppLocalizations l10n) async =>
      null;

  @override
  Future<String?> ensureCredentialBook(AppLocalizations l10n) async => null;

  @override
  Future<void> normalizeLegacyCredentialDefaultNames(
    AppLocalizations l10n,
  ) async {}
}

/// 从页面按钮打开导出弹层的操作。
typedef _OpenExport = void Function(BuildContext context);

/// 统一主题与本地化后的 MaterialApp 宿主。
Widget _app(Widget home) => MaterialApp(
  theme: AppTheme.lightTheme(platform: TargetPlatform.android),
  locale: const Locale('zh'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

/// 统一测试视口尺寸。
void _setScreen(WidgetTester tester, Size screen) {
  tester.view.physicalSize = screen;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// 本地化后从页面按钮打开真实导出弹层。
Future<void> _pumpSheet(
  WidgetTester tester, {
  required _OpenExport open,
  required Widget Function(Widget child) wrap,
  Size screen = const Size(578, 1280),
}) async {
  _setScreen(tester, screen);
  await tester.pumpWidget(
    wrap(
      _app(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => open(context),
              child: const Text('打开导出'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('打开导出'));
  await tester.pumpAndSettle();
}

/// 账号密码导出使用当前本与全本摘要，测试用固定数据替代仓储。
Future<void> _pumpCredentialSheet(
  WidgetTester tester, {
  required List<MemoEntry> entries,
  Set<String>? entryIds,
  Size screen = const Size(578, 1280),
}) => _pumpSheet(
  tester,
  screen: screen,
  wrap: (child) => ProviderScope(
    overrides: [
      currentCredentialBookProvider.overrideWithValue(AsyncData(_book())),
      memoExportEntriesProvider.overrideWith(
        (ref, id) => Stream.value(entries),
      ),
    ],
    child: child,
  ),
  open: (context) {
    showCredentialExportSheet(context, entryIds: entryIds);
  },
);

/// 单篇导出固定当前这篇，弹层只负责格式选择。
Future<void> _pumpMemoSheet(WidgetTester tester) => _pumpSheet(
  tester,
  wrap: (child) => ProviderScope(child: child),
  open: (context) {
    showMemoExportSheet(
      context,
      entry: _entry('note', '笔记', type: memoBookTypeNormal),
    );
  },
);

/// 账号密码本列表页宿主：覆盖当前本与列表数据，由用例驱动复选态。
Future<void> _pumpCredentialsPage(
  WidgetTester tester, {
  required List<MemoEntry> entries,
  bool embedded = true,
  Size screen = const Size(578, 1280),
}) async {
  _setScreen(tester, screen);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentCredentialBookProvider.overrideWithValue(AsyncData(_book())),
        memoCredentialEntriesProvider.overrideWith(
          (ref, query) => Stream.value(entries),
        ),
        memoExportEntriesProvider.overrideWith(
          (ref, id) => Stream.value(entries),
        ),
        defaultBookProvisionerProvider.overrideWithValue(
          _FakeDefaultBookActions(),
        ),
      ],
      child: _app(MemoCredentialsPage(embedded: embedded)),
    ),
  );
  await tester.pumpAndSettle();
}

/// 导出按钮的唯一实例承载当前是否可导出。
FilledButton _exportButton(WidgetTester tester) =>
    tester.widget<FilledButton>(find.widgetWithText(FilledButton, '导出'));

/// 列表复选栏里的导出入口。
TextButton _selectionExportButton(WidgetTester tester) =>
    tester.widget<TextButton>(find.widgetWithText(TextButton, '导出'));

/// 导出弹层内容与列表复选栏导出入口。
void main() {
  testWidgets('整本导出弹层展示已选条数与四种格式，不再渲染条目选择列表', (tester) async {
    await _pumpCredentialSheet(
      tester,
      entries: [
        _entry('a', '卡片A', type: memoBookTypeCredentials),
        _entry('b', '卡片B', type: memoBookTypeCredentials),
      ],
    );

    expect(find.text('已选择 2 条'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNothing);
    expect(find.text('卡片A'), findsNothing);
    for (final label in ['PDF', 'Word', 'Markdown', '图片（PNG）']) {
      expect(find.text(label), findsOneWidget);
    }
    // 弹层按内容自适应高度，不撑满路由允许的最大屏占比。
    expect(
      tester.getSize(find.byType(AppSheet)).height,
      lessThan(1280 * kAppSheetHeightFactor),
    );
    expect(_exportButton(tester).onPressed, isNotNull);
  });

  testWidgets('传入选中范围时摘要只统计选中的条目', (tester) async {
    await _pumpCredentialSheet(
      tester,
      entries: [
        _entry('a', '卡片A', type: memoBookTypeCredentials),
        _entry('b', '卡片B', type: memoBookTypeCredentials),
        _entry('c', '卡片C', type: memoBookTypeCredentials),
      ],
      entryIds: {'b', 'c'},
    );

    expect(find.text('已选择 2 条'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNothing);
    expect(_exportButton(tester).onPressed, isNotNull);
  });

  testWidgets('空本显示空态并禁用导出', (tester) async {
    await _pumpCredentialSheet(tester, entries: const []);

    expect(
      find.text(lookupAppLocalizations(const Locale('zh')).memoNoEntries),
      findsOneWidget,
    );
    expect(_exportButton(tester).onPressed, isNull);
  });

  testWidgets('选中条目已不在本内时空态并禁用导出', (tester) async {
    await _pumpCredentialSheet(
      tester,
      entries: [_entry('a', '卡片A', type: memoBookTypeCredentials)],
      entryIds: {'removed'},
    );

    expect(
      find.text(lookupAppLocalizations(const Locale('zh')).memoNoEntries),
      findsOneWidget,
    );
    expect(_exportButton(tester).onPressed, isNull);
  });

  testWidgets('窄屏多记录时弹层内容不溢出且格式完整可见', (tester) async {
    await _pumpCredentialSheet(
      tester,
      screen: const Size(360, 640),
      entries: [
        for (var index = 0; index < 8; index++)
          _entry('$index', '卡片$index', type: memoBookTypeCredentials),
      ],
      entryIds: {for (var index = 0; index < 8; index++) '$index'},
    );

    expect(tester.takeException(), isNull);
    expect(find.text('已选择 8 条'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNothing);
    for (final label in ['PDF', 'Word', 'Markdown', '图片（PNG）']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(_exportButton(tester).onPressed, isNotNull);

    // Markdown 说明文案展开后同样不溢出。
    await tester.tap(find.text('Markdown'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      find.text(
        lookupAppLocalizations(const Locale('zh')).memoMarkdownNoImages,
      ),
      findsOneWidget,
    );
  });

  testWidgets('单篇导出弹层只提供格式选择', (tester) async {
    await _pumpMemoSheet(tester);

    expect(find.byType(CheckboxListTile), findsNothing);
    expect(find.text('选择导出格式'), findsOneWidget);
    for (final label in ['PDF', 'Word', 'Markdown', '图片（PNG）']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(_exportButton(tester).onPressed, isNotNull);
  });

  testWidgets('嵌入业务壳时没有独立导出行，复选栏导出在选中为空时禁用', (tester) async {
    await _pumpCredentialsPage(
      tester,
      entries: [
        _entry('a', '卡片A', type: memoBookTypeCredentials),
        _entry('b', '卡片B', type: memoBookTypeCredentials),
      ],
    );

    // 嵌入业务壳后列表上方不再有独立导出行，也不渲染页内标题栏。
    expect(find.text('导出'), findsNothing);
    expect(find.byType(PrimaryHeader), findsNothing);

    await tester.longPress(find.text('卡片A'));
    await tester.pump();

    expect(_selectionExportButton(tester).onPressed, isNotNull);

    // 取消唯一选中项后导出入口禁用。
    await tester.tap(find.text('卡片A'));
    await tester.pump();
    expect(_selectionExportButton(tester).onPressed, isNull);
  });

  testWidgets('复选栏导出按当前选中条目打开导出弹层', (tester) async {
    await _pumpCredentialsPage(
      tester,
      entries: [
        _entry('a', '卡片A', type: memoBookTypeCredentials),
        _entry('b', '卡片B', type: memoBookTypeCredentials),
        _entry('c', '卡片C', type: memoBookTypeCredentials),
      ],
    );

    // 长按进入复选并选中卡片B，导出范围只含这一条。
    await tester.longPress(find.text('卡片B'));
    await tester.pump();
    await tester.tap(find.widgetWithText(TextButton, '导出'));
    await tester.pumpAndSettle();

    expect(find.text('已选择 1 条'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNothing);
    for (final label in ['PDF', 'Word', 'Markdown', '图片（PNG）']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(_exportButton(tester).onPressed, isNotNull);
  });

  testWidgets('窄屏复选栏出现导出按钮且整行不溢出', (tester) async {
    await _pumpCredentialsPage(
      tester,
      screen: const Size(360, 640),
      entries: [
        _entry('a', '卡片A', type: memoBookTypeCredentials),
        _entry('b', '卡片B', type: memoBookTypeCredentials),
        _entry('c', '卡片C', type: memoBookTypeCredentials),
      ],
    );

    await tester.longPress(find.text('卡片A'));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(_selectionExportButton(tester).onPressed, isNotNull);
  });

  testWidgets('独立路由页保留标题栏导出兜底入口且无独立操作行', (tester) async {
    await _pumpCredentialsPage(
      tester,
      embedded: false,
      entries: [
        _entry('a', '卡片A', type: memoBookTypeCredentials),
        _entry('b', '卡片B', type: memoBookTypeCredentials),
      ],
    );

    expect(find.byType(PrimaryHeader), findsOneWidget);
    expect(find.byTooltip('导出'), findsOneWidget);
    // 导出入口只保留在标题栏图标里，不再额外占一行。
    expect(find.text('导出'), findsNothing);

    // 标题栏兜底入口不依赖复选态，直接按整本范围打开导出弹层。
    await tester.tap(find.byTooltip('导出'));
    await tester.pumpAndSettle();
    expect(find.text('已选择 2 条'), findsOneWidget);
    expect(_exportButton(tester).onPressed, isNotNull);
  });
}
