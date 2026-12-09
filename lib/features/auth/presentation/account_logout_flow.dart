import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sesame_notes/core/logging/logger_service.dart';
import 'package:sesame_notes/features/auth/application/account_logout_actions.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/shared/widgets/app_dialog.dart';
import 'package:sesame_notes/shared/widgets/toast.dart';

/// 展示登出确认并执行完整退出流程。
///
/// 未同步的云端修改与未保存的编辑内容会随退出丢弃，确认文案必须提前告知；
/// 取消或失败均返回 `false`。
Future<bool> confirmAccountLogout(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  // 所有确认与异步读取固定在打开流程时的身份代次，令牌刷新不影响此代次。
  final session = ref.read(accountLogoutActionsProvider).start();
  try {
    final confirmed = await AppDialog.confirm(
      context,
      title: l10n.profileLogoutConfirmTitle,
      message: '${l10n.profileLogoutConfirmMessage}\n${l10n.profileLogoutHint}',
      okLabel: l10n.profileLogout,
    );
    if (confirmed != true || !context.mounted) return false;
    return await session.logout();
  } catch (error, stackTrace) {
    logger.error('AccountLogoutFlow', '退出账号失败', error, stackTrace);
    if (context.mounted) showToast(context, l10n.commonOperationFailed);
    return false;
  }
}
