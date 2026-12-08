import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/features/memos/presentation/memo_editor_document.dart';
import 'package:sesame_notes/features/memos/presentation/memo_editor_surface.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/theme/app_theme.dart';

/// 代码块紧邻有序列表的正文，复现共享计数导致的编号偏移。
const _codeThenList = <Map<String, Object>>[
  {
    'insert': 'const a = 1;',
  },
  {
    'insert': '\n',
    'attributes': {'code-block': true},
  },
  {
    'insert': 'const b = 2;',
  },
  {
    'insert': '\n',
    'attributes': {'code-block': true},
  },
  {
    'insert': '第一项',
  },
  {
    'insert': '\n',
    'attributes': {'list': 'ordered'},
  },
  {
    'insert': '第二项',
  },
  {
    'insert': '\n',
    'attributes': {'list': 'ordered'},
  },
  {
    'insert': '第三项',
  },
  {
    'insert': '\n',
    'attributes': {'list': 'ordered'},
  },
];

/// 按正文位置读取列表/代码块的行首编号文本。
List<String> _markers(WidgetTester tester) {
  final finder = find.byWidgetPredicate(
    (widget) =>
        widget is Text &&
        widget.data != null &&
        RegExp(r'^\d+\.$').hasMatch(widget.data!),
  );
  final markers = <({double top, String text})>[];
  for (final element in finder.evaluate()) {
    final text = (element.widget as Text).data!;
    final box = element.renderObject! as RenderBox;
    markers.add((
      top: box.localToGlobal(Offset.zero).dy,
      text: text,
    ));
  }
  markers.sort((a, b) => a.top.compareTo(b.top));
  return markers.map((marker) => marker.text).toList();
}

/// 渲染真实编辑器表面，验证代码块行号不再推进有序列表编号。
Future<void> _pumpSurface(
  WidgetTester tester,
  List<Map<String, Object>> body,
) async {
  final controller = QuillController(
    document: MemoEditorDocument.fromJson(body),
    selection: const TextSelection.collapsed(offset: 0),
    readOnly: true,
  );
  addTearDown(controller.dispose);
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
      supportedLocales: const [Locale('en'), Locale('zh'), Locale('zh', 'TW')],
      home: Scaffold(
        body: MemoEditorSurface(
          controller: controller,
          scrollState: MemoEditorScrollState(),
          readOnly: true,
          onTapUp: (details, position) => false,
          contextMenuBuilder: (context, state) => const SizedBox.shrink(),
          onEditError: () {},
          embedBuilders: const [],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('代码块之后的列表从 1 开始编号', (tester) async {
    await _pumpSurface(tester, _codeThenList);

    // 代码块两行各自编号 1、2，有序列表仍从 1 开始。
    expect(_markers(tester), ['1.', '2.', '1.', '2.', '3.']);
  });

  testWidgets('没有代码块时有序列表编号不变', (tester) async {
    await _pumpSurface(tester, [
      {'insert': '第一项'},
      {
        'insert': '\n',
        'attributes': {'list': 'ordered'},
      },
      {'insert': '第二项'},
      {
        'insert': '\n',
        'attributes': {'list': 'ordered'},
      },
    ]);

    expect(_markers(tester), ['1.', '2.']);
  });
}
