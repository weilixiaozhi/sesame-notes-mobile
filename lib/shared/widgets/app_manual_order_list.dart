import 'package:flutter/material.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/theme/colors.dart';
import 'package:sesame_notes/theme/dimens.dart';
import 'package:sesame_notes/theme/icons/app_icons.dart';

import 'app_selection.dart';

/// 行构建器：调用方只负责行内容，选择态复选框、点击切换与长按进入选择由组件统一接线。
typedef AppManualOrderRowBuilder<T> =
    Widget Function(
      BuildContext context,
      T item, {
      required bool selecting,
      required bool selected,
      required VoidCallback onSelectionChanged,
      required VoidCallback onLongPress,
    });

/// 手动排序列表。
///
/// 列表默认按 [entries] 顺序展示；选择模式下每行行尾出现拖动把手，长按把手
/// 开始上下拖动。拖动草稿、保存锁与手势快照由组件内部维护，持久化交给
/// [onPersistOrder]，失败只回调 [onOrderError] 供页面提示，不改变已保存数据。
class AppManualOrderList<T> extends StatefulWidget {
  const AppManualOrderList({
    super.key,
    required this.entries,
    required this.idOf,
    required this.selection,
    required this.rowBuilder,
    required this.onPersistOrder,
    required this.onOrderError,
    this.captureGuard,
    this.isGuardCurrent,
    this.onSavingChanged,
    this.padding = EdgeInsets.zero,
    this.header,
    this.footer,
    this.empty,
  });

  /// 当前已排序的记录，页面按仓储查询顺序传入。
  final List<T> entries;

  /// 记录稳定标识，用于行 key 与拖拽索引。
  final String Function(T item) idOf;

  /// 多选状态：选择模式下才展示拖动把手。
  final AppSelectionController selection;

  /// 行内容构建器；组件负责外层 Expanded 与拖动把手布局。
  final AppManualOrderRowBuilder<T> rowBuilder;

  /// 拖动完成后保存新的可见顺序；[snapshot] 是手势开始时的可见列表，
  /// [reordered] 是拖拽后的完整可见顺序，[guard] 是手势开始时捕获的上下文。
  final Future<void> Function(
    List<T> snapshot,
    List<T> reordered,
    Object? guard,
  )
  onPersistOrder;

  /// 保存失败时回调，页面负责日志、提示与错误码文案。
  final void Function(Object error) onOrderError;

  /// 手势开始时捕获当前上下文（如账号/本子目标），保存前用于复核。
  final Object? Function()? captureGuard;

  /// 保存前判断手势上下文是否仍然有效；无效时丢弃本次拖动。
  final bool Function(Object guard)? isGuardCurrent;

  /// 保存状态变化通知，页面据此禁用底部操作栏或分页入口。
  final ValueChanged<bool>? onSavingChanged;

  /// 列表内边距。
  final EdgeInsets padding;
  final Widget? header;
  final Widget? footer;

  /// 空数据时展示的内容；为空时渲染占位块。
  final Widget? empty;

  @override
  State<AppManualOrderList<T>> createState() => _AppManualOrderListState<T>();
}

class _AppManualOrderListState<T> extends State<AppManualOrderList<T>> {
  /// 拖动中的乐观顺序；仅在保存期间替代 [widget.entries] 渲染。
  List<T>? _orderDraft;

  /// 保存锁：保存期间禁止再次拖动、点击行与翻页。
  bool _saving = false;

  /// 拖动手势开始时的可见快照与上下文，用于保存前复核。
  List<T>? _gestureEntries;
  Object? _gestureGuard;
  bool _gestureCaptured = false;
  bool _gestureCancelled = false;

  @override
  void initState() {
    super.initState();
    widget.selection.addListener(_onSelectionChanged);
  }

