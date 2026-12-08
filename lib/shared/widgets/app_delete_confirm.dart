import 'package:flutter/material.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';

import 'app_dialog.dart';

/// 统一的删除确认弹窗。
///
/// 内容规则固定为：标题按「对象 + 数量」生成，正文按「对象识别 → 业务影响 →
/// 不可撤销」组织，确认按钮固定为破坏性删除。业务只提供实体名、单条识别信息
/// 和域内影响说明，不再各自拼装标题/正文。
Future<bool> showAppDeleteConfirmation(
  BuildContext context, {
  required String objectLabel,
  int count = 1,
  String? detail,
  String? impact,
  required Future<void> Function() onConfirm,
  String? errorMessage,
}) {
  final l = AppLocalizations.of(context);
  final single = count <= 1;
  final title = single
      ? l.commonDeleteTitleSingle(objectLabel)
      : l.commonDeleteTitleBatch(objectLabel, count);
  final trimmedDetail = detail?.trim();
  final message = [
    if (single && trimmedDetail != null && trimmedDetail.isNotEmpty)
      l.commonDeleteDetail(trimmedDetail),
    if (impact != null && impact.isNotEmpty) impact,
    l.commonDeleteIrreversible,
  ].join('\n');
  return AppDialog.confirmAsync(
    context,
    title: title,
    message: message,
    confirmLabel: l.commonDelete,
    destructive: true,
    onConfirm: onConfirm,
    errorMessage: (_) => errorMessage ?? l.commonDeleteFailed,
  );
}
