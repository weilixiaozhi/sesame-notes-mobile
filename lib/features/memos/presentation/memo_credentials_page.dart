import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/memo.dart';
import '../../../data/models/private_book.dart';
import '../../../core/logging/logger_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/presentation/minimum_refresh_duration.dart';
import '../../../shared/providers/default_book_actions_provider.dart';
import '../../../shared/providers/sync_providers.dart';
import '../../../shared/widgets/app_delete_confirm.dart';
import '../../../shared/widgets/app_empty.dart';
import '../../../shared/widgets/app_manual_order_list.dart';
import '../../../shared/widgets/app_selection.dart';
import '../../../shared/widgets/primary_header.dart';
import '../../../shared/widgets/toast.dart';
import '../../../theme/colors.dart';
import '../../../theme/dimens.dart';
import '../../../theme/icons/app_icons.dart';
import '../../../theme/typography.dart';
import '../application/memo_providers.dart';
import '../application/memo_actions.dart';
import 'memo_detail_sheet.dart';
import 'memo_entry_actions.dart';
import 'memo_export_sheet.dart';
import 'memo_navigation.dart';
import 'widgets/memo_entry_tile.dart';

/// 账号密码列表按当前账号密码本展示，手动顺序通过长按拖动调整。
class MemoCredentialsPage extends ConsumerStatefulWidget {
  /// 嵌入业务壳时由壳提供标题、当前本和新增入口。
  const MemoCredentialsPage({super.key, this.embedded = false});
  final bool embedded;
  @override
  ConsumerState<MemoCredentialsPage> createState() =>
      _MemoCredentialsPageState();
}

class _MemoCredentialsPageState extends ConsumerState<MemoCredentialsPage> {
  int _limit = 100;

  /// 手动顺序保存中：底部操作栏与下拉刷新暂时禁用。
  bool _ordering = false;

  /// 当前可见卡片与多选状态：底部操作栏、批量删除和拖动排序共用。
  final _selection = AppSelectionController();
  List<MemoEntry> _visibleEntries = const [];

