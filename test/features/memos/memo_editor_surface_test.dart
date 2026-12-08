import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/features/memos/presentation/memo_editor_document.dart';
import 'package:sesame_notes/features/memos/presentation/memo_editor_surface.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/theme/app_theme.dart';

/// 生成长到必须滚动才能看到结尾的正文。
List<Map<String, Object>> _longBody() => [
  {
    'insert': [
      for (var index = 0; index < 60; index++) '第$index行正文',
    ].join('\n'),
  },
  {'insert': '\n'},
];

/// 读取正文滚动视口的当前偏移。
double _scrollOffset(WidgetTester tester) {
  final scrollable = find.descendant(
    of: find.byType(MemoEditorSurface),
    matching: find.byType(Scrollable),
  );
  return tester.state<ScrollableState>(scrollable.first).position.pixels;
}

void main() {
  testWidgets('只读正文响应查找滚动请求', (tester) async {
    final controller = QuillController(
      document: MemoEditorDocument.fromJson(_longBody()),
      selection: const TextSelection.collapsed(offset: 0),
      readOnly: true,
    );
    addTearDown(controller.dispose);
    final reveal = MemoEditorRevealRequest();
    addTearDown(reveal.dispose);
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
        supportedLocales: const [
          Locale('en'),
          Locale('zh'),
          Locale('zh', 'TW'),
        ],
        home: Scaffold(
          body: SizedBox(
            height: 240,
            child: MemoEditorSurface(
              controller: controller,
              scrollState: MemoEditorScrollState(),
              readOnly: true,
              revealRequest: reveal,
              onTapUp: (details, position) => false,
              contextMenuBuilder: (context, state) => const SizedBox.shrink(),
              onEditError: () {},
              embedBuilders: const [],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_scrollOffset(tester), 0);

    // 请求把正文最后一行滚入视口，与查找跳转走同一条通道。
    reveal.reveal(controller.plainTextEditingValue.text.length - 2);
    await tester.pump();

    expect(_scrollOffset(tester), greaterThan(0));
  });
}
