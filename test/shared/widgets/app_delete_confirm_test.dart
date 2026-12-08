import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/shared/widgets/app_delete_confirm.dart';
import 'package:sesame_notes/theme/app_theme.dart';

/// 弹窗操作结果由页面入口记录，断言成功后/失败取消后的返回值。
bool? resultSink;

void main() {
  tearDown(() => resultSink = null);

  testWidgets('单条删除使用统一标题、识别信息与不可撤销正文', (tester) async {
    var confirmed = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme(platform: TargetPlatform.android),
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                resultSink = await showAppDeleteConfirmation(
                  context,
                  objectLabel: '账单',
                  detail: '餐饮',
                  onConfirm: () async => confirmed = true,
                );
              },
              child: const Text('打开'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();

    expect(find.text('删除这条账单？'), findsOneWidget);
    expect(find.textContaining('将删除「餐饮」。'), findsOneWidget);
    expect(find.textContaining('此操作无法撤销。'), findsOneWidget);

    await tester.tap(find.text('删除'));
    await tester.pumpAndSettle();
    expect(confirmed, isTrue);
    expect(resultSink, isTrue);
  });

  testWidgets('批量删除标题包含数量，正文包含业务影响', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme(platform: TargetPlatform.android),
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                resultSink = await showAppDeleteConfirmation(
                  context,
                  objectLabel: '训练',
                  count: 3,
                  impact: '已生成的训练与历史会保留。',
                  onConfirm: () async {},
                );
              },
              child: const Text('打开'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();

    expect(find.text('删除选中的 3 条训练？'), findsOneWidget);
    expect(find.textContaining('已生成的训练与历史会保留。'), findsOneWidget);
  });

  testWidgets('删除失败在弹窗内展示统一失败提示且不关闭', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme(platform: TargetPlatform.android),
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                resultSink = await showAppDeleteConfirmation(
                  context,
                  objectLabel: '备忘',
                  detail: '周末计划',
                  onConfirm: () async => throw StateError('boom'),
                );
              },
              child: const Text('打开'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('删除'));
    await tester.pumpAndSettle();

    expect(find.text('删除失败，请重试'), findsOneWidget);
    expect(find.text('删除这条备忘？'), findsOneWidget);

    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(resultSink, isFalse);
  });
}