  /// 页面是否处于业务壳可见状态；隐藏时退出批量选择。
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    _selection.addListener(_onSelectionChanged);
    // 进入列表时补正旧版默认账号密码本的名称前缀，不阻塞首帧。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        ref
            .read(defaultBookProvisionerProvider)
            .normalizeLegacyCredentialDefaultNames(
              AppLocalizations.of(context),
            ),
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible == _visible) return;
    _visible = visible;
    if (!visible) _selection.exit();
  }

  @override
  void dispose() {
    _selection
      ..removeListener(_onSelectionChanged)
      ..dispose();
    super.dispose();
  }

  /// 选择状态变化只驱动页面重建，列表行从控制器读取当前选中项。
  void _onSelectionChanged() {
    if (mounted) setState(() {});
  }

  /// 保存拖拽后的卡片顺序；手势期间目标已变化时丢弃旧顺序。
  Future<void> _persistOrder(
    List<MemoEntry> snapshot,
    List<MemoEntry> reordered,
    Object? guard,
  ) async {
    final target = guard;
    if (target is! PrivateBookTarget) return;
    if (ref.read(credentialOrderTargetProvider) != target) return;
    await ref
        .read(memoActionsProvider)
        .reorderEntries(
          target,
          snapshot,
          reordered.map((entry) => entry.id).toList(growable: false),
        );
  }

  /// 顺序保存失败沿用既有错误码文案；成功由仓储流刷新列表。
  void _onOrderError(Object error) {
    logger.error('MemoCredentialsPage', '卡片顺序保存失败', safeErrorSummary(error));
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    showToast(
      context,
      error is StateError && error.message == 'MEMO_ORDER_CHANGED'
          ? l.memoOrderChanged
          : l.memoReorderFailed,
    );
  }

  /// 选择模式底部删除入口：确认一次后批量删除当前选中的卡片。
  Future<void> _confirmDeleteSelected() async {
    final entries = _visibleEntries
        .where((entry) => _selection.contains(entry.id))
        .toList(growable: false);
    if (entries.isEmpty) return;
    final l = AppLocalizations.of(context);
    final deleted = await showAppDeleteConfirmation(
      context,
      objectLabel: l.credentialDeleteObject,
      count: entries.length,
      onConfirm: () =>
          deleteMemoEntries(context, ref, entries, pageId: 'credentials'),
    );
    if (!mounted || !deleted) return;
    _selection.exit();
    showToast(context, l.commonDeletedCount(entries.length));
  }

  /// 下拉只做云端刷新；失败沿用列表页文案，本机已有卡片照常展示。
  Future<void> _refresh() => ensureMinimumRefreshDuration(() async {
    try {
      await ref.read(syncCoordinatorProvider).refreshData();
    } catch (_) {
      if (mounted) {
        showToast(context, AppLocalizations.of(context).memoUnavailable);
      }
    }
  });

  /// 复选态导出：把当前选中的卡片交给导出弹层，导出范围为选中条目。
  Future<void> _exportSelected() async {
    if (_selection.count == 0) return;
    await showCredentialExportSheet(context, entryIds: _selection.selectedIds);
  }

  /// 复选栏导出入口：与栏内全选、删除沿用同一紧凑文字按钮规格。
  Widget _exportAction(AppLocalizations l) => TextButton(
    onPressed: _ordering || _selection.count == 0 ? null : _exportSelected,
    style: TextButton.styleFrom(
      foregroundColor: AppTokens.textLink(context),
      disabledForegroundColor: AppTokens.textDisabled(context),
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.p8),
      minimumSize: const Size(0, AppDimens.p40),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      textStyle: AppTextTokens.body(
        context,
      ).copyWith(fontWeight: FontWeight.w600),
    ),
    child: Text(l.memoExport),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    ref.listen(credentialOrderTargetProvider, (previous, next) {
      if (previous == next) return;
      // 切账号、重登、切本或同步绑定变化都会使原手势与选中项失效。
      _selection.exit();
    });
    // 列表查询绑定当前账号密码本，普通备忘本不会改变这里的内容。
    final book = ref.watch(currentCredentialBookProvider).value;
    final bookId = book?.id;
    return Scaffold(
      backgroundColor: AppTokens.scaffoldBackground(context),
      body: Column(
        children: [
          if (!widget.embedded)
            PrimaryHeader(
              title: book?.name ?? l.memoCredentialsTitle,
              showBack: true,
              actions: [
                HeaderIconAction(
                  icon: AppIcons.share,
                  tooltip: l.memoExport,
                  onPressed: () => showCredentialExportSheet(context),
                ),
                HeaderIconAction(
                  icon: AppIcons.add,
                  tooltip: l.memoNewCard,
                  onPressed: () => openMemoCredentialEditor(context, ref),
                ),
              ],
            ),
          Expanded(
            child: bookId == null
                ? AppEmpty(text: l.memoNoEntries)
                : ref
                      .watch(
                        memoCredentialEntriesProvider((
                          bookId: bookId,
                          limit: _limit,
                        )),
                      )
                      .when(
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (_, _) => AppLoadError(
                          message: l.memoLoadFailed,
                          onRetry: () => ref.invalidate(
                            memoCredentialEntriesProvider((
                              bookId: bookId,
                              limit: _limit,
                            )),
                          ),
                        ),
                        data: (entries) {
                          _visibleEntries = entries;
                          _selection.syncAvailable(
                            entries.map((entry) => entry.id),
                          );
                          final padding = EdgeInsets.fromLTRB(
                            widget.embedded
                                ? AppDimens.domainPageInset
                                : AppDimens.p8,
                            0,
                            widget.embedded
                                ? AppDimens.domainPageInset
                                : AppDimens.p8,
                            widget.embedded
                                ? AppDimens.domainBottomClearance
                                : AppDimens.p16,
                          );
                          if (entries.isEmpty) {
                            return RefreshIndicator(
                              onRefresh: _ordering ? () async {} : _refresh,
                              child: ListView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: padding,
                                children: [AppEmpty(text: l.memoNoEntries)],
                              ),
                            );
                          }
                          return RefreshIndicator(
                            onRefresh: _ordering ? () async {} : _refresh,
                            child: AppManualOrderList<MemoEntry>(
                              entries: entries,
                              idOf: (entry) => entry.id,
                              selection: _selection,
                              padding: padding,
                              captureGuard: () =>
                                  ref.read(credentialOrderTargetProvider),
                              isGuardCurrent: (guard) =>
                                  guard ==
                                  ref.read(credentialOrderTargetProvider),
                              onPersistOrder: _persistOrder,
                              onOrderError: _onOrderError,
                              onSavingChanged: (saving) {
                                if (mounted) setState(() => _ordering = saving);
                              },
                              rowBuilder:
                                  (
                                    context,
                                    entry, {
                                    required selecting,
                                    required selected,
                                    required onSelectionChanged,
                                    required onLongPress,
                                  }) => MemoEntryTile(
                                    entry: entry,
                                    // 账号卡片内容已足够辨识，行尾不再重复日期时间。
                                    showTrailingDate: false,
                                    selectionMode: selecting,
                                    selected: selected,
                                    onSelectionChanged: onSelectionChanged,
                                    onTap: () =>
                                        openMemoEntry(context, ref, entry),
                                    onLongPress: onLongPress,
                                  ),
                              footer: entries.length >= _limit
                                  ? TextButton(
                                      onPressed: _ordering
                                          ? null
                                          : () => setState(() => _limit += 100),
                                      child: Text(l.memoMore),
                                    )
                                  : null,
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      bottomNavigationBar: _selection.active
          ? AppSelectionActionBar(
              controller: _selection,
              onDelete: _confirmDeleteSelected,
              // 导出入口只在复选态出现，导出范围跟随当前选中项。
              actions: [_exportAction(l)],
              busy: _ordering,
              hint: _selection.availableIds.length > 1
                  ? l.memoReorderHint
                  : null,
              includeBottomSafeArea: !widget.embedded,
            )
          : null,
    );
  }
}
