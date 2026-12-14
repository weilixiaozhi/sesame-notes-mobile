import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/data/models/app_mode.dart';
import 'package:sesame_notes/data/models/day_event.dart';
import 'package:sesame_notes/features/categories/application/category_picker_providers.dart';
import 'package:sesame_notes/features/days/application/day_providers.dart';
import 'package:sesame_notes/features/fitness/application/fitness_providers.dart';
import 'package:sesame_notes/features/settings/application/auto_backup_providers.dart';
import 'package:sesame_notes/features/settings/infrastructure/auto_backup_service.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/shell/app_shell.dart';
import 'package:sesame_notes/shared/providers/ui_state_providers.dart';
import 'package:sesame_notes/theme/app_theme.dart';

/// 布局用例只读取自动备份开关，不写文件也不请求网络。
AutoBackupService _disabledBackup() => AutoBackupService(
  loadEnabled: () async => false,
  loadLastSuccess: () async => null,
  markSuccess: (_, _) async {},
  markDirty: () async {},
  createLocalBackup: () async => throw StateError('布局用例不创建备份'),
  uploadToCloud: (_) async => null,
);

/// 外壳内容 MediaQuery 只承接页头与键盘，页面内层 Scaffold 不能再次避让。
void main() {
  test('内容 MediaQuery 去掉顶部安全区和已经由外壳扣除的键盘 inset', () {
    const media = MediaQueryData(
      size: Size(360, 800),
      padding: EdgeInsets.only(top: 24, bottom: 34),
      viewInsets: EdgeInsets.only(bottom: 300),
    );

    final page = appShellContentMediaQuery(media, removeTop: true);
    expect(page.padding.top, 0);
    expect(page.padding.bottom, 34);
    expect(page.viewInsets.bottom, 0);
    expect(page.size, media.size);

    // 日历页保留顶部安全区，键盘 inset 同样只由外壳 Scaffold 扣除。
    final calendar = appShellContentMediaQuery(media, removeTop: false);
    expect(calendar.padding.top, 24);
    expect(calendar.viewInsets.bottom, 0);
  });

  testWidgets('日子工具输入框聚焦后内容区不被键盘二次压缩', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = FakeViewPadding.zero;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

    final container = ProviderContainer(
      overrides: [
        dayTodayProvider.overrideWithValue(DateOnly(2026, 12, 14)),
        currentDayBookProvider.overrideWithValue(const AsyncData(null)),
        fitnessRunningWorkoutProvider.overrideWith((ref) => Stream.value(null)),
        autoBackupCoordinatorProvider.overrideWithValue(_disabledBackup()),
        categoryPickerPrewarmProvider.overrideWith((ref) {}),
      ],
    );
    addTearDown(container.dispose);
    container.read(currentModeProvider.notifier).set(AppMode.days);
    container.read(bottomTabIndexProvider.notifier).set(1);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme(platform: TargetPlatform.android),
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SesameNotesApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 页头内的横向页签也有 Scrollable，只沿输入框向上定位工具页列表。
    final pageList = find.ancestor(
      of: find.byType(TextField),
      matching: find.byType(ListView),
    );
    final pageScrollable = tester.state<ScrollableState>(
      find.descendant(of: pageList, matching: find.byType(Scrollable)).first,
    );

    await tester.tap(find.byType(TextField));
    await tester.pump();
    // 模拟键盘弹出：外壳 Scaffold 扣掉 320 后，内层页面仍应保留同样高度的内容区。
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await tester.pump();
    await tester.pump();

    final pageTop = tester.getTopLeft(pageList).dy;
    final fieldTop = tester.getTopLeft(find.byType(TextField)).dy;
    expect(pageScrollable.position.viewportDimension, greaterThan(300));
    // 聚焦后只做最小滚动，输入框不能贴到内容区顶部。
    expect(fieldTop, greaterThan(pageTop + 100));
  });
}