  /// 选择状态同时驱动列表重建：页面即使不额外监听也能正确切换复选框与把手。
  void _onSelectionChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant AppManualOrderList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.selection, widget.selection)) {
      oldWidget.selection.removeListener(_onSelectionChanged);
      widget.selection.addListener(_onSelectionChanged);
    }
    if (!widget.selection.active && oldWidget.selection.active) {
      // 保留取消标记，让拖拽收尾回调丢弃本次顺序。
      _gestureCancelled = true;
      _gestureEntries = null;
      _gestureGuard = null;
      _gestureCaptured = false;
    }
  }

  @override
  void dispose() {
    widget.selection.removeListener(_onSelectionChanged);
    super.dispose();
  }

  /// 开始拖动时固定可见快照与上下文，后续数据变化不会改变本次手势语义。
  void _onReorderStart(int _) {
    _gestureCancelled = false;
    _gestureEntries = List<T>.of(widget.entries);
    _gestureGuard = widget.captureGuard?.call();
    _gestureCaptured = true;
  }

  /// 拖动结束后先本地乐观展示草稿，再交给页面持久化。
  Future<void> _onReorderItem(int oldIndex, int newIndex) async {
    if (_saving) return;
    if (oldIndex == newIndex) {
      _resetGesture();
      return;
    }
    // 无拖动手势的辅助功能重排没有 onReorderStart，使用当前列表补齐快照。
    final snapshot = _gestureCaptured
        ? _gestureEntries ?? widget.entries
        : List<T>.of(widget.entries);
    final guard = _gestureCaptured
        ? _gestureGuard
        : widget.captureGuard?.call();
    final cancelled = _gestureCancelled;
    _resetGesture();
    if (cancelled) return;
    if (guard != null &&
        widget.isGuardCurrent != null &&
        !widget.isGuardCurrent!(guard)) {
      return;
    }
    final draft = List<T>.of(snapshot);
    final moved = List<T>.of(snapshot);
    final item = moved.removeAt(oldIndex);
    moved.insert(newIndex, item);
    draft
      ..clear()
      ..addAll(moved);
    setState(() {
      _saving = true;
      _orderDraft = draft;
    });
    widget.onSavingChanged?.call(true);
    try {
      await widget.onPersistOrder(snapshot, draft, guard);
    } catch (error) {
      widget.onOrderError(error);
    } finally {
      if (mounted) {
        setState(() {
          _orderDraft = null;
          _saving = false;
        });
        widget.onSavingChanged?.call(false);
      }
    }
  }

  /// 手势上下文在数据变化时由页面决定是否作废，避免把旧顺序写入新目标。
  void _resetGesture() {
    _gestureEntries = null;
    _gestureGuard = null;
    _gestureCaptured = false;
    _gestureCancelled = false;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final rows = _orderDraft ?? widget.entries;
    if (rows.isEmpty) {
      return widget.empty ?? const SizedBox.shrink();
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_saving) const LinearProgressIndicator(),
        Expanded(
          child: ReorderableListView.builder(
            buildDefaultDragHandles: false,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: widget.padding,
            header: widget.header,
            footer: widget.footer,
            onReorderStart: _onReorderStart,
            onReorderItem: (oldIndex, newIndex) {
              // 保存锁在组件内部二次校验，异步回调不会重复提交。
              if (_saving) return;
              _onReorderItem(oldIndex, newIndex);
            },
            itemCount: rows.length,
            itemBuilder: (context, index) {
              final item = rows[index];
              final selecting = widget.selection.active;
              final id = widget.idOf(item);
              final row = widget.rowBuilder(
                context,
                item,
                selecting: selecting,
                selected: widget.selection.contains(id),
                onSelectionChanged: () {
                  if (!_saving) widget.selection.toggle(id);
                },
                onLongPress: () {
                  if (!_saving) widget.selection.enter(id);
                },
              );
              // 保存期间禁用行交互，避免与顺序写入交错。
              final interactiveRow = _saving ? IgnorePointer(child: row) : row;
              return Row(
                key: ValueKey<String>(id),
                children: [
                  Expanded(child: interactiveRow),
                  if (selecting && rows.length > 1)
                    SizedBox(
                      width: kMinInteractiveDimension,
                      height: kMinInteractiveDimension,
                      child: ReorderableDelayedDragStartListener(
                        index: index,
                        enabled: !_saving,
                        // 语义标签替代长按 Tooltip，避免长按手势被提示气泡抢占。
                        child: Semantics(
                          label: l.memoReorder,
                          child: Center(
                            child: Icon(
                              AppIcons.dragHandle,
                              size: AppDimens.icon20,
                              color: AppTokens.iconTertiary(context),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
