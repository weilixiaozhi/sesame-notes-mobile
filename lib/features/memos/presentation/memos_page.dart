import 'memo_export_tools.dart';
import 'package:sesame_notes/core/logging/logger_service.dart';

import 'package:sesame_notes/features/memos/application/memo_actions.dart';
import 'package:sesame_notes/features/memos/presentation/memo_entry_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/presentation/minimum_refresh_duration.dart';

import '../../../shared/widgets/app_pull_to_refresh.dart';

import '../../../shared/widgets/toast.dart';

import 'package:sesame_notes/infrastructure/api/api_client_provider.dart';
import '../../../data/models/memo.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/providers/account_state_provider.dart';
import '../../../shared/providers/sync_providers.dart';

import '../../../shared/widgets/app_delete_confirm.dart';
import '../../../shared/widgets/app_empty.dart';

import '../../../shared/widgets/app_manual_order_list.dart';
import '../../../shared/widgets/app_selection.dart';
import '../../../shared/widgets/app_status_banner.dart';

import '../../../theme/colors.dart';
import '../../../theme/dimens.dart';
import '../../../theme/icons/app_icons.dart';

import '../application/memo_providers.dart';

import 'memo_detail_sheet.dart';
import 'widgets/memo_entry_tile.dart';

enum MemoPageKind { home, tools }

/// 首页和工具页共用当前本入口与摘要查询。
class MemosPage extends ConsumerStatefulWidget {
  final MemoPageKind kind;
  const MemosPage({super.key, required this.kind});
  @override
  ConsumerState<MemosPage> createState() => _MemosPageState();
}

class _MemosPageState extends ConsumerState<MemosPage> {
  int _limit = 100;
  bool _retrying = false;
  bool get _tools => widget.kind == MemoPageKind.tools;

  /// 手动顺序保存中：底部操作栏与分页入口暂时禁用。
  bool _ordering = false;

  /// 当前可见条目与多选状态：底部操作栏和列表行共用同一份数据。
  final _selection = AppSelectionController();
  List<MemoEntry> _visibleEntries = const [];

  /// 页面是否处于业务壳可见状态；隐藏时退出批量选择。
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    _selection.addListener(_onSelectionChanged);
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

  /// 刷新结果只属于发起时的账号与会话，同账号重新登录也会使旧结果失效。
  bool _isRefreshCurrent(String? account, int generation) =>
      mounted &&
      ref.read(currentAccountIdProvider) == account &&
      ref.read(authIdentityGenerationProvider) == generation;

  /// 选择模式底部删除入口：确认一次后批量删除当前选中的条目。
  Future<void> _confirmDeleteSelected() async {
    final entries = _visibleEntries
        .where((entry) => _selection.contains(entry.id))
        .toList(growable: false);
    if (entries.isEmpty) return;
    final l = AppLocalizations.of(context);
    final deleted = await showAppDeleteConfirmation(
      context,
      objectLabel: l.memoEntryDeleteObject,
      count: entries.length,
      onConfirm: () =>
          deleteMemoEntries(context, ref, entries, pageId: 'memos'),
    );
    if (!mounted || !deleted) return;
    _selection.exit();
    showToast(context, l.commonDeletedCount(entries.length));
  }

  /// 云目录和本地快照复用同一刷新路径，身份变化后不反馈旧会话结果。
  Future<String?> _refresh() async {
    final l = AppLocalizations.of(context);
    final book = ref.read(currentMemoBookProvider).value;
    final account = ref.read(currentAccountIdProvider);
    final generation = ref.read(authIdentityGenerationProvider);
    final isCloud = account != null && (book?.isCloud ?? true);
    var outcome = DataRefreshOutcome.localOnly;
    try {
      if (isCloud) {
        outcome = DataRefreshOutcome.failed;
        final sync = ref.read(syncCoordinatorProvider);
        final result = await sync.refreshData();
        outcome = result.refreshOutcome;
        if (outcome == DataRefreshOutcome.failed) {
          logger.warning('MemosHome', '云端备忘刷新未完成，继续读取本地快照', result.error);
        }
      }
    } catch (error, stackTrace) {
      logger.error('MemosHome', '云端备忘刷新失败，继续读取本地快照', error, stackTrace);
    }
    if (!_isRefreshCurrent(account, generation)) return null;
    try {
      await ref
          .read(memoActionsProvider)
          .refreshLocalSnapshot(
            accountId: account,
            bookId: book?.id,
            limit: _limit,
          );
      if (!_isRefreshCurrent(account, generation)) return null;
      if (ref.read(memoBooksProvider).hasError) {
        ref.invalidate(memoBooksProvider);
      }
      return switch (outcome) {
        DataRefreshOutcome.localOnly => l.memoPullLocalSuccess,
        DataRefreshOutcome.cloudSynced => l.memoPullCloudSuccess,
        DataRefreshOutcome.failed => l.memoPullCloudFailedButLocalOk,
      };
    } catch (error, stackTrace) {
      logger.error('MemosHome', '刷新备忘本地快照失败', error, stackTrace);
      if (!_isRefreshCurrent(account, generation)) return null;
      return outcome == DataRefreshOutcome.localOnly
          ? l.memoPullLocalFailed
          : l.memoPullCloudFailed;
    }
  }

