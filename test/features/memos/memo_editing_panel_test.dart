import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/features/memos/presentation/memo_format_sheet.dart';
import 'package:sesame_notes/features/memos/presentation/memo_insert_sheet.dart';
import 'package:sesame_notes/features/memos/presentation/widgets/memo_editor_bottom_bar.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/theme/app_theme.dart';

/// 面板只读取撤销历史与选区，空文档即可验证结构与交互。
QuillController _controller() {
  final controller = QuillController.basic();
  addTearDown(controller.dispose);
  return controller;
}

/// 把页内编辑面板挂在页面底部，与真实页面的列布局一致。
Future<void> _pumpPanel(
  WidgetTester tester, {
  required MemoEditingPanelKind kind,
  QuillController? controller,
  VoidCallback? onClose,
  Size size = const Size(360, 800),
}) async {
  tester.view.physicalSize = size;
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
            MemoEditingPanel(
              kind: kind,
              controller: controller ?? _controller(),
              onClose: onClose ?? () {},
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// 当前导航栈没有被面板打开新路由（面板不产生路由与遮罩）。
bool _routePushed(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator)).canPop();

void main() {
  testWidgets('格式面板固定为屏高的 38%，不打开路由与遮罩', (tester) async {
    await _pumpPanel(tester, kind: MemoEditingPanelKind.format);

    expect(find.text('格式'), findsOneWidget);
    expect(
      tester.getSize(find.byType(MemoEditingPanel)).height,
      closeTo(800 * kMemoFormatPanelHeightFactor, 1),
    );
    expect(find.byType(BottomSheet), findsNothing);
    expect(_routePushed(tester), isFalse);
  });

  testWidgets('添加面板固定为屏高的 42%，不打开路由与遮罩', (tester) async {
    await _pumpPanel(tester, kind: MemoEditingPanelKind.add);

    expect(find.text('添加'), findsOneWidget);
    expect(
      tester.getSize(find.byType(MemoEditingPanel)).height,
      closeTo(800 * kMemoInsertPanelHeightFactor, 1),
    );
    expect(find.byType(BottomSheet), findsNothing);
    expect(_routePushed(tester), isFalse);
  });

  testWidgets('格式面板的字号与颜色子视图在面板内部切换，不打开路由', (tester) async {
    await _pumpPanel(tester, kind: MemoEditingPanelKind.format);
    final panelSize = tester.getSize(find.byType(MemoEditingPanel));

    await tester.tap(find.byTooltip('字号'));
    await tester.pumpAndSettle();
    expect(find.text('默认'), findsOneWidget);
    // 子视图就地替换内容，面板尺寸、路由栈与遮罩都不变化。
    expect(tester.getSize(find.byType(MemoEditingPanel)), panelSize);
    expect(find.byType(BottomSheet), findsNothing);
    expect(_routePushed(tester), isFalse);

    // 返回箭头回到主面板。
    await tester.tap(find.byTooltip('返回'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('清除格式'), findsOneWidget);

    // 颜色子视图同样就地切换。
    await tester.tap(find.byTooltip('文字颜色'));
    await tester.pumpAndSettle();
    expect(find.text('无高亮'), findsOneWidget);
    expect(tester.getSize(find.byType(MemoEditingPanel)), panelSize);
    expect(_routePushed(tester), isFalse);
  });

  testWidgets('标题行关闭图标回调页面退出面板', (tester) async {
    var formatClosed = 0;
    var addClosed = 0;
    await _pumpPanel(
      tester,
      kind: MemoEditingPanelKind.format,
      onClose: () => formatClosed++,
    );
    await tester.tap(find.byTooltip('关闭'));
    expect(formatClosed, 1);

    await _pumpPanel(
      tester,
      kind: MemoEditingPanelKind.add,
      onClose: () => addClosed++,
    );
    await tester.tap(find.byTooltip('关闭'));
    expect(addClosed, 1);
  });
}
