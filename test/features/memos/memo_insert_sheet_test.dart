import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/features/memos/presentation/memo_insert_sheet.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/shared/widgets/app_sheet.dart';
import 'package:sesame_notes/theme/app_theme.dart';

/// 从页面按钮打开真实弹层，验证标题、网格与写入结果。
Future<void> _pumpSheet(WidgetTester tester, QuillController controller) async {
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
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                showMemoInsertSheet(context, controller: controller),
            child: const Text('打开添加'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('打开添加'));
  await tester.pumpAndSettle();
}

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

void main() {
  testWidgets('添加弹层只提供待办事项与代码块', (tester) async {
    await _pumpSheet(tester, _controller());

    expect(find.text('添加'), findsOneWidget);
    expect(find.text('待办事项'), findsOneWidget);
    expect(find.text('代码块'), findsOneWidget);
    // 不具备的能力不出现在网格里。
    for (final unsupported in ['表格', '高亮块', '文件', '视频', '音频']) {
      expect(find.text(unsupported), findsNothing);
    }
  });

  testWidgets('点击待办事项写入待办列表并关闭弹层', (tester) async {
    final controller = _controller();
    await _pumpSheet(tester, controller);

    await tester.tap(find.text('待办事项'));
    await tester.pumpAndSettle();

    expect(find.text('待办事项'), findsNothing);
    expect(_lineAttributes(controller), containsPair('list', 'unchecked'));
  });

  testWidgets('点击代码块写入代码块并关闭弹层', (tester) async {
    final controller = _controller();
    await _pumpSheet(tester, controller);

    await tester.tap(find.text('代码块'));
    await tester.pumpAndSettle();

    expect(find.text('代码块'), findsNothing);
    expect(_lineAttributes(controller), containsPair('code-block', true));
  });

  testWidgets('关闭按钮只关闭弹层不写入正文', (tester) async {
    final controller = _controller();
    await _pumpSheet(tester, controller);

    await tester.tap(find.byTooltip('关闭'));
    await tester.pumpAndSettle();

    expect(find.text('待办事项'), findsNothing);
    expect(_lineAttributes(controller), isNull);
  });

  testWidgets('添加弹层高度固定为屏高的 42%', (tester) async {
    await _pumpSheet(tester, _controller());

    // 578x1280 下弹层高约 537.6，只有两个能力也不收缩到内容高度。
    expect(tester.getSize(find.byType(AppSheet)).height, closeTo(537.6, 1));
    expect(tester.takeException(), isNull);
  });
}
