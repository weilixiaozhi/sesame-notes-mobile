import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sesame_notes/core/logging/logger_service.dart';
import 'package:sesame_notes/features/auth/application/account_switch_coordinator.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/shared/providers/unavailable_account_books_provider.dart';
import 'package:sesame_notes/shared/widgets/app_dialog.dart';
import 'package:sesame_notes/shared/widgets/app_primary_button.dart';
import 'package:sesame_notes/shared/widgets/app_radio_tile.dart';
import 'package:sesame_notes/shared/widgets/book_overview_card.dart';
import 'package:sesame_notes/shared/widgets/toast.dart';
import 'package:sesame_notes/theme/dimens.dart';

/// 已退出账号的云端本只读展示：置灰、不可选中，避免误以为还能打开。
class UnavailableAccountBookTiles extends ConsumerWidget {
  const UnavailableAccountBookTiles({super.key, required this.domain});

  final UnavailableBookDomain domain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final books =
        ref.watch(unavailableAccountBooksProvider).value?.forDomain(domain) ??
        const <UnavailableCloudBook>[];
    if (books.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        for (final book in books)
          Opacity(
            opacity: 0.55,
            child: AppRadioTile(
              title: book.name,
              selected: false,
              // 无账号归属的云端本不可打开，也不参与当前本选择。
              onTap: null,
              subtitle: Text(
                book.accountLabel == null
                    ? l10n.unavailableCloudBooksSubtitle
                    : '${book.accountLabel} · '
                          '${l10n.unavailableCloudBooksSubtitle}',
              ),
            ),
          ),
      ],
    );
  }
}

/// 四业务域共用的清理入口：一次清除设备上全部已退出账号域。
class UnavailableAccountCleanupButton extends ConsumerStatefulWidget {
  const UnavailableAccountCleanupButton({super.key});

  @override
  ConsumerState<UnavailableAccountCleanupButton> createState() =>
      _UnavailableAccountCleanupButtonState();
}

class _UnavailableAccountCleanupButtonState
    extends ConsumerState<UnavailableAccountCleanupButton> {
  bool _busy = false;

  /// 清理前二次确认；失败只提示，不改变当前本机选择。
  Future<void> _confirmAndClear() async {
    final books = ref.read(unavailableAccountBooksProvider).value;
    if (_busy || books == null || books.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await AppDialog.confirm(
      context,
      title: l10n.unavailableCloudBooksCleanupTitle,
      message: l10n.unavailableCloudBooksCleanupMessage,
      okLabel: l10n.unavailableCloudBooksCleanup,
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(accountSwitchCoordinatorProvider)
          .clearUnavailableAccountDomains();
      if (mounted) {
        showToast(context, l10n.unavailableCloudBooksCleanupDone);
      }
    } catch (error, stackTrace) {
      logger.error('UnavailableBooks', '清理已退出账号数据失败', error, stackTrace);
      if (mounted) {
        showToast(context, l10n.unavailableCloudBooksCleanupFailed);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final books = ref.watch(unavailableAccountBooksProvider).value;
    if (books == null || books.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return AppSecondaryButton(
      label: '${l10n.unavailableCloudBooksCleanup} (${books.total})',
      onPressed: _busy ? null : _confirmAndClear,
    );
  }
}

/// 本子目录里的一节：标题 + 置灰的本子 + 清理按钮；无残留时整体不占位。
class UnavailableAccountBooksSection extends ConsumerWidget {
  const UnavailableAccountBooksSection({super.key, required this.domain});

  final UnavailableBookDomain domain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final books = ref.watch(unavailableAccountBooksProvider).value;
    if (books == null || books.forDomain(domain).isEmpty) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppDimens.p16),
        BookSectionTitle(title: l10n.unavailableCloudBooksTitle),
        UnavailableAccountBookTiles(domain: domain),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.p16,
            AppDimens.p8,
            AppDimens.p16,
            AppDimens.p8,
          ),
          child: const UnavailableAccountCleanupButton(),
        ),
      ],
    );
  }
}
