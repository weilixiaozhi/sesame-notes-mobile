import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_popup_menu.dart';
import '../../../../shared/widgets/primary_header.dart';
import '../../../../theme/dimens.dart';
import '../../../../theme/icons/app_icons.dart';
import 'memo_header_circle_action.dart';
import 'memo_history_buttons.dart';

/// 备忘录详情顶栏。
///
/// 只读态：左侧返回，右侧导出与省略号菜单（查找、删除备忘录），不显示标题。
/// 编辑态：左侧返回，中间撤销/重做，右侧保存，不显示标题。
/// 两种状态的左侧返回都由页面保存草稿后退出当前备忘录；保存只切回只读态。
class MemoDetailHeader extends StatelessWidget {
  /// 编辑态与只读态共用同一行高度，只切换可见的操作。
  const MemoDetailHeader({
    super.key,
    required this.editing,
    required this.controller,
    required this.onBack,
    this.onExport,
    this.onFind,
    this.onDelete,
    this.onSave,
  });

  /// 编辑态渲染撤销/重做与保存，只读态渲染导出与省略号菜单。
  final bool editing;

  /// 撤销/重做绑定当前编辑器实例的同一份撤销历史。
  final QuillController controller;

  /// 返回操作：两种状态都由页面保存草稿后退出当前备忘录。
  final VoidCallback onBack;

  /// 只读态导出当前这篇；没有可导出的条目时为 null，入口隐藏。
  final VoidCallback? onExport;

  /// 只读态省略号菜单的查找与删除入口；都为 null 时不显示菜单。
  final VoidCallback? onFind;
  final VoidCallback? onDelete;

  /// 编辑态保存入口；保存进行中传 null 禁用点击。
  final VoidCallback? onSave;

  /// 省略号菜单项的业务值，菜单回调按值分发到对应操作。
  static const String findValue = 'find';
  static const String deleteValue = 'delete';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    // 顶栏与页面使用同一底色，只读与编辑切换时头部不发生色块跳变。
    final headerBg = Theme.of(context).scaffoldBackgroundColor;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: PrimaryHeader.systemOverlayStyle(context),
      child: Material(
        color: Colors.transparent,
        child: ColoredBox(
          color: headerBg,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.p12,
                AppDimens.p8,
                AppDimens.p12,
                AppDimens.p8,
              ),
              child: Row(
                children: [
                  MemoHeaderCircleAction(
                    icon: AppIcons.back,
                    tooltip: material.backButtonTooltip,
                    onPressed: onBack,
                  ),
                  Expanded(
                    child: Center(
                      child: editing
                          ? MemoHistoryButtons(controller: controller)
                          : const SizedBox.shrink(),
                    ),
                  ),
                  if (editing)
                    HeaderTextAction(label: l.commonSave, onPressed: onSave)
                  else ...[
                    if (onExport != null) ...[
                      MemoHeaderCircleAction(
                        icon: AppIcons.share,
                        tooltip: l.memoExport,
                        onPressed: onExport,
                      ),
                      const SizedBox(width: AppDimens.p8),
                    ],
                    if (onFind != null || onDelete != null)
                      MemoHeaderCircleSurface(
                        // 圆底裁切菜单触发的点击反馈，避免水波纹超出圆形。
                        child: ClipOval(child: _menu(context)),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 省略号菜单只承载查找与删除，删除按危险项呈现。
  Widget _menu(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AppPopupMenu(
      tooltip: MaterialLocalizations.of(context).showMenuTooltip,
      triggerSize: AppDimens.memoHeaderButtonSize,
      items: [
        if (onFind != null)
          AppMenuItem.action(
            value: findValue,
            label: l.memoSearch,
            icon: AppIcons.search,
          ),
        if (onDelete != null)
          AppMenuItem.action(
            value: deleteValue,
            label: l.memoDeleteNote,
            icon: AppIcons.delete,
            isDanger: true,
          ),
      ],
      onSelected: (value) {
        if (value == findValue) {
          onFind?.call();
        } else if (value == deleteValue) {
          onDelete?.call();
        }
      },
    );
  }
}
