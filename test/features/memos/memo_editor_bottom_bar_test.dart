import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/features/memos/presentation/widgets/memo_editor_bottom_bar.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/theme/app_theme.dart';

/// 底部胶囊贴在页面底部渲染，与真实页面的列布局保持一致。
Future<void> _pumpBar(WidgetTester tester, Widget bar) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme(platform: TargetPlatform.android),
      locale: const Locale('zh'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: Column(children: [const Spacer(), bar])),
    ),
  );
}

void main() {
  testWidgets('只读底栏只有编辑入口', (tester) async {
    var edited = false;
    await _pumpBar(tester, MemoReadOnlyBottomBar(onEdit: () => edited = true));

    expect(find.text('编辑'), findsOneWidget);
    expect(find.text('格式'), findsNothing);
    await tester.tap(find.text('编辑'));
    expect(edited, isTrue);
  });

  testWidgets('只读底栏胶囊按内容收缩不铺满整行', (tester) async {
    await _pumpBar(tester, MemoReadOnlyBottomBar(onEdit: () {}));

    final capsule = tester.getSize(
      find.ancestor(of: find.text('编辑'), matching: find.byType(InkWell)).first,
    );
    // 800 宽的测试画布下，单入口胶囊应远小于半屏宽。
    expect(capsule.width, lessThan(400));
    expect(capsule.height, 48);
  });

  testWidgets('编辑底栏包含格式、插入图片与添加三个入口', (tester) async {
    final taps = <String>[];
    await _pumpBar(
      tester,
      MemoEditingBottomBar(
        onFormat: () => taps.add('format'),
        onInsertImage: () => taps.add('image'),
        onAdd: () => taps.add('add'),
      ),
    );

    expect(find.text('格式'), findsOneWidget);
    expect(find.text('插入图片'), findsOneWidget);
    expect(find.text('添加'), findsOneWidget);
    expect(find.text('粘贴图片'), findsNothing);

    await tester.tap(find.text('格式'));
    await tester.tap(find.text('插入图片'));
    await tester.tap(find.text('添加'));
    expect(taps, ['format', 'image', 'add']);
  });

  testWidgets('剪切图片后底栏多出粘贴图片入口', (tester) async {
    var pasted = false;
    await _pumpBar(
      tester,
      MemoEditingBottomBar(
        onFormat: () {},
        onInsertImage: () {},
        onAdd: () {},
        onPasteImage: () => pasted = true,
      ),
    );

    expect(find.text('粘贴图片'), findsOneWidget);
    await tester.tap(find.text('粘贴图片'));
    expect(pasted, isTrue);
  });
}
