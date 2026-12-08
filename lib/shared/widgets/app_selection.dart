import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/theme/colors.dart';
import 'package:sesame_notes/theme/dimens.dart';
import 'package:sesame_notes/theme/icons/app_icons.dart';
import 'package:sesame_notes/theme/typography.dart';

import 'app_primary_button.dart';

/// 当前处于选择模式的列表数量。
///
/// 业务壳监听该计数隐藏悬浮新增入口，避免浮动按钮遮挡页面底部的批量操作栏；
/// 控制器进入/退出选择时维护计数，页面销毁时释放，不依赖页面额外上报。
final ValueNotifier<int> appSelectionModeCount = ValueNotifier<int>(0);

/// 列表多选状态。
///
/// 页面持有一个控制器：列表行读取 [active]/[contains] 渲染复选框并通过
/// [enter]/[toggle] 更新选择，底部 [AppSelectionActionBar] 负责全选、批量操作
/// 和退出。列表数据变化时必须把当前可见 id 交给 [syncAvailable]，
/// 不可见的选中项会被自动清理。
class AppSelectionController extends ChangeNotifier {
  bool _active = false;
  final Set<String> _selected = <String>{};
  Set<String> _available = const <String>{};
  bool _disposed = false;
  bool _notifyScheduled = false;

  /// 是否处于选择模式。
  bool get active => _active;

  /// 当前选中的记录 id（只读快照）。
  Set<String> get selectedIds => Set.unmodifiable(_selected);

  /// 选中数量。
  int get count => _selected.length;

  /// 当前列表可见的记录 id。
  Set<String> get availableIds => _available;

  /// 当前可见记录是否全部被选中。
  bool get allSelected =>
      _available.isNotEmpty && _selected.length == _available.length;

  /// 指定记录是否被选中。
  bool contains(String id) => _selected.contains(id);

  /// 长按列表项进入选择模式，并选中按下的这条记录。
  void enter([String? initialId]) {
    var changed = false;
    if (!_active) {
      _active = true;
      appSelectionModeCount.value++;
      changed = true;
    }
    if (initialId != null) {
      changed = _selected.add(initialId) || changed;
    }
    if (changed) notifyListeners();
  }

  /// 退出选择模式并清空选择。
  void exit() {
    if (!_active && _selected.isEmpty) return;
    if (_active) {
      _active = false;
      appSelectionModeCount.value--;
    }
    _selected.clear();
    notifyListeners();
  }

  /// 单击列表项切换该记录的选中状态。
  void toggle(String id) {
    if (!_active) return;
    if (!_selected.remove(id)) _selected.add(id);
    notifyListeners();
  }

  /// 全选当前可见记录；已全部选中时改为清空选择。
  void toggleSelectAll() {
    if (!_active) return;
    if (allSelected) {
      _selected.clear();
    } else {
      _selected
        ..clear()
        ..addAll(_available);
    }
    notifyListeners();
  }

  /// 同步列表当前可见记录：数据刷新或翻页后清理已不存在的选中项。
  /// 允许在列表 build 期间调用，通知延后到当前帧结束。
  void syncAvailable(Iterable<String> ids) {
    final next = ids.toSet();
    final availabilityChanged =
        next.length != _available.length || !next.containsAll(_available);
    _available = next;
    final before = _selected.length;
    _selected.removeWhere((id) => !_available.contains(id));
    if (availabilityChanged || _selected.length != before) {
      _notifyAfterBuild();
    }
  }

  /// 避免列表 build 中同步触发监听者 setState。
  void _notifyAfterBuild() {
    if (_disposed || _notifyScheduled) return;
    _notifyScheduled = true;
    void notify() {
      _notifyScheduled = false;
      if (!_disposed) notifyListeners();
    }

    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => notify());
    } else {
      scheduleMicrotask(notify);
    }
  }

  @override
  void dispose() {
    if (_active) {
      _active = false;
      appSelectionModeCount.value--;
    }
    _disposed = true;
    super.dispose();
  }
}

/// 选择模式底部操作栏：退出、计数、全选与破坏性批量删除。
///
/// 布局固定在列表底部，页面把它放在 Scaffold.bottomNavigationBar 或页面内容
/// 尾部；[hint] 用于补充当前域的交互提示（如长按拖动排序）。
class AppSelectionActionBar extends StatelessWidget {
  const AppSelectionActionBar({
    super.key,
    required this.controller,
    required this.onDelete,
    this.busy = false,
    this.hint,
    this.includeBottomSafeArea = false,
  });

  final AppSelectionController controller;

  /// 点击删除按钮时由页面弹出统一删除确认并执行批量删除。
  final VoidCallback onDelete;

  /// 批量删除进行中：禁用退出、全选与重复点击。
  final bool busy;

  /// 选择模式下的补充提示（如排序手势说明）。
  final String? hint;

  /// 独立路由页面需要自行避让系统底部安全区；嵌在业务壳内时由壳负责。
  final bool includeBottomSafeArea;

  /// 顶部细分割线把批量操作栏与列表内容分开，操作栏只占一条工具行。
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final content = ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final count = controller.count;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hint != null && controller.active)
              Padding(
                padding: const EdgeInsets.only(
                  top: AppDimens.p8,
                  left: AppDimens.p16,
                  right: AppDimens.p16,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    hint!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTokens.label(context),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.p8,
                AppDimens.p4,
                AppDimens.p16,
                AppDimens.p8,
              ),
              child: Row(
                children: [
                  IconButton(
                    tooltip: l.commonExitSelection,
                    onPressed: busy ? null : controller.exit,
                    icon: const Icon(AppIcons.close, size: AppDimens.icon20),
                  ),
                  Expanded(
                    child: Text(
                      l.commonSelectedCount(count),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTokens.body(context).copyWith(
                        color: AppTokens.textPrimary(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: busy || controller.availableIds.isEmpty
                        ? null
                        : controller.toggleSelectAll,
                    child: Text(
                      controller.allSelected
                          ? l.commonDeselectAll
                          : l.commonSelectAll,
                    ),
                  ),
                  const SizedBox(width: AppDimens.p8),
                  AppPrimaryButton(
                    label: l.commonDeleteSelectedCount(count),
                    onPressed: busy || count == 0 ? null : onDelete,
                    busy: busy,
                    destructive: true,
                    fullWidth: false,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
    final bar = Material(
      color: AppTokens.surfaceSheet(context),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: AppTokens.divider(context))),
        ),
        child: content,
      ),
    );
    if (!includeBottomSafeArea) return bar;
    return SafeArea(top: false, child: bar);
  }
}

/// 列表行首的紧凑复选框：与行内图标同一触达尺寸，不撑高列表行。
class AppSelectableCheckbox extends StatelessWidget {
  const AppSelectableCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String? semanticLabel;

  /// 关闭 Checkbox 默认 48 触达区，点击热区由整行承担。
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: AppDimens.icon28,
    child: Checkbox(
      value: value,
      onChanged: (next) => onChanged(next ?? false),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
      semanticLabel: semanticLabel,
    ),
  );
}
