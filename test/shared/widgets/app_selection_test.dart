import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/shared/widgets/app_selection.dart';
import 'package:sesame_notes/theme/app_theme.dart';

/// 选择栏测试宿主：统一主题与本地化，底部操作栏直接挂在 Scaffold 上。
Widget _selectionApp(AppSelectionController controller, VoidCallback onDelete) {
  return MaterialApp(
    theme: AppTheme.lightTheme(platform: TargetPlatform.android),
    locale: const Locale('zh'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: const Center(child: Text('列表内容')),
      bottomNavigationBar: AppSelectionActionBar(
        controller: controller,
        onDelete: onDelete,
      ),
    ),
  );
}

void main() {
  test('长按进入选择模式并选中按下的记录', () {
    final controller = AppSelectionController();
    addTearDown(controller.dispose);

    controller.enter('a');
    expect(controller.active, isTrue);
    expect(controller.selectedIds, {'a'});

    controller.toggle('b');
    expect(controller.selectedIds, {'a', 'b'});
    controller.toggle('a');
    expect(controller.selectedIds, {'b'});
  });

  test('全选当前可见记录，再点一次取消全选', () {
    final controller = AppSelectionController();
    addTearDown(controller.dispose);
    controller.syncAvailable(['a', 'b']);
    controller.enter();

    controller.toggleSelectAll();
    expect(controller.selectedIds, {'a', 'b'});
    expect(controller.allSelected, isTrue);

    controller.toggleSelectAll();
    expect(controller.selectedIds, isEmpty);
    expect(controller.allSelected, isFalse);
  });

  test('数据刷新后清理不可见的选中项', () {
    final controller = AppSelectionController();
    addTearDown(controller.dispose);
    controller.syncAvailable(['a', 'b']);
    controller.enter('a');
    controller.toggle('b');

    controller.syncAvailable(['b', 'c']);
    expect(controller.selectedIds, {'b'});
    expect(controller.availableIds, {'b', 'c'});
  });

  test('退出选择模式清空选择', () {
    final controller = AppSelectionController();
    addTearDown(controller.dispose);
    controller.enter('a');
    controller.exit();
    expect(controller.active, isFalse);
    expect(controller.selectedIds, isEmpty);
  });

  test('选择模式计数供业务壳隐藏悬浮新增', () {
    final before = appSelectionModeCount.value;
    final controller = AppSelectionController();
    controller.enter('a');
    expect(appSelectionModeCount.value, before + 1);
    controller.exit();
    expect(appSelectionModeCount.value, before);
    controller.enter('a');
    controller.dispose();
    expect(appSelectionModeCount.value, before);
  });

  testWidgets('操作栏展示计数并触发删除', (tester) async {
    final controller = AppSelectionController();
    addTearDown(controller.dispose);
    var deleted = false;
    controller.syncAvailable(['a', 'b']);
    controller.enter('a');
    await tester.pumpWidget(_selectionApp(controller, () => deleted = true));
    await tester.pump();

    expect(find.text('已选 1 项'), findsOneWidget);
    expect(find.text('删除（1）'), findsOneWidget);

    await tester.tap(find.text('删除（1）'));
    expect(deleted, isTrue);
  });

  testWidgets('操作栏全选与退出同步控制器', (tester) async {
    final controller = AppSelectionController();
    addTearDown(controller.dispose);
    controller.syncAvailable(['a', 'b']);
    controller.enter('a');
    await tester.pumpWidget(_selectionApp(controller, () {}));
    await tester.pump();

    await tester.tap(find.text('全选'));
    await tester.pump();
    expect(controller.selectedIds, {'a', 'b'});
    expect(find.text('已选 2 项'), findsOneWidget);
    expect(find.text('取消全选'), findsOneWidget);

    await tester.tap(find.text('取消全选'));
    await tester.pump();
    expect(controller.count, 0);

    await tester.tap(find.byTooltip('退出选择'));
    await tester.pump();
    expect(controller.active, isFalse);
  });
}
