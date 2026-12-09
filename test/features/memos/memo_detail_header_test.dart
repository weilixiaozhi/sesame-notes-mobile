import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/features/memos/presentation/widgets/memo_detail_header.dart';
import 'package:sesame_notes/features/memos/presentation/widgets/memo_history_buttons.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/theme/app_theme.dart';
import 'package:sesame_notes/theme/icons/app_icons.dart';

/// 顶栏依赖 Material 与 Quill 本地化文案（撤销/重做提示）。
Future<void> _pumpHeader(WidgetTester tester, Widget header) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme(platform: TargetPlatform.android),
      locale: const Locale('zh'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        FlutterQuillLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: header),
    ),
  );
}

/// 顶栏只读取撤销历史，空文档即可验证按钮与菜单结构。
QuillController _controller() {
  final controller = QuillController.basic();
  addTearDown(controller.dispose);
  return controller;
}

void main() {
  testWidgets('只读顶栏提供返回、导出与省略号菜单，不显示保存', (tester) async {
    var backs = 0;
    await _pumpHeader(
      tester,
      MemoDetailHeader(
        editing: false,
        controller: _controller(),
        onBack: () => backs++,
        onExport: () {},
        onFind: () {},
        onDelete: () {},
      ),
    );

    expect(find.byIcon(AppIcons.share), findsOneWidget);
    expect(find.byIcon(AppIcons.moreVertical), findsOneWidget);
    expect(find.text('保存'), findsNothing);
    expect(find.byType(MemoHistoryButtons), findsNothing);

    await tester.tap(find.byTooltip('返回'));
    expect(backs, 1);
  });

  testWidgets('只读省略号菜单包含查找与删除备忘录', (tester) async {
    var finds = 0;
    var deletions = 0;
    await _pumpHeader(
      tester,
      MemoDetailHeader(
        editing: false,
        controller: _controller(),
        onBack: () {},
        onExport: () {},
        onFind: () => finds++,
        onDelete: () => deletions++,
      ),
    );

    await tester.tap(find.byIcon(AppIcons.moreVertical));
    await tester.pumpAndSettle();

    expect(find.text('查找'), findsOneWidget);
    expect(find.text('删除备忘录'), findsOneWidget);
    await tester.tap(find.text('删除备忘录'));
    await tester.pumpAndSettle();
    expect(deletions, 1);
    expect(finds, 0);

    await tester.tap(find.byIcon(AppIcons.moreVertical));
    await tester.pumpAndSettle();
    await tester.tap(find.text('查找'));
    await tester.pumpAndSettle();
    expect(finds, 1);
  });

  testWidgets('编辑顶栏显示撤销重做与保存，隐藏导出与省略号', (tester) async {
    var saves = 0;
    var backs = 0;
    await _pumpHeader(
      tester,
      MemoDetailHeader(
        editing: true,
        controller: _controller(),
        onBack: () => backs++,
        onExport: () {},
        onFind: () {},
        onDelete: () {},
        onSave: () => saves++,
      ),
    );

    expect(find.byType(MemoHistoryButtons), findsOneWidget);
    expect(find.text('保存'), findsOneWidget);
    expect(find.byIcon(AppIcons.share), findsNothing);
    expect(find.byIcon(AppIcons.moreVertical), findsNothing);

    await tester.tap(find.text('保存'));
    await tester.tap(find.byTooltip('返回'));
    expect(saves, 1);
    expect(backs, 1);
  });

  testWidgets('编辑态顶栏返回只回调页面，是否退出备忘录由页面决定', (tester) async {
    var backs = 0;
    await _pumpHeader(
      tester,
      MemoDetailHeader(
        editing: true,
        controller: _controller(),
        onBack: () => backs++,
        onSave: () {},
      ),
    );

    await tester.tap(find.byTooltip('返回'));
    expect(backs, 1);
    // 顶栏只发出返回意图，编辑态仍显示撤销重做与保存，不自行切换模式。
    expect(find.byType(MemoHistoryButtons), findsOneWidget);
    expect(find.text('保存'), findsOneWidget);
  });

  testWidgets('没有导出与菜单入口时只保留返回按钮', (tester) async {
    await _pumpHeader(
      tester,
      MemoDetailHeader(
        editing: false,
        controller: _controller(),
        onBack: () {},
      ),
    );

    expect(find.byTooltip('返回'), findsOneWidget);
    expect(find.byIcon(AppIcons.share), findsNothing);
    expect(find.byIcon(AppIcons.moreVertical), findsNothing);
  });
}
