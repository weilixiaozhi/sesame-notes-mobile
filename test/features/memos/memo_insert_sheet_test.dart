import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/features/memos/presentation/memo_insert_sheet.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/theme/app_theme.dart';

/// 面板由页面底部固定高度承载，测试宿主给出与真实页面一致的受限高度。
const double _panelHeight = 336;

/// 单行正文的段落属性存放在末尾换行符上。
Map<String, dynamic>? _lineAttributes(QuillController controller) {
  final delta = controller.document.toDelta().toJson();
  return delta.last['attributes'] as Map<String, dynamic>?;
}

/// 待办事项写在当前行或选区，代码块与其互斥。
QuillController _controller() {
  final controller = QuillController(
    document: Document()..insert(0, '待办正文'),
    selection: const TextSelection.collapsed(offset: 0),
  );
  addTearDown(controller.dispose);
  return controller;
}

/// 把页内添加面板直接挂在宿主里渲染，不经过任何路由。
Future<void> _pumpPanel(
  WidgetTester tester,
  QuillController controller, {
  VoidCallback? onClose,
}) async {
  tester.view.physicalSize = const Size(578, 1280);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme(platform: TargetPlatform.android),
      locale: const Locale('zh'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Column(
          children: [
            const Spacer(),
            SizedBox(
              height: _panelHeight,
              child: MemoInsertPanel(
                controller: controller,
                onClose: onClose ?? () {},
              ),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// 当前没有因为面板操作打开新路由。
bool _routePushed(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator)).canPop();

void main() {
  testWidgets('添加面板只提供待办事项与代码块', (tester) async {
    await _pumpPanel(tester, _controller());

    expect(find.text('添加'), findsOneWidget);
    expect(find.text('待办事项'), findsOneWidget);
    expect(find.text('代码块'), findsOneWidget);
    // 不具备的能力不出现在网格里。
    for (final unsupported in ['表格', '高亮块', '文件', '视频', '音频']) {
      expect(find.text(unsupported), findsNothing);
    }
    expect(find.byTooltip('关闭'), findsOneWidget);
  });

  testWidgets('点击待办事项写入待办列表且面板保持展开', (tester) async {
    final controller = _controller();
    await _pumpPanel(tester, controller);

    await tester.tap(find.text('待办事项'));
    await tester.pumpAndSettle();

    expect(_lineAttributes(controller), containsPair('list', 'unchecked'));
    // 面板不关闭、不打开路由，便于连续添加其它内容。
    expect(find.text('添加'), findsOneWidget);
    expect(find.text('待办事项'), findsOneWidget);
    expect(_routePushed(tester), isFalse);
  });

  testWidgets('点击代码块写入代码块且面板保持展开', (tester) async {
    final controller = _controller();
    await _pumpPanel(tester, controller);

    await tester.tap(find.text('代码块'));
    await tester.pumpAndSettle();

    expect(_lineAttributes(controller), containsPair('code-block', true));
    expect(find.text('添加'), findsOneWidget);
    expect(find.text('代码块'), findsOneWidget);
    expect(_routePushed(tester), isFalse);
  });

  testWidgets('关闭按钮只回调关闭入口，不写入正文', (tester) async {
    final controller = _controller();
    var closes = 0;
    await _pumpPanel(tester, controller, onClose: () => closes++);

    await tester.tap(find.byTooltip('关闭'));

    expect(closes, 1);
    expect(_lineAttributes(controller), isNull);
  });

  testWidgets('添加面板填满宿主给定高度且不溢出', (tester) async {
    await _pumpPanel(tester, _controller());

    expect(tester.getSize(find.byType(MemoInsertPanel)).height, _panelHeight);
    expect(tester.takeException(), isNull);
  });
}
