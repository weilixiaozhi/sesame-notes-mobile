import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/data/models/memo.dart';
import 'package:sesame_notes/features/memos/application/memo_providers.dart';
import 'package:sesame_notes/features/memos/presentation/memo_export_sheet.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/theme/app_theme.dart';

/// 账号密码本只提供类型与名称，记录选择在弹层内完成。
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

/// 从页面按钮打开导出弹层的操作。
typedef _OpenExport = void Function(BuildContext context);

/// 统一主题与本地化后从页面按钮打开真实导出弹层。
Future<void> _pumpSheet(
  WidgetTester tester, {
  required _OpenExport open,
  required Widget Function(Widget child) wrap,
  Size screen = const Size(578, 1280),
}) async {
  tester.view.physicalSize = screen;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    wrap(
      MaterialApp(
        theme: AppTheme.lightTheme(platform: TargetPlatform.android),
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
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
    showCredentialExportSheet(context);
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

/// 导出按钮的唯一实例承载当前是否可导出。
FilledButton _exportButton(WidgetTester tester) =>
    tester.widget<FilledButton>(find.widgetWithText(FilledButton, '导出'));

/// 导出弹层的格式入口、账号密码选择和空态。
void main() {
  testWidgets('账号密码导出弹层默认全选本内记录并提供四种导出格式', (tester) async {
    await _pumpCredentialSheet(
      tester,
      entries: [
        _entry('a', '卡片A', type: memoBookTypeCredentials),
        _entry('b', '卡片B', type: memoBookTypeCredentials),
      ],
    );

    expect(find.text('卡片A'), findsOneWidget);
    expect(find.text('卡片B'), findsOneWidget);
    final checkboxes = tester
        .widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
        .toList();
    expect(checkboxes, hasLength(2));
    expect(checkboxes.every((tile) => tile.value == true), isTrue);
    for (final label in ['PDF', 'Word', 'Markdown', '图片（PNG）']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(_exportButton(tester).onPressed, isNotNull);
  });

  testWidgets('取消全选后清空选择并禁用导出', (tester) async {
    await _pumpCredentialSheet(
      tester,
      entries: [
        _entry('a', '卡片A', type: memoBookTypeCredentials),
        _entry('b', '卡片B', type: memoBookTypeCredentials),
      ],
    );

    await tester.tap(find.text('取消全选'));
    await tester.pump();

    expect(find.text('已选择 0 条'), findsOneWidget);
    expect(_exportButton(tester).onPressed, isNull);
  });

  testWidgets('空本显示空态并禁用导出', (tester) async {
    await _pumpCredentialSheet(tester, entries: const []);

    expect(
      find.text(lookupAppLocalizations(const Locale('zh')).memoNoEntries),
      findsOneWidget,
    );
    expect(_exportButton(tester).onPressed, isNull);
  });

  testWidgets('窄屏多记录时弹层内容不溢出', (tester) async {
    await _pumpCredentialSheet(
      tester,
      screen: const Size(360, 640),
      entries: [
        for (var index = 0; index < 8; index++)
          _entry('$index', '卡片$index', type: memoBookTypeCredentials),
      ],
    );

    // 记录列表在弹层内滚动，格式与底部操作保持完整可见。
    expect(find.byType(CheckboxListTile), findsWidgets);
    expect(find.text('选择导出格式'), findsOneWidget);
    expect(_exportButton(tester).onPressed, isNotNull);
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
}
