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
import '../../../shared/widgets/app_selection.dart';
import '../../../shared/widgets/primary_header.dart';
import '../../../shared/widgets/toast.dart';
import '../../../theme/colors.dart';
import '../../../theme/dimens.dart';
import '../../../theme/icons/app_icons.dart';
import '../application/memo_providers.dart';
import '../application/memo_actions.dart';
import 'memo_detail_sheet.dart';
import 'memo_entry_actions.dart';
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
  bool _savingOrder = false;
  List<MemoEntry>? _orderDraft;
  List<MemoEntry>? _gestureEntries;
  PrivateBookTarget? _gestureTarget;
  bool _gestureCancelled = false;
  String? _draftBookId;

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

  /// 拖动结束后保存完整手动顺序，期间锁定选择与拖动入口。
  Future<void> _reorder(
    PrivateBookTarget target,
    List<MemoEntry> entries,
    int oldIndex,
    int newIndex,
  ) async {
    if (_savingOrder) return;
    if (newIndex == oldIndex) return;
    try {
      if (ref.read(credentialOrderTargetProvider) != target) return;
      final draft = List<MemoEntry>.of(entries);
      draft.insert(newIndex, draft.removeAt(oldIndex));
      setState(() {
        _savingOrder = true;
        _draftBookId = target.bookId;
        _orderDraft = draft;
      });
      final actions = ref.read(memoActionsProvider);
      await actions.reorderCredentials(
        target,
        entries,
        draft.map((entry) => entry.id).toList(),
      );
    } catch (error, stackTrace) {
      logger.error(
        'MemoCredentialsPage',
        '卡片顺序保存失败',
        safeErrorSummary(error),
        stackTrace,
      );
      if (mounted && ref.read(credentialOrderTargetProvider) == target) {
        final l = AppLocalizations.of(context);
        showToast(
          context,
          error is StateError && error.message == 'MEMO_ORDER_CHANGED'
              ? l.memoOrderChanged
              : l.memoReorderFailed,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _savingOrder = false;
          _orderDraft = null;
          _draftBookId = null;
        });
      }
    }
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

  /// 选择模式内的卡片：单击切换选中，长按由拖动监听器接管排序。
  Widget _card(BuildContext context, MemoEntry entry) => MemoEntryTile(
    entry: entry,
    selectionMode: _selection.active,
    selected: _selection.contains(entry.id),
    onSelectionChanged: () => _selection.toggle(entry.id),
    onTap: () => openMemoEntry(context, ref, entry),
    onLongPress: () => _selection.enter(entry.id),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final displayedTarget = ref.watch(credentialOrderTargetProvider);
    ref.listen(credentialOrderTargetProvider, (previous, next) {
      if (previous == next) return;
      // 切账号、重登、切本或同步绑定变化都会使原手势与选中项失效。
      if (_gestureTarget != null) _gestureCancelled = true;
      _gestureEntries = null;
      _gestureTarget = null;
      _selection.exit();
      setState(() {
        _orderDraft = null;
        _draftBookId = null;
      });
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
                          final rows = _draftBookId == bookId
                              ? _orderDraft ?? entries
                              : entries;
                          _visibleEntries = entries;
                          _selection.syncAvailable(
                            rows.map((entry) => entry.id),
                          );
                          return RefreshIndicator(
                            onRefresh: _savingOrder ? () async {} : _refresh,
                            child: ReorderableListView.builder(
                              buildDefaultDragHandles: false,
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: EdgeInsets.fromLTRB(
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
                              ),
                              header: entries.isEmpty
                                  ? AppEmpty(text: l.memoNoEntries)
                                  : null,
                              onReorderStart: (_) {
                                _gestureCancelled = false;
                                _gestureEntries = List.of(entries);
                                _gestureTarget = displayedTarget;
                              },
                              onReorderItem: (oldIndex, newIndex) {
                                if (_gestureCancelled) {
                                  _gestureCancelled = false;
                                  return;
                                }
                                // 无拖动手势的辅助功能重排使用当前渲染快照。
                                final snapshot = _gestureEntries ?? entries;
                                final target =
                                    _gestureTarget ?? displayedTarget;
                                _gestureEntries = null;
                                _gestureTarget = null;
                                if (target == null) return;
                                unawaited(
                                  _reorder(
                                    target,
                                    snapshot,
                                    oldIndex,
                                    newIndex,
                                  ),
                                );
                              },
                              itemCount: rows.length,
                              itemBuilder: (context, index) {
                                final entry = rows[index];
                                final selecting = _selection.active;
                                // 选择模式在行尾提供排序把手，长按把手才进入拖动排序。
                                return Row(
                                  key: ValueKey(entry.id),
                                  children: [
                                    Expanded(child: _card(context, entry)),
                                    if (selecting && rows.length > 1)
                                      SizedBox(
                                        width: kMinInteractiveDimension,
                                        height: kMinInteractiveDimension,
                                        child:
                                            ReorderableDelayedDragStartListener(
                                              index: index,
                                              enabled: !_savingOrder,
                                              child: Tooltip(
                                                message: l.memoReorder,
                                                child: const Center(
                                                  child: Icon(
                                                    AppIcons.dragHandle,
                                                    size: AppDimens.icon20,
                                                  ),
                                                ),
                                              ),
                                            ),
                                      ),
                                  ],
                                );
                              },
                              footer: entries.length >= _limit
                                  ? TextButton(
                                      onPressed: _savingOrder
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
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_savingOrder) const LinearProgressIndicator(),
                AppSelectionActionBar(
                  controller: _selection,
                  onDelete: _confirmDeleteSelected,
                  busy: _savingOrder,
                  hint: _selection.availableIds.length > 1
                      ? l.memoReorderHint
                      : null,
                  includeBottomSafeArea: !widget.embedded,
                ),
              ],
            )
          : null,
    );
  }
}
