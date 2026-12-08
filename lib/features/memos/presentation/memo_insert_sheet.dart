import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../theme/colors.dart';
import '../../../theme/dimens.dart';
import '../../../theme/icons/app_icons.dart';
import '../../../theme/typography.dart';
import 'memo_editor_format.dart';
import 'widgets/memo_sheet_header.dart';

/// 「添加」弹层占屏幕高度的比例，与参考截图保持同一高度。
const double kMemoInsertSheetHeightFactor = 0.42;

/// 弹出「添加」弹层；点击能力后立即写入正文并关闭弹层。
Future<void> showMemoInsertSheet(
  BuildContext context, {
  required QuillController controller,
}) async {
  await showAppSheet<void>(
    context: context,
    heightFactor: kMemoInsertSheetHeightFactor,
    child: MemoInsertSheet(controller: controller),
  );
}

/// 「添加」弹层：左对齐标题 + 右上关闭，四列网格只提供现有的块级能力。
class MemoInsertSheet extends StatelessWidget {
  /// 弹层只操作当前编辑器的选区，不负责页面状态切换。
  const MemoInsertSheet({super.key, required this.controller});

  final QuillController controller;

  /// 网格列数固定四列，能力数量少于列数时首行按列宽排列。
  static const int _columns = 4;

  /// 待办事项按现有列表能力写在当前行或选区。
  void _insertChecklist(BuildContext context) {
    memoSetList(controller, 'unchecked');
    Navigator.of(context).pop();
  }

  /// 代码块与标题、列表互斥，重复点击恢复正文。
  void _insertCodeBlock(BuildContext context) {
    memoToggleParagraphBlock(controller, Attribute.codeBlock);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AppSheet(
      header: MemoSheetHeader(
        title: l.commonAdd,
        onClose: () => Navigator.of(context).pop(),
      ),
      // 弹层高度固定为截图比例，不随能力数量收缩。
      fillHeight: true,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(top: AppDimens.p8),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // 四列等宽，间距固定；网格占满整行宽度，能力从左往右排列。
              final width =
                  (constraints.maxWidth - (_columns - 1) * AppDimens.p12) /
                  _columns;
              return SizedBox(
                width: constraints.maxWidth,
                child: Wrap(
                  spacing: AppDimens.p12,
                  runSpacing: AppDimens.p16,
                  children: [
                    SizedBox(
                      width: width,
                      child: _item(
                        context,
                        icon: AppIcons.checklist,
                        label: l.memoInsertChecklist,
                        onTap: () => _insertChecklist(context),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: _item(
                        context,
                        icon: AppIcons.codeBlock,
                        label: l.memoCodeBlock,
                        onTap: () => _insertCodeBlock(context),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// 单个能力：圆角图标容器配下方居中标签，标签随系统字号增高。
  Widget _item(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) => InkWell(
    borderRadius: BorderRadius.circular(AppDimens.radius12),
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.p4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: AppDimens.memoInsertIconSize,
            height: AppDimens.memoInsertIconSize,
            decoration: BoxDecoration(
              color: AppTokens.surfaceSecondary(context),
              borderRadius: BorderRadius.circular(AppDimens.radius12),
            ),
            child: Icon(
              icon,
              size: AppDimens.icon20,
              color: AppTokens.iconPrimary(context),
            ),
          ),
          const SizedBox(height: AppDimens.p8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextTokens.label(context),
          ),
        ],
      ),
    ),
  );
}
