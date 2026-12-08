import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/shared/widgets/app_sheet.dart';
import 'package:sesame_notes/theme/app_theme.dart';

/// 测试用屏幕逻辑尺寸，定高弹层按屏高占比计算高度。
const _screen = Size(578, 1280);

/// 弹层测试宿主：统一主题与本地化后从页面按钮打开真实弹层路由。
Future<void> _pumpSheet(
  WidgetTester tester, {
  required bool fillHeight,
  required Widget content,
}) async {
  tester.view.physicalSize = _screen;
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
            onPressed: () => showAppSheet<void>(
              context: context,
              child: AppSheet(
                fillHeight: fillHeight,
                title: '切换本子',
                child: content,
              ),
            ),
            child: const Text('打开'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('打开'));
  await tester.pumpAndSettle();
}

/// 定高弹层取最大屏占比，与无内容时的扩展高度一致。
double _filledHeight() => _screen.height * kAppSheetHeightFactor;

void main() {
  testWidgets('定高弹层短内容撑满最大屏占比高度', (tester) async {
    await _pumpSheet(
      tester,
      fillHeight: true,
      content: const SizedBox(height: 40),
    );

    expect(tester.getSize(find.byType(AppSheet)).height, _filledHeight());
  });

  testWidgets('定高弹层较高内容仍保持最大屏占比高度', (tester) async {
    await _pumpSheet(
      tester,
      fillHeight: true,
      content: const SizedBox(height: 320),
    );

    expect(tester.getSize(find.byType(AppSheet)).height, _filledHeight());
  });

  testWidgets('普通弹层继续按内容自适应高度', (tester) async {
    await _pumpSheet(
      tester,
      fillHeight: false,
      content: const SizedBox(height: 40),
    );

    expect(
      tester.getSize(find.byType(AppSheet)).height,
      lessThan(_filledHeight()),
    );
  });
}
