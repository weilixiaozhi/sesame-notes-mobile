import 'package:flutter/material.dart';

import '../../../../theme/colors.dart';
import '../../../../theme/dimens.dart';
import '../../../../theme/icons/app_icons.dart';
import '../../../../theme/typography.dart';

/// 备忘录系列弹层的统一标题行：左对齐标题、可选操作位与右上关闭。
///
/// 标题不居中，操作位与关闭按钮固定在右侧，各弹层标题行高度一致。
class MemoSheetHeader extends StatelessWidget {
  /// [actions] 按顺序排在关闭按钮左侧，用于保留与弹层内容相关的快捷操作。
  const MemoSheetHeader({
    super.key,
    required this.title,
    this.actions = const [],
    this.onClose,
  });

  final String title;
  final List<Widget> actions;

  /// 为空时不渲染关闭按钮，由调用方决定弹层的退出方式。
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppDimens.p16,
      AppDimens.p4,
      AppDimens.p8,
      AppDimens.p4,
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTokens.strongTitle(
              context,
            ).copyWith(color: AppTokens.textPrimary(context)),
          ),
        ),
        ...actions,
        if (onClose != null)
          MemoSheetHeaderAction(
            icon: AppIcons.close,
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: onClose,
          ),
      ],
    ),
  );
}

/// 标题行的圆形图标操作：次级底色圆底配 18 图标，热区固定 40。
class MemoSheetHeaderAction extends StatelessWidget {
  /// 只负责图标、提示与回调，圆底尺寸由组件统一维护。
  const MemoSheetHeaderAction({
    super.key,
    required this.icon,
    this.tooltip,
    this.onPressed,
  });

  final IconData icon;
  final String? tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: AppDimens.p4),
    child: IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(
        icon,
        size: AppDimens.icon18,
        color: onPressed == null
            ? AppTokens.textDisabled(context)
            : AppTokens.iconSecondary(context),
      ),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(
        width: AppDimens.memoHeaderButtonSize,
        height: AppDimens.memoHeaderButtonSize,
      ),
      style: IconButton.styleFrom(
        backgroundColor: AppTokens.surfaceSecondary(context),
        foregroundColor: AppTokens.iconSecondary(context),
        shape: const CircleBorder(),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    ),
  );
}
