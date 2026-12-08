import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/colors.dart';
import '../../../theme/dimens.dart';
import '../../../theme/icons/app_icons.dart';
import '../../../theme/typography.dart';

/// 顶部查找栏：胶囊输入框与独立取消按钮，查找期间替换只读顶栏。
class MemoSearchHeader extends StatelessWidget {
  /// 行高与只读顶栏一致，切换查找时正文不发生纵向位移。
  const MemoSearchHeader({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onCancel,
  });

  /// 输入框与查找状态共用同一份文本控制器，重新打开时清空。
  final TextEditingController controller;

  /// 输入变化交给查找状态机做防抖搜索。
  final ValueChanged<String> onChanged;

  /// 取消关闭浮层并恢复只读界面。
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // 与只读顶栏同一内边距，切换查找时正文不发生纵向位移。
    return SafeArea(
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
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppDimens.memoHeaderButtonSize,
                ),
                child: _MemoSearchField(
                  controller: controller,
                  onChanged: onChanged,
                ),
              ),
            ),
            const SizedBox(width: AppDimens.p8),
            TextButton(
              onPressed: onCancel,
              style: TextButton.styleFrom(
                minimumSize: const Size(0, AppDimens.memoHeaderButtonSize),
                padding: const EdgeInsets.symmetric(horizontal: AppDimens.p12),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(l.commonCancel, style: AppTextTokens.title(context)),
            ),
          ],
        ),
      ),
    );
  }
}

/// 搜索输入胶囊：放大镜图标、提示文案与自动聚焦的输入框。
class _MemoSearchField extends StatelessWidget {
  const _MemoSearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final radius = BorderRadius.circular(AppDimens.radius20);
    final textStyle = AppTextTokens.input(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTokens.surface(context),
        borderRadius: radius,
        border: Border.fromBorderSide(AppTokens.cardBorder(context)),
        boxShadow: AppTokens.cardShadow(context),
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            const SizedBox(width: AppDimens.p12),
            Icon(
              AppIcons.search,
              size: AppDimens.icon18,
              color: AppTokens.iconSecondary(context),
            ),
            const SizedBox(width: AppDimens.p8),
            Expanded(
              child: TextField(
                controller: controller,
                autofocus: true,
                onChanged: onChanged,
                textInputAction: TextInputAction.search,
                style: textStyle,
                decoration: InputDecoration(
                  isDense: true,
                  // 胶囊自带表面与圆角，输入框本身不绘制底纹和边框。
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  hintText: l.memoSearchHint,
                  hintStyle: textStyle.copyWith(
                    color: AppTokens.textTertiary(context),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppDimens.p12),
          ],
        ),
      ),
    );
  }
}

/// 底部匹配面板：上一条、命中计数、下一条，查找期间替换底部编辑胶囊。
class MemoSearchMatchBar extends StatelessWidget {
  /// 无命中时 [onPrevious] 与 [onNext] 传 null，左右按钮禁用。
  const MemoSearchMatchBar({
    super.key,
    required this.counter,
    required this.onPrevious,
    required this.onNext,
  });

  /// 命中计数文案，未输入或无命中时为 `0/0`。
  final String counter;

  /// 上一条 / 下一条跳转，无命中时禁用。
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final radius = BorderRadius.circular(AppDimens.radius28);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.p16,
          AppDimens.p8,
          AppDimens.p16,
          AppDimens.p16,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppTokens.surface(context),
            borderRadius: radius,
            border: Border.fromBorderSide(AppTokens.cardBorder(context)),
            boxShadow: AppTokens.cardShadow(context),
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppDimens.memoBottomCapsuleHeight,
              ),
              child: Row(
                children: [
                  const SizedBox(width: AppDimens.p8),
                  _MemoSearchNavButton(
                    icon: AppIcons.chevronLeft,
                    tooltip: l.memoSearchPrevious,
                    onPressed: onPrevious,
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        counter,
                        maxLines: 1,
                        style: AppTextTokens.title(context),
                      ),
                    ),
                  ),
                  _MemoSearchNavButton(
                    icon: AppIcons.chevronRight,
                    tooltip: l.memoSearchNext,
                    onPressed: onNext,
                  ),
                  const SizedBox(width: AppDimens.p8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 匹配面板的左右跳转按钮：圆形底与 40dp 热区，禁用时图标变浅。
class _MemoSearchNavButton extends StatelessWidget {
  const _MemoSearchNavButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppTokens.surfaceSecondary(context),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: AppDimens.memoHeaderButtonSize,
            height: AppDimens.memoHeaderButtonSize,
            child: Icon(
              icon,
              size: AppDimens.icon20,
              color: enabled
                  ? AppTokens.textPrimary(context)
                  : AppTokens.textDisabled(context),
            ),
          ),
        ),
      ),
    );
  }
}
