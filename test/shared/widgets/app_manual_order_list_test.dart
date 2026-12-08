import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/shared/widgets/app_manual_order_list.dart';
import 'package:sesame_notes/shared/widgets/app_selection.dart';
import 'package:sesame_notes/theme/app_theme.dart';
import 'package:sesame_notes/theme/icons/app_icons.dart';

/// 列表测试宿主：真实主题与本地化，条目为简单文本行。
Widget _orderListApp({
  required AppSelectionController selection,
  required List<String> entries,
  required Future<void> Function(
    List<String> snapshot,
    List<String> reordered,
    Object? guard,
  )
  onPersistOrder,
  ValueChanged<bool>? onSavingChanged,
}) => MaterialApp(
  theme: AppTheme.lightTheme(platform: TargetPlatform.android),
  locale: const Locale('zh'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: AppManualOrderList<String>(
      entries: entries,
      idOf: (item) => item,
      selection: selection,
      onPersistOrder: onPersistOrder,
      onOrderError: (_) {},
      onSavingChanged: onSavingChanged,
      rowBuilder:
          (
            context,
            item, {
            required selecting,
            required selected,
            required onSelectionChanged,
            required onLongPress,
          }) => ListTile(
            title: Text(item),
            leading: selecting
                ? AppSelectableCheckbox(
                    value: selected,
                    onChanged: (_) => onSelectionChanged(),
                  )
                : null,
            onTap: selecting ? onSelectionChanged : null,
            onLongPress: onLongPress,
          ),
    ),
  ),
);

void main() {
  testWidgets('浏览态不展示拖动把手，选择态每行展示把手', (tester) async {
    final selection = AppSelectionController();
    addTearDown(selection.dispose);
    await tester.pumpWidget(
      _orderListApp(
        selection: selection,
        entries: const ['a', 'b', 'c'],
        onPersistOrder: (_, _, _) async {},
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(AppIcons.dragHandle), findsNothing);

    selection.syncAvailable(['a', 'b', 'c']);
    selection.enter('a');
    await tester.pumpAndSettle();
    expect(find.byIcon(AppIcons.dragHandle), findsNWidgets(3));
  });

  testWidgets('选择态只有 1 条记录时不需要排序把手', (tester) async {
    final selection = AppSelectionController();
    addTearDown(selection.dispose);
    await tester.pumpWidget(
      _orderListApp(
        selection: selection,
        entries: const ['only'],
        onPersistOrder: (_, _, _) async {},
      ),
    );
    await tester.pumpAndSettle();
    selection.syncAvailable(['only']);
    selection.enter('only');
    await tester.pumpAndSettle();
    expect(find.byIcon(AppIcons.dragHandle), findsNothing);
  });

  testWidgets('拖动把手后按新顺序保存并退出保存态', (tester) async {
    final selection = AppSelectionController();
    addTearDown(selection.dispose);
    List<String>? saved;
    bool? savingFlag;
    await tester.pumpWidget(
      _orderListApp(
        selection: selection,
        entries: const ['a', 'b', 'c'],
        onPersistOrder: (snapshot, reordered, guard) async {
          saved = reordered;
        },
        onSavingChanged: (saving) => savingFlag = saving,
      ),
    );
    await tester.pumpAndSettle();
    selection.syncAvailable(['a', 'b', 'c']);
    selection.enter('a');
    await tester.pumpAndSettle();

    // 长按行尾把手后向上拖动，验证草稿顺序与保存回调。
    final handle = find.byIcon(AppIcons.dragHandle).at(2);
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 800));
    for (var step = 0; step < 8; step++) {
      await gesture.moveBy(const Offset(0, -24));
      await tester.pump(const Duration(milliseconds: 40));
    }
    await gesture.up();
    await tester.pumpAndSettle();

    expect(saved, isNotNull);
    expect(saved!.first, 'c');
    expect(saved!.toSet(), {'a', 'b', 'c'});
    expect(savingFlag, isFalse);
  });
}
