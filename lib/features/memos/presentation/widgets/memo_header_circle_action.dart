import 'package:flutter/material.dart';

import '../../../../theme/colors.dart';
import '../../../../theme/dimens.dart';

/// 备忘录详情顶栏的圆形底：表面色圆底 + 轻描边与阴影，保持 40 的触达直径。
///
/// 图标操作与省略号菜单共用同一个底，未提供阴影的皮肤只呈现纯色圆底。
class MemoHeaderCircleSurface extends StatelessWidget {
  /// 圆形底内部放置图标按钮或菜单触发入口。
  const MemoHeaderCircleSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: AppDimens.memoHeaderButtonSize,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: AppTokens.surface(context),
        shape: BoxShape.circle,
        border: Border.fromBorderSide(AppTokens.cardBorder(context)),
        boxShadow: AppTokens.cardShadow(context),
      ),
      child: child,
    ),
  );
}

/// 顶栏圆形图标操作；禁用时图标变浅并阻止点击。
class MemoHeaderCircleAction extends StatelessWidget {
  /// 只提供图标、提示与点击回调，圆形底和热区统一由组件维护。
  const MemoHeaderCircleAction({
    super.key,
    required this.icon,
    this.tooltip,
    this.onPressed,
  });

  final IconData icon;
  final String? tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => MemoHeaderCircleSurface(
    child: Material(
      type: MaterialType.transparency,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(
          icon,
          size: AppDimens.icon20,
          color: onPressed == null
              ? AppTokens.textDisabled(context)
              : AppTokens.iconPrimary(context),
        ),
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(
          width: AppDimens.memoHeaderButtonSize,
          height: AppDimens.memoHeaderButtonSize,
        ),
        style: IconButton.styleFrom(
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    ),
  );
}