  /// 错误按钮执行真实刷新，再重建失效查询，并显示与下拉刷新一致的结果。
  Future<void> _retryRefresh({VoidCallback? invalidateAfterRefresh}) async {
    if (_retrying) return;
    final account = ref.read(currentAccountIdProvider);
    final generation = ref.read(authIdentityGenerationProvider);
    setState(() => _retrying = true);
    try {
      final message = await _refresh();
      if (!mounted ||
          !_isRefreshCurrent(account, generation) ||
          message == null) {
        return;
      }
      invalidateAfterRefresh?.call();
      showToast(context, message);
    } catch (error, stackTrace) {
      logger.error('MemosHome', '重试备忘目录失败', error, stackTrace);
      if (mounted && _isRefreshCurrent(account, generation)) {
        showToast(context, AppLocalizations.of(context).memoLoadFailed);
      }
    } finally {
      if (mounted) setState(() => _retrying = false);
    }
  }

  /// 保存拖拽后的普通备忘顺序；手势期间切本时丢弃旧顺序。
  Future<void> _persistOrder(
    List<MemoEntry> snapshot,
    List<MemoEntry> reordered,
    Object? guard,
  ) async {
    final bookId = guard;
    if (bookId is! String) return;
    if (ref.read(currentMemoBookIdProvider).value != bookId) return;
    final actions = ref.read(memoActionsProvider);
    final target = await actions.target(bookId);
    if (ref.read(currentMemoBookIdProvider).value != bookId) return;
    await actions.reorderEntries(
      target,
      snapshot,
      reordered.map((entry) => entry.id).toList(growable: false),
    );
  }

  /// 顺序保存失败沿用既有错误码文案；成功由仓储流刷新列表。
  void _onOrderError(Object error) {
    logger.error('MemosHome', '备忘顺序保存失败', safeErrorSummary(error));
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    showToast(
      context,
      error is StateError && error.message == 'MEMO_ORDER_CHANGED'
          ? l.memoOrderChanged
          : l.memoReorderFailed,
    );
  }

  /// 顺序保存期间的占位刷新：不发起请求也不展示结果。
  Future<String?> _skipRefresh() async => null;

  /// 摘要卡片统一承接详情打开、长按进入选择与选择态切换。
  Widget _entryTile(
    BuildContext context,
    MemoEntry entry, {
    required bool selecting,
    required bool selected,
    required VoidCallback onSelectionChanged,
    required VoidCallback onLongPress,
  }) => MemoEntryTile(
    entry: entry,
    selectionMode: selecting,
    selected: selected,
    onSelectionChanged: onSelectionChanged,
    onTap: () => openMemoEntry(context, ref, entry),
    onLongPress: onLongPress,
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (_tools) {
      return MemoExportTools(
        onRefresh: () => ensureMinimumRefreshDuration(_refresh),
      );
    }
    // 切换本子后旧选中项不属于新列表，直接退出选择模式。
    ref.listen(currentMemoBookIdProvider, (previous, next) {
      if (previous == next) return;
      _selection.exit();
    });
    final book = ref.watch(currentMemoBookProvider);
    final content = book.when(
      skipLoadingOnReload: true,
      loading: () => _scrollableContent(const [
        Padding(
          padding: EdgeInsets.all(AppDimens.p20),
          child: Center(child: CircularProgressIndicator()),
        ),
      ]),
      error: (_, _) => _scrollableContent([
        AppLoadError(onRetry: () => _retryRefresh(), message: l.memoLoadFailed),
      ]),
      data: (book) => _content(book),
    );
    return Scaffold(
      backgroundColor: AppTokens.scaffoldBackground(context),
      body: Column(
        children: [
          Expanded(
            child: AppPullToRefresh(
              key: ValueKey(ref.watch(currentMemoBookIdProvider).value),
              refreshingText: l.memoHomeSyncing,
              // 顺序保存期间忽略下拉刷新，避免列表数据在写回顺序时被替换。
              onRefresh: _ordering ? _skipRefresh : _refresh,
              child: content,
            ),
          ),
        ],
      ),
      bottomNavigationBar: _selection.active
          ? AppSelectionActionBar(
              controller: _selection,
              onDelete: _confirmDeleteSelected,
              busy: _ordering,
              hint: _selection.availableIds.length > 1
                  ? l.memoReorderHint
                  : null,
            )
          : null,
    );
  }

