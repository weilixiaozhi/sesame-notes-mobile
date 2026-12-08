import 'package:sesame_notes/providers/product_analytics_providers.dart';
import 'package:sesame_notes/domain/analytics/product_analytics_actions.dart';
import 'package:sesame_notes/features/memos/application/memo_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sesame_notes/data/models/memo.dart';
import 'package:sesame_notes/data/models/private_book.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/shared/widgets/app_delete_confirm.dart';
import 'package:sesame_notes/shared/widgets/toast.dart';
import 'package:sesame_notes/core/logging/logger_service.dart';

/// 删除确认与列表展示共用同一标题口径：卡片取标题，普通笔记取正文首行。
String memoEntryDisplayTitle(MemoEntry entry, AppLocalizations l10n) {
  if (entry.isCard) {
    final title = entry.title.trim();
    return title.isEmpty ? l10n.memoUntitled : title;
  }
  final lines = entry.previewText?.trim().split('\n');
  final firstLine = lines == null || lines.isEmpty ? '' : lines.first.trim();
  if (firstLine.isNotEmpty) return firstLine;
  final title = entry.title.trim();
  return title.isEmpty ? l10n.memoUntitled : title;
}

/// 批量删除备忘条目。
///
/// 删除前固定本子目标，逐条复用统一删除用例（墓碑、同步删除与目标复核由用例
/// 负责）；成功后按条目的业务类型记录一次删除埋点，失败向上抛出由弹窗展示。
Future<void> deleteMemoEntries(
  BuildContext context,
  WidgetRef ref,
  List<MemoEntry> entries, {
  PrivateBookTarget? target,
  required String pageId,
}) async {
  if (entries.isEmpty) return;
  final parentContext = ref
      .read(productAnalyticsControllerProvider)
      .beginFlow();
  try {
    final actions = ref.read(memoActionsProvider);
    final fixed = target ?? await actions.target(entries.first.memoBookId);
    if (!context.mounted) return;
    for (final entry in entries) {
      await actions.deleteEntry(entry, fixed);
    }
    if (!context.mounted) return;
    final analyticsContext = ref
        .read(productAnalyticsControllerProvider)
        .captureContext(parent: parentContext);
    ref
        .read(productAnalyticsControllerProvider)
        .trackAction(
          pageId: pageId,
          action: entries.first.isCard
              ? ProductAction.credentialsDeleted
              : ProductAction.memosNoteDeleted,
          context: analyticsContext,
        );
  } catch (error, stackTrace) {
    logger.error('MemoActions', '删除内容失败', error.runtimeType, stackTrace);
    rethrow;
  }
}

/// 单条删除确认：列表与详情入口共用统一删除弹窗。
Future<bool> confirmMemoEntryDeletion(
  BuildContext context,
  WidgetRef ref,
  MemoEntry entry, {
  PrivateBookTarget? target,
  required String pageId,
}) async {
  final l10n = AppLocalizations.of(context);
  try {
    final fixed =
        target ?? await ref.read(memoActionsProvider).target(entry.memoBookId);
    if (!context.mounted) return false;
    return await showAppDeleteConfirmation(
      context,
      objectLabel: entry.isCard
          ? l10n.credentialDeleteObject
          : l10n.memoEntryDeleteObject,
      detail: memoEntryDisplayTitle(entry, l10n),
      onConfirm: () => deleteMemoEntries(
        context,
        ref,
        [entry],
        target: fixed,
        pageId: pageId,
      ),
    );
  } catch (error, stackTrace) {
    logger.error('MemoActions', '删除内容失败', error.runtimeType, stackTrace);
    if (context.mounted) showToast(context, l10n.memoUnavailable);
    return false;
  }
}
