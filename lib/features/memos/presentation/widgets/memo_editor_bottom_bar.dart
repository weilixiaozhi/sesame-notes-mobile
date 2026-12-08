import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../theme/colors.dart';
import '../../../../theme/dimens.dart';
import '../../../../theme/icons/app_icons.dart';
import '../../../../theme/typography.dart';

/// 只读态底部：居中悬浮胶囊，只提供进入编辑的入口。
class MemoReadOnlyBottomBar extends StatelessWidget {
  /// 编辑入口在保存进行中传 null 禁用。
  const MemoReadOnlyBottomBar({super.key, this.onEdit});

  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.p16,
          AppDimens.p8,
          AppDimens.p16,
          AppDimens.p16,
        ),
        child: Center(
          child: _MemoCapsule(
            child: _MemoCapsuleEntry(
              icon: AppIcons.edit,
              label: l.memoEdit,
              onTap: onEdit,
              padding: const EdgeInsets.symmetric(horizontal: AppDimens.p16),
            ),
          ),
        ),
      ),
    );
  }
}

/// 编辑态底部：单行胶囊，格式、插入图片、添加三个等分一级入口。
///
/// 剪切图片后额外提供“粘贴图片”入口，插入完成后入口自动消失。
class MemoEditingBottomBar extends StatelessWidget {
  /// 一级入口全部打开二级弹层，正文内容不在底栏编辑。
  const MemoEditingBottomBar({
    super.key,
    required this.onFormat,
    required this.onInsertImage,
    required this.onAdd,
    this.onPasteImage,
  });

  final VoidCallback onFormat;
  final VoidCallback onInsertImage;
  final VoidCallback onAdd;

  /// 有被剪切的图片时提供，默认态为 null 时不渲染该入口。
  final VoidCallback? onPasteImage;

  /// 点击底栏不应收起键盘，外层用 TextFieldTapRegion 包裹。
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.p16,
          AppDimens.p8,
          AppDimens.p16,
          AppDimens.p8,
        ),
        child: _MemoCapsule(
          child: Row(
            children: [
              Expanded(
                child: _MemoCapsuleEntry(
                  icon: AppIcons.format,
                  label: l.memoFormatPanelTitle,
                  onTap: onFormat,
                ),
              ),
              Expanded(
                child: _MemoCapsuleEntry(
                  icon: AppIcons.image,
                  label: l.memoInsertImage,
                  onTap: onInsertImage,
                ),
              ),
              if (onPasteImage != null)
                Expanded(
                  child: _MemoCapsuleEntry(
                    icon: AppIcons.paste,
                    label: l.memoImagePaste,
                    onTap: onPasteImage,
                  ),
                ),
              Expanded(
                child: _MemoCapsuleEntry(
                  icon: AppIcons.add,
                  label: l.commonAdd,
                  onTap: onAdd,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 底部胶囊的统一表面：全圆角、表面色与轻阴影，内容决定实际高度。
class _MemoCapsule extends StatelessWidget {
  const _MemoCapsule({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDimens.radius28);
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
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimens.memoBottomCapsuleHeight,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// 胶囊内的单个操作：图标 + 文字，文字按可用宽度省略。
class _MemoCapsuleEntry extends StatelessWidget {
  const _MemoCapsuleEntry({
    required this.icon,
    required this.label,
    required this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: AppDimens.p8),
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    // 禁用态沿用次要图标与文字色，保持布局不变。
    final enabled = onTap != null;
    final color = enabled
        ? AppTokens.textPrimary(context)
        : AppTokens.textDisabled(context);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppDimens.memoBottomCapsuleHeight,
        ),
        child: Padding(
          padding: padding,
          child: Row(
            // 只读单入口按内容收缩胶囊宽度；编辑态由外层 Expanded 提供等分宽度。
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: AppDimens.icon20, color: color),
              const SizedBox(width: AppDimens.p8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTokens.label(context).copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