  /// 普通备忘只展示当前普通本的数据状态与内容。
  Widget _content(MemoBook? book) {
    final l = AppLocalizations.of(context);
    final bookId = book?.id ?? '';
    final query = (bookId: bookId, date: null, limit: _limit);
    final entries = book == null
        ? const AsyncData<List<MemoEntry>>([])
        : ref.watch(memoEntriesProvider(query));
    if (book == null ||
        (book.isComplete &&
            !book.isStale &&
            entries.hasValue &&
            entries.value!.isEmpty)) {
      return _scrollableContent([
        AppEmpty(text: l.memoHomeEmpty),
      ], bookId: bookId);
    }
    if (!book.isComplete || book.isStale) {
      return _scrollableContent([
        AppStatusBanner(
          icon: AppIcons.download,
          message: l.memoDownloadRequired,
        ),
      ], bookId: bookId);
    }
    return entries.when(
      skipLoadingOnReload: true,
      loading: () => _scrollableContent(const [], bookId: bookId),
      error: (_, _) => _scrollableContent([
        AppLoadError(
          message: l.memoLoadFailed,
          onRetry: () => _retryRefresh(
            invalidateAfterRefresh: () =>
                ref.invalidate(memoEntriesProvider(query)),
          ),
        ),
      ], bookId: bookId),
      data: (values) => _entriesList(values, query),
    );
  }

  /// 备忘条目直接按仓储返回的手动顺序平铺展示，进入选择模式后可拖动排序。
  Widget _entriesList(List<MemoEntry> entries, MemoListQuery query) {
    final l = AppLocalizations.of(context);
    try {
      _visibleEntries = entries;
      _selection.syncAvailable(entries.map((entry) => entry.id));
      if (entries.isEmpty) {
        return _scrollableContent([
          AppEmpty(text: l.memoNoEntries),
        ], bookId: query.bookId);
      }
      return AppManualOrderList<MemoEntry>(
        entries: entries,
        idOf: (entry) => entry.id,
        selection: _selection,
        padding: const EdgeInsets.fromLTRB(
          AppDimens.domainPageInset,
          AppDimens.p8,
          AppDimens.domainPageInset,
          AppDimens.domainBottomClearance,
        ),
        captureGuard: () => ref.read(currentMemoBookIdProvider).value,
        isGuardCurrent: (guard) =>
            guard == ref.read(currentMemoBookIdProvider).value,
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
            }) => _entryTile(
              context,
              entry,
              selecting: selecting,
              selected: selected,
              onSelectionChanged: onSelectionChanged,
              onLongPress: onLongPress,
            ),
        footer: entries.length >= query.limit
            ? TextButton(
                onPressed: _ordering
                    ? null
                    : () => setState(() => _limit += 100),
                child: Text(l.memoMore),
              )
            : null,
      );
    } catch (error, stackTrace) {
      logger.error('MemosHome', '整理备忘列表失败', error, stackTrace);
      return _scrollableContent([
        AppLoadError(
          message: l.memoLoadFailed,
          onRetry: () => ref.invalidate(memoEntriesProvider(query)),
        ),
      ], bookId: query.bookId);
    }
  }

  /// 正常、空本、加载和失败状态共用列表骨架，保留刷新和重试。
  Widget _scrollableContent(List<Widget> children, {String bookId = ''}) =>
      _scrollableList(
        bookId: bookId,
        itemCount: children.length,
        itemBuilder: (context, index) => children[index],
      );

  /// 重试进度占用独立首行，数据行继续按可见位置延迟构建。
  Widget _scrollableList({
    required String bookId,
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
  }) => ListView.builder(
    key: PageStorageKey('memo-${widget.kind}-$bookId'),
    physics: AppPullToRefresh.physics,
    padding: const EdgeInsets.fromLTRB(
      AppDimens.domainPageInset,
      AppDimens.p8,
      AppDimens.domainPageInset,
      AppDimens.domainBottomClearance,
    ),
    itemCount: itemCount + (_retrying ? 1 : 0),
    itemBuilder: (context, index) {
      if (_retrying && index == 0) return const LinearProgressIndicator();
      return itemBuilder(context, index - (_retrying ? 1 : 0));
    },
  );
}
