import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/features/memos/presentation/memo_editor_format.dart';
import 'package:sesame_notes/features/memos/presentation/memo_format_sheet.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/shared/widgets/app_sheet.dart';
import 'package:sesame_notes/theme/app_theme.dart';

/// 单行正文的选区覆盖文字本身，段落属性通过行样式读取。
QuillController _controller([String text = '格式正文']) {
  final controller = QuillController(
    document: Document()..insert(0, text),
    selection: TextSelection(baseOffset: 0, extentOffset: text.length),
  );
  addTearDown(controller.dispose);
  return controller;
}

/// 选区样式；弹层的选中态与操作结果都从这里断言。
Map<String, dynamic> _attributes(QuillController controller) =>
    controller.getSelectionStyle().attributes;

/// 从页面按钮打开真实格式弹层，验证四行排版与写回正文的属性。
Future<void> _pumpSheet(
  WidgetTester tester,
  QuillController controller, {
  Size size = const Size(360, 800),
  double pixelRatio = 1,
  double textScale = 1,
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
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                showMemoFormatSheet(context, controller: controller),
            child: const Text('打开格式'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('打开格式'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('格式弹层按四行提供文字样式、行内、块级与对齐入口', (tester) async {
    await _pumpSheet(tester, _controller());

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
    // 清除格式保留在标题行右侧。
    expect(find.byTooltip('清除格式'), findsOneWidget);
  });

  testWidgets('点击文字样式写入标题层级，点正文可取消', (tester) async {
    final controller = _controller();
    await _pumpSheet(tester, controller);

    await tester.tap(find.text('标题'));
    await tester.pumpAndSettle();
    expect(_attributes(controller)[Attribute.header.key]?.value, 1);

    await tester.tap(find.text('正文'));
    await tester.pumpAndSettle();
    expect(_attributes(controller).containsKey(Attribute.header.key), isFalse);
  });

  testWidgets('行内格式、列表、对齐与缩进按钮写回选区', (tester) async {
    final controller = _controller();
    await _pumpSheet(tester, controller);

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

  testWidgets('字号入口打开二级弹层并写回所选字号', (tester) async {
    final controller = _controller();
    await _pumpSheet(tester, controller);

    await tester.tap(find.byTooltip('字号'));
    await tester.pumpAndSettle();

    // 二级弹层保留默认项与固定字号枚举。
    expect(find.text('默认'), findsOneWidget);
    await tester.tap(find.text('18'));
    await tester.pumpAndSettle();
    expect(_attributes(controller)[Attribute.size.key]?.value, '18');
    // 二级弹层不关闭外层格式弹层。
    expect(find.text('格式'), findsOneWidget);
  });

  testWidgets('颜色入口展示色板并写回文字颜色与高亮', (tester) async {
    final controller = _controller();
    await _pumpSheet(tester, controller);

    await tester.tap(find.byTooltip('文字颜色'));
    await tester.pumpAndSettle();

    // 分组标题与默认项只在二级弹层出现。
    expect(find.text('高亮'), findsOneWidget);
    expect(find.text('默认颜色'), findsOneWidget);
    expect(find.text('无高亮'), findsOneWidget);

    await tester.tap(_swatch('#D93025'));
    await tester.pumpAndSettle();
    expect(_attributes(controller)[Attribute.color.key]?.value, '#D93025');

    await tester.tap(_swatch('#FFF59D'));
    await tester.pumpAndSettle();
    expect(_attributes(controller)[Attribute.background.key]?.value, '#FFF59D');

    await tester.tap(find.text('默认颜色'));
    await tester.pumpAndSettle();
    expect(_attributes(controller).containsKey(Attribute.color.key), isFalse);
  });

  testWidgets('清除格式移除受支持属性', (tester) async {
    final controller = _controller();
    await _pumpSheet(tester, controller);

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
    await _pumpSheet(tester, _controller());

    await tester.tap(find.byTooltip('链接'));
    await tester.pumpAndSettle();

    expect(find.text('链接地址'), findsOneWidget);
  });

  testWidgets('格式弹层高度固定为屏高的 38% 且不滚动', (tester) async {
    await _pumpSheet(tester, _controller());

    // 360x800 下弹层高约 304，四行内容完整可见，无需滚动。
    expect(tester.getSize(find.byType(AppSheet)).height, closeTo(304, 1));
    expect(tester.getBottomLeft(find.byTooltip('文字颜色')).dy, lessThan(800));
    expect(tester.takeException(), isNull);
  });

  testWidgets('文字放大到 1.6 倍时不溢出', (tester) async {
    await _pumpSheet(tester, _controller(), textScale: 1.6);

    expect(tester.takeException(), isNull);
    expect(find.byType(AppSheet), findsOneWidget);
  });

  testWidgets('窄屏与 578x1280 比例下均正常渲染', (tester) async {
    await _pumpSheet(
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
