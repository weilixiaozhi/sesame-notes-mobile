import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/shared/widgets/app_selection.dart';
import 'package:sesame_notes/theme/app_theme.dart';
import 'package:sesame_notes/theme/colors.dart';
import 'package:sesame_notes/theme/dimens.dart';

/// 选择栏测试宿主：统一主题与本地化，底部操作栏直接挂在 Scaffold 上。
Widget _selectionApp(
  AppSelectionController controller,
  VoidCallback onDelete, {
  List<Widget> actions = const <Widget>[],
  bool busy = false,
  String? hint,
  double textScale = 1,
}) => MaterialApp(
  theme: AppTheme.lightTheme(platform: TargetPlatform.android),
  locale: const Locale('zh'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(
      context,
    ).copyWith(textScaler: TextScaler.linear(textScale)),
    child: child!,
  ),
  home: Scaffold(
    body: const Center(child: Text('列表内容')),
    bottomNavigationBar: AppSelectionActionBar(
      controller: controller,
      onDelete: onDelete,
      actions: actions,
      busy: busy,
      hint: hint,
    ),
  ),
);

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

  test('exitActiveSelections 退出所有进行中的选择', () {
    final first = AppSelectionController();
    final second = AppSelectionController();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    final before = appSelectionModeCount.value;

    first.enter('a');
    second.enter('b');
    expect(appSelectionModeCount.value, before + 2);

    expect(exitActiveSelections(), isTrue);
    expect(first.active, isFalse);
    expect(second.active, isFalse);
    expect(appSelectionModeCount.value, before);
    // 全部退出后登记表为空，后续返回手势交还给壳层其它逻辑。
    expect(exitActiveSelections(), isFalse);
  });

  test('销毁进行中的控制器会注销全局登记', () {
    final controller = AppSelectionController();
    final before = appSelectionModeCount.value;
    controller.enter('a');
    expect(appSelectionModeCount.value, before + 1);

    controller.dispose();
    expect(appSelectionModeCount.value, before);
    expect(exitActiveSelections(), isFalse);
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

  testWidgets('全选与删除使用同一文字按钮规格', (tester) async {
    final controller = AppSelectionController();
    addTearDown(controller.dispose);
    controller.syncAvailable(['a', 'b']);
    controller.enter('a');
    await tester.pumpWidget(_selectionApp(controller, () {}));
    await tester.pump();

    final context = tester.element(find.byType(AppSelectionActionBar));
    final selectAll = find.widgetWithText(TextButton, '全选');
    final delete = find.widgetWithText(TextButton, '删除（1）');
    final selectAllButton = tester.widget<TextButton>(selectAll);
    final deleteButton = tester.widget<TextButton>(delete);

    // 两个文字按钮高度一致且触达高度为 40，按钮尺寸贴合文字。
    expect(tester.getSize(selectAll).height, AppDimens.p40);
    expect(tester.getSize(delete).height, AppDimens.p40);
    // 退出图标与文字按钮同为 40 高触达区，操作栏只占一条工具行。
    expect(
      tester.getSize(find.byTooltip('退出选择')).height,
      greaterThanOrEqualTo(AppDimens.p40),
    );
    expect(
      tester.getSize(find.byType(AppSelectionActionBar)).height,
      AppDimens.p40 + AppDimens.p4 * 2,
    );
    // 退出图标、计数与两个按钮在同一工具行内垂直居中。
    final barRect = tester.getRect(find.byType(AppSelectionActionBar));
    final rowCenterY = barRect.top + barRect.height / 2;
    for (final finder in <Finder>[
      find.byTooltip('退出选择'),
      find.widgetWithText(TextButton, '全选'),
      find.widgetWithText(TextButton, '删除（1）'),
    ]) {
      expect(
        tester.getCenter(finder).dy,
        closeTo(rowCenterY, 0.5),
        reason: '$finder',
      );
    }
    // 删除用错误色区分，全选用主题链接色，其余规格相同。
    expect(
      deleteButton.style?.foregroundColor?.resolve(<WidgetState>{}),
      AppTokens.error(context),
    );
    expect(
      selectAllButton.style?.foregroundColor?.resolve(<WidgetState>{}),
      AppTokens.textLink(context),
    );
    // 计数与按钮使用同一字号，文字层级协调。
    final buttonTextStyle = selectAllButton.style!.textStyle!.resolve(
      <WidgetState>{},
    )!;
    final countStyle = tester.widget<Text>(find.text('已选 1 项')).style!;
    expect(countStyle.fontSize, buttonTextStyle.fontSize);
  });

  testWidgets('业务附加操作渲染在全选与删除之间', (tester) async {
    final controller = AppSelectionController();
    addTearDown(controller.dispose);
    var exported = 0;
    controller.syncAvailable(['a', 'b']);
    controller.enter('a');
    await tester.pumpWidget(
      _selectionApp(
        controller,
        () {},
        actions: [
          TextButton(onPressed: () => exported++, child: const Text('导出')),
          const TextButton(onPressed: null, child: Text('批量移动')),
        ],
      ),
    );
    await tester.pump();

    final selectAllX = tester.getCenter(find.text('全选')).dx;
    final exportX = tester.getCenter(find.text('导出')).dx;
    final deleteX = tester.getCenter(find.text('删除（1）')).dx;
    expect(exportX, greaterThan(selectAllX));
    expect(exportX, lessThan(deleteX));

    // 业务操作的禁用态由页面控件维护，操作栏原样渲染并保持禁用。
    final disabled = tester.widget<TextButton>(
      find.widgetWithText(TextButton, '批量移动'),
    );
    expect(disabled.onPressed, isNull);

    await tester.tap(find.text('导出'));
    expect(exported, 1);
  });

  testWidgets('忙碌态禁用退出、全选与删除', (tester) async {
    final controller = AppSelectionController();
    addTearDown(controller.dispose);
    var deleted = false;
    controller.syncAvailable(['a', 'b']);
    controller.enter('a');
    await tester.pumpWidget(
      _selectionApp(controller, () => deleted = true, busy: true),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.text('删除（1）'));
    await tester.tap(find.text('全选'));
    await tester.pump();
    await tester.tap(find.byTooltip('退出选择'));
    await tester.pump();

    expect(deleted, isFalse);
    expect(controller.count, 1);
    expect(controller.active, isTrue);
  });

  testWidgets('窄屏大字号下操作栏不溢出', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = AppSelectionController();
    addTearDown(controller.dispose);
    controller.syncAvailable(['a', 'b', 'c']);
    controller.enter('a');
    await tester.pumpWidget(
      _selectionApp(controller, () {}, textScale: 2, hint: '长按拖动排序'),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('已选 1 项'), findsOneWidget);
    expect(find.text('全选'), findsOneWidget);
    expect(find.text('删除（1）'), findsOneWidget);
  });
}
