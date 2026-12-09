import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:sesame_notes/core/logging/logger_service.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/theme/colors.dart';
import 'package:sesame_notes/theme/dimens.dart';
import 'package:sesame_notes/theme/icons/app_icons.dart';
import 'package:sesame_notes/theme/typography.dart';

/// 当前处于选择模式的列表数量。
///
/// 业务壳监听该计数隐藏悬浮新增入口，避免浮动按钮遮挡页面底部的批量操作栏；
/// 控制器进入/退出选择时维护计数，页面销毁时释放，不依赖页面额外上报。
final ValueNotifier<int> appSelectionModeCount = ValueNotifier<int>(0);

/// 进行中选择控制器的全局登记表。
///
/// 系统返回手势需要退出所有已挂载页面的选择，控制器进入选择时登记，
/// 退出或销毁时注销，壳层无需逐页维护选择状态。
final Set<AppSelectionController> _activeSelectionControllers =
    <AppSelectionController>{};

/// 退出所有进行中的列表选择，返回是否处理过本次返回手势。
///
/// 业务壳的系统返回回调先调用该入口：存在进行中的选择时退出全部选择并返回
/// true，由壳层消费本次返回；没有进行中的选择时返回 false，调用方继续处理
/// 页面切换或退出确认。
bool exitActiveSelections() {
  if (_activeSelectionControllers.isEmpty) return false;
  // 复制快照后再退出，exit 会同步把控制器移出登记表，避免并发修改。
  for (final controller in _activeSelectionControllers.toList()) {
    try {
      controller.exit();
    } catch (error, stackTrace) {
      logger.error('AppSelection', '退出选择模式失败', error, stackTrace);
    }
  }
  return true;
}

/// 列表多选状态。
///
/// 页面持有一个控制器：列表行读取 [active]/[contains] 渲染复选框并通过
/// [enter]/[toggle] 更新选择，底部 [AppSelectionActionBar] 负责全选、批量操作
/// 和退出。列表数据变化时必须把当前可见 id 交给 [syncAvailable]，
/// 不可见的选中项会被自动清理。进入选择时控制器登记到全局选择表，
/// 系统返回手势可通过 [exitActiveSelections] 一次退出所有页面的选择。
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
      // 登记后系统返回手势可以一次退出所有页面进行中的选择。
      _activeSelectionControllers.add(this);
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
      _activeSelectionControllers.remove(this);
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
      // 页面销毁时注销登记，避免返回手势操作已卸载的选择控制器。
      _activeSelectionControllers.remove(this);
      appSelectionModeCount.value--;
    }
    _disposed = true;
    super.dispose();
  }
}

/// 复选工具行的文字按钮规格：紧凑内边距贴合文案，40 高触达区与退出入口对齐。
///
/// 全选与删除共用该规格，仅前景色不同；禁用态沿用统一的禁用文字色。
ButtonStyle _selectionActionStyle(
  BuildContext context, {
  required TextStyle textStyle,
  required Color foregroundColor,
}) => TextButton.styleFrom(
  foregroundColor: foregroundColor,
  disabledForegroundColor: AppTokens.textDisabled(context),
  padding: const EdgeInsets.symmetric(horizontal: AppDimens.p8),
  minimumSize: const Size(0, AppDimens.p40),
  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  textStyle: textStyle,
);

/// 选择模式底部操作栏：退出、计数、业务操作、全选与破坏性批量删除。
///
/// 布局固定在列表底部，页面把它放在 Scaffold.bottomNavigationBar 或页面内容
/// 尾部；[hint] 用于补充当前域的交互提示（如长按拖动排序），[actions] 放业务
/// 附加的批量操作（如导出）。
class AppSelectionActionBar extends StatelessWidget {
  const AppSelectionActionBar({
    super.key,
    required this.controller,
    required this.onDelete,
    this.actions = const <Widget>[],
    this.busy = false,
    this.hint,
    this.includeBottomSafeArea = false,
  });

  final AppSelectionController controller;

  /// 点击删除按钮时由页面弹出统一删除确认并执行批量删除。
  final VoidCallback onDelete;

  /// 业务附加的批量操作（如导出），渲染在“全选/取消全选”与删除入口之间。
  final List<Widget> actions;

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
        // 计数与按钮共用正文字号，整条工具行的文字层级保持一致。
        final textStyle = AppTextTokens.body(
          context,
        ).copyWith(fontWeight: FontWeight.w600);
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
                AppDimens.p4,
                AppDimens.p4,
                AppDimens.p8,
                AppDimens.p4,
              ),
              child: Row(
                children: [
                  IconButton(
                    tooltip: l.commonExitSelection,
                    onPressed: busy ? null : controller.exit,
                    // 退出入口与文字按钮同为 40 高触达区，避免图标按钮撑高工具行。
                    style: IconButton.styleFrom(
                      minimumSize: const Size.square(AppDimens.p40),
                      padding: EdgeInsets.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(AppIcons.close, size: AppDimens.icon20),
                  ),
                  // 计数独占剩余宽度，窄屏或大字号时等比缩小而不挤掉操作按钮。
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: AppDimens.p4),
                      child: SizedBox(
                        height: AppDimens.p40,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            l.commonSelectedCount(count),
                            maxLines: 1,
                            style: textStyle,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // 全选与删除共用同一文字按钮规格，删除使用错误色区分。
                  TextButton(
                    onPressed: busy || controller.availableIds.isEmpty
                        ? null
                        : controller.toggleSelectAll,
                    style: _selectionActionStyle(
                      context,
                      textStyle: textStyle,
                      foregroundColor: AppTokens.textLink(context),
                    ),
                    child: Text(
                      controller.allSelected
                          ? l.commonDeselectAll
                          : l.commonSelectAll,
                    ),
                  ),
                  // 业务附加操作由页面提供，排在“全选”与删除之间。
                  for (final action in actions) action,
                  TextButton(
                    onPressed: busy || count == 0 ? null : onDelete,
                    style: _selectionActionStyle(
                      context,
                      textStyle: textStyle,
                      foregroundColor: AppTokens.error(context),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (busy) ...[
                          SizedBox.square(
                            dimension: AppDimens.icon16,
                            child: CircularProgressIndicator(
                              strokeWidth: AppDimens.progressStrokeWidth,
                              color: AppTokens.textSecondary(context),
                            ),
                          ),
                          const SizedBox(width: AppDimens.p4),
                        ],
                        Text(l.commonDeleteSelectedCount(count)),
                      ],
                    ),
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
