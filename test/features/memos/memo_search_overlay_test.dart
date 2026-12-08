import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/features/memos/presentation/memo_search_overlay.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/theme/app_theme.dart';
import 'package:sesame_notes/theme/icons/app_icons.dart';

/// 在 360dp 宽的页面下渲染查找 UI，核对排版与回调。
Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme(platform: TargetPlatform.android),
      locale: const Locale('zh'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: textScaler),
          child: Scaffold(body: child),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('查找栏显示提示文案，支持输入与取消', (tester) async {
    final input = TextEditingController();
    addTearDown(input.dispose);
    final changes = <String>[];
    var cancelled = false;
    await _pump(
      tester,
      Column(
        children: [
          MemoSearchHeader(
            controller: input,
            onChanged: changes.add,
            onCancel: () => cancelled = true,
          ),
          const Spacer(),
        ],
      ),
    );

    expect(find.text('笔记内容'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.enterText(find.byType(TextField), '备忘');
    expect(changes, ['备忘']);

    await tester.tap(find.text('取消'));
    expect(cancelled, isTrue);
  });

  testWidgets('无命中时显示 0/0 且左右跳转禁用', (tester) async {
    await _pump(
      tester,
      const Column(
        children: [
          Spacer(),
          MemoSearchMatchBar(counter: '0/0', onPrevious: null, onNext: null),
        ],
      ),
    );

    expect(find.text('0/0'), findsOneWidget);
    expect(tester.takeException(), isNull);
    final taps = tester
        .widgetList<InkWell>(find.byType(InkWell))
        .map((inkWell) => inkWell.onTap);
    expect(taps, isNotEmpty);
    expect(taps.every((onTap) => onTap == null), isTrue);
  });

  testWidgets('有命中时显示当前/总数并可左右跳转', (tester) async {
    final taps = <String>[];
    await _pump(
      tester,
      Column(
        children: [
          const Spacer(),
          MemoSearchMatchBar(
            counter: '2/5',
            onPrevious: () => taps.add('previous'),
            onNext: () => taps.add('next'),
          ),
        ],
      ),
    );

    expect(find.text('2/5'), findsOneWidget);
    await tester.tap(find.byIcon(AppIcons.chevronLeft));
    await tester.tap(find.byIcon(AppIcons.chevronRight));
    expect(taps, ['previous', 'next']);
  });

  testWidgets('文字放大后查找 UI 不溢出', (tester) async {
    final input = TextEditingController();
    addTearDown(input.dispose);
    await _pump(
      tester,
      Column(
        children: [
          MemoSearchHeader(
            controller: input,
            onChanged: (_) {},
            onCancel: () {},
          ),
          const Spacer(),
          MemoSearchMatchBar(counter: '1/3', onPrevious: () {}, onNext: () {}),
        ],
      ),
      textScaler: const TextScaler.linear(1.6),
    );

    expect(tester.takeException(), isNull);
  });
}
