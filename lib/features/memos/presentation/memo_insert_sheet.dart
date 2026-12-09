import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/colors.dart';
import '../../../theme/dimens.dart';
import '../../../theme/icons/app_icons.dart';
import '../../../theme/typography.dart';
import 'memo_editor_format.dart';
import 'widgets/memo_sheet_header.dart';

/// 「添加」面板占屏幕高度的比例；面板常驻页面底部，高度固定不随内容变化。
const double kMemoInsertPanelHeightFactor = 0.42;

/// 「添加」面板内容区留白，与页面内其它面板保持一致。
const EdgeInsets _contentPadding = EdgeInsets.fromLTRB(
  AppDimens.p16,
  AppDimens.p8,
  AppDimens.p16,
  AppDimens.p16,
);

/// 页内常驻「添加」面板：左对齐标题 + 右上关闭，四列网格只提供现有的块级能力。
///
/// 面板不推路由、不带遮罩；点击能力只写回当前选区，面板保持展开便于连续操作。
class MemoInsertPanel extends StatelessWidget {
  /// 面板只操作当前编辑器的选区，退出动作交给页面维护的面板状态。
  const MemoInsertPanel({
    super.key,
    required this.controller,
    required this.onClose,
  });

  final QuillController controller;

  /// 关闭整个添加面板的入口（标题行关闭图标）。
  final VoidCallback onClose;

  /// 网格列数固定四列，能力数量少于列数时首行按列宽排列。
  static const int _columns = 4;

  /// 待办事项按现有列表能力写在当前行或选区，写入后面板保持展开。
  void _insertChecklist() {
    memoSetList(controller, 'unchecked');
  }

  /// 代码块与标题、列表互斥，再次点击同一项恢复正文。
  void _insertCodeBlock() {
    memoToggleParagraphBlock(controller, Attribute.codeBlock);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      children: [
        MemoSheetHeader(title: l.commonAdd, onClose: onClose),
        Expanded(
          child: Padding(
            padding: _contentPadding,
            child: SingleChildScrollView(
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
                            onTap: _insertChecklist,
                          ),
                        ),
                        SizedBox(
                          width: width,
                          child: _item(
                            context,
                            icon: AppIcons.codeBlock,
                            label: l.memoCodeBlock,
                            onTap: _insertCodeBlock,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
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
