import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/features/memos/presentation/memo_editor_format.dart';
import 'package:sesame_notes/features/memos/presentation/memo_format_sheet.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/shared/widgets/app_sheet.dart';
import 'package:sesame_notes/theme/app_theme.dart';

/// 面板由页面底部固定高度承载，测试宿主给出与真实页面一致的受限高度。
const double _panelHeight = 320;

/// 单行正文的选区覆盖文字本身，段落属性通过行样式读取。
QuillController _controller([String text = '格式正文']) {
  final controller = QuillController(
    document: Document()..insert(0, text),
    selection: TextSelection(baseOffset: 0, extentOffset: text.length),
  );
  addTearDown(controller.dispose);
  return controller;
}

/// 选区样式；面板的选中态与操作结果都从这里断言。
Map<String, dynamic> _attributes(QuillController controller) =>
    controller.getSelectionStyle().attributes;

/// 把页内格式面板直接挂在宿主里渲染，不经过任何路由。
Future<void> _pumpPanel(
  WidgetTester tester,
  QuillController controller, {
  Size size = const Size(360, 800),
  double pixelRatio = 1,
  double textScale = 1,
  VoidCallback? onClose,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = pixelRatio;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme(platform: TargetPlatform.android),
      locale: const Locale('zh'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        body: Column(
          children: [
            const Spacer(),
            SizedBox(
              height: _panelHeight,
              child: MemoFormatPanel(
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

/// 当前导航栈没有被面板打开新路由。
bool _routePushed(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator)).canPop();

void main() {
  testWidgets('格式面板按四行提供文字样式、行内、块级与对齐入口', (tester) async {
    await _pumpPanel(tester, _controller());

    expect(find.text('格式'), findsOneWidget);
    // 第一行：文字样式四选一，不含截图里我们没有的注释。
    for (final style in ['标题', '副标题', '小标题', '正文']) {
      expect(find.text(style), findsOneWidget, reason: style);
    }
    expect(find.text('注释'), findsNothing);
    // 第二行：行内格式与链接。
    for (final inline in ['加粗', '斜体', '下划线', '删除线', '行内代码', '链接']) {
      expect(find.byTooltip(inline), findsOneWidget, reason: inline);
    }
    // 第三行：列表、引用与缩进。
    for (final block in ['无序列表', '有序列表', '待办列表', '引用', '减少缩进', '增加缩进']) {
      expect(find.byTooltip(block), findsOneWidget, reason: block);
    }
    // 第四行：对齐、字号与颜色/高亮。
    for (final entry in ['左对齐', '居中', '右对齐', '两端对齐', '字号', '文字颜色']) {
      expect(find.byTooltip(entry), findsOneWidget, reason: entry);
    }
    // 清除格式保留在标题行右侧，关闭图标退出整个面板。
    expect(find.byTooltip('清除格式'), findsOneWidget);
    expect(find.byTooltip('关闭'), findsOneWidget);
  });

  testWidgets('点击文字样式写入标题层级，点正文可取消并保持面板展开', (tester) async {
    final controller = _controller();
    await _pumpPanel(tester, controller);

    await tester.tap(find.text('标题'));
    await tester.pumpAndSettle();
    expect(_attributes(controller)[Attribute.header.key]?.value, 1);

    await tester.tap(find.text('正文'));
    await tester.pumpAndSettle();
    expect(_attributes(controller).containsKey(Attribute.header.key), isFalse);

    // 每次操作都直接写回正文，面板不关闭也不打开新路由。
    expect(find.text('格式'), findsOneWidget);
    expect(_routePushed(tester), isFalse);
    expect(find.byType(AppSheet), findsNothing);
  });

  testWidgets('行内格式、列表、对齐与缩进按钮写回选区', (tester) async {
    final controller = _controller();
    await _pumpPanel(tester, controller);

    await tester.tap(find.byTooltip('加粗'));
    await tester.pumpAndSettle();
    expect(memoInlineActive(controller, Attribute.bold), isTrue);

    await tester.tap(find.byTooltip('无序列表'));
    await tester.pumpAndSettle();
    expect(_attributes(controller)[Attribute.list.key]?.value, 'bullet');

    await tester.tap(find.byTooltip('居中'));
    await tester.pumpAndSettle();
    expect(memoCurrentAlign(controller), 'center');

    await tester.tap(find.byTooltip('增加缩进'));
    await tester.pumpAndSettle();
    expect(_attributes(controller)[Attribute.indent.key]?.value, 1);
  });

  testWidgets('字号入口在面板内切换子视图并写回所选字号', (tester) async {
    final controller = _controller();
    await _pumpPanel(tester, controller);

    await tester.tap(find.byTooltip('字号'));
    await tester.pumpAndSettle();

    // 子视图就地替换面板内容，不推新路由，也不出现弹层遮罩。
    expect(find.text('默认'), findsOneWidget);
    expect(find.byType(AppSheet), findsNothing);
    expect(_routePushed(tester), isFalse);

    await tester.tap(find.text('18'));
    await tester.pumpAndSettle();
    expect(_attributes(controller)[Attribute.size.key]?.value, '18');
    // 子视图保持，便于连续调整字号。
    expect(find.text('默认'), findsOneWidget);

    // 返回箭头回到主格式面板。
    await tester.tap(find.byTooltip('返回'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('清除格式'), findsOneWidget);
    expect(_routePushed(tester), isFalse);
  });

  testWidgets('颜色入口展示色板并写回文字颜色与高亮', (tester) async {
    final controller = _controller();
    await _pumpPanel(tester, controller);

    await tester.tap(find.byTooltip('文字颜色'));
    await tester.pumpAndSettle();

    // 分组标题与默认项只在颜色子视图出现。
    expect(find.text('高亮'), findsOneWidget);
    expect(find.text('默认颜色'), findsOneWidget);
    expect(find.text('无高亮'), findsOneWidget);
    expect(_routePushed(tester), isFalse);

    await tester.tap(_swatch('#D93025'));
    await tester.pumpAndSettle();
    expect(_attributes(controller)[Attribute.color.key]?.value, '#D93025');

    await tester.tap(_swatch('#FFF59D'));
    await tester.pumpAndSettle();
    expect(_attributes(controller)[Attribute.background.key]?.value, '#FFF59D');

    await tester.tap(find.text('默认颜色'));
    await tester.pumpAndSettle();
    expect(_attributes(controller).containsKey(Attribute.color.key), isFalse);

    // 子视图的返回箭头同样回到主面板。
    await tester.tap(find.byTooltip('返回'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('清除格式'), findsOneWidget);
  });

  testWidgets('清除格式移除受支持属性', (tester) async {
    final controller = _controller();
    await _pumpPanel(tester, controller);

    await tester.tap(find.byTooltip('加粗'));
    await tester.tap(find.text('标题'));
    await tester.tap(find.byTooltip('居中'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('清除格式'));
    await tester.pumpAndSettle();

    final attributes = _attributes(controller);
    for (final key in ['bold', 'header', 'align', 'size', 'indent']) {
      expect(attributes.containsKey(key), isFalse, reason: key);
    }
  });

  testWidgets('选中文本时链接入口打开链接弹窗', (tester) async {
    await _pumpPanel(tester, _controller());

    await tester.tap(find.byTooltip('链接'));
    await tester.pumpAndSettle();

    expect(find.text('链接地址'), findsOneWidget);
  });

  testWidgets('标题行关闭图标只回调关闭入口', (tester) async {
    var closes = 0;
    await _pumpPanel(tester, _controller(), onClose: () => closes++);

    await tester.tap(find.byTooltip('关闭'));
    expect(closes, 1);
  });

  testWidgets('格式面板填满宿主给定高度且不滚动页面', (tester) async {
    await _pumpPanel(tester, _controller());

    expect(tester.getSize(find.byType(MemoFormatPanel)).height, _panelHeight);
    expect(tester.getBottomLeft(find.byTooltip('文字颜色')).dy, lessThan(800));
    expect(tester.takeException(), isNull);
  });

  testWidgets('文字放大到 1.6 倍时不溢出', (tester) async {
    await _pumpPanel(tester, _controller(), textScale: 1.6);

    expect(tester.takeException(), isNull);
    expect(find.text('格式'), findsOneWidget);
  });

  testWidgets('578x1280 比例下正常渲染', (tester) async {
    await _pumpPanel(
      tester,
      _controller(),
      size: const Size(578, 1280),
      pixelRatio: 1.6,
    );

    expect(tester.takeException(), isNull);
    expect(find.text('标题'), findsOneWidget);
  });
}

/// 通过色板的十六进制语义标签定位具体色块。
Finder _swatch(String hex) => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.label == hex,
);
