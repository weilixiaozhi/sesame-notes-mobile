import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/features/memos/presentation/memo_editor_surface.dart';
import 'package:sesame_notes/features/memos/presentation/widgets/memo_editor_bottom_bar.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/theme/app_theme.dart';

/// 面板打开期间点击正文的宿主，按页面同样的顺序处理点击：
/// 抑制键盘请求更新选区 -> 收起旧选区工具条 -> 页面重建正文。
class _PanelTapHost extends StatefulWidget {
  const _PanelTapHost({required this.controller, required this.toolbarDismiss});

  final QuillController controller;
  final MemoEditorToolbarDismissRequest toolbarDismiss;

  @override
  State<_PanelTapHost> createState() => _PanelTapHostState();
}

class _PanelTapHostState extends State<_PanelTapHost> {
  /// 页面重建次数，用于断言点击后正文确实走了一次重建。
  int rebuilds = 0;

  /// 与页面一致的点击处理：面板打开时消费事件，只更新光标位置。
  bool _handleTapUp(
    TapUpDetails details,
    TextPosition Function(Offset) positionForOffset,
  ) {
    final position = positionForOffset(details.globalPosition);
    final ignoreFocus = widget.controller.ignoreFocusOnTextChange;
    try {
      widget.controller.ignoreFocusOnTextChange = true;
      widget.controller.updateSelection(
        TextSelection.fromPosition(position),
        ChangeSource.local,
      );
    } finally {
      widget.controller.ignoreFocusOnTextChange = ignoreFocus;
    }
    widget.toolbarDismiss.dismiss();
    setState(() => rebuilds++);
    return true;
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: MemoEditorSurface(
          controller: widget.controller,
          scrollState: MemoEditorScrollState(),
          readOnly: false,
          toolbarDismissRequest: widget.toolbarDismiss,
          onTapUp: _handleTapUp,
          contextMenuBuilder: (context, state) => const SizedBox.shrink(),
          onEditError: () {},
          embedBuilders: const [],
        ),
      ),
      SizedBox(
        height: 200,
        child: MemoEditingPanel(
          kind: MemoEditingPanelKind.format,
          controller: widget.controller,
          onClose: () {},
        ),
      ),
    ],
  );
}

void main() {
  testWidgets('面板期间点击正文更新光标并重建正文，且保持键盘抑制', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = QuillController(
      document: Document()..insert(0, '第一行正文\n第二行正文\n第三行正文\n'),
      selection: const TextSelection.collapsed(offset: 0),
    );
    addTearDown(controller.dispose);
    // 面板打开期间页面已开启键盘抑制，点击正文不得放开该开关。
    controller.ignoreFocusOnTextChange = true;
    final toolbarDismiss = MemoEditorToolbarDismissRequest();
    addTearDown(toolbarDismiss.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme(platform: TargetPlatform.android),
        locale: const Locale('zh'),
        localizationsDelegates: const [
          FlutterQuillLocalizations.delegate,
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: _PanelTapHost(
            controller: controller,
            toolbarDismiss: toolbarDismiss,
          ),
        ),
      ),
    );
    // 正文首帧后请求焦点并创建输入连接，用定时 pump 等待布局稳定。
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final editor = find.byType(QuillEditor);
    expect(editor, findsOneWidget);
    final origin = tester.getTopLeft(editor);

    // 点击第一行文字，面板期间点击由 onTapUp 消费并更新选区。
    await tester.tapAt(origin + const Offset(30, 24));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final host = tester.state<_PanelTapHostState>(find.byType(_PanelTapHost));
    // 点击后正文选区落在文字上，且页面完成一次重建让光标重绘。
    expect(controller.selection.baseOffset, greaterThan(0));
    expect(host.rebuilds, 1);
    // 重建期间键盘抑制开关保持开启，正文重建不会请求键盘。
    expect(controller.ignoreFocusOnTextChange, isTrue);
    expect(find.byType(QuillEditor), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
