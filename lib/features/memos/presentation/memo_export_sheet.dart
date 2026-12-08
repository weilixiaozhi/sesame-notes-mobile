import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/logging/logger_service.dart';
import '../../../data/models/memo.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_empty.dart';
import '../../../shared/widgets/app_primary_button.dart';
import '../../../shared/widgets/app_radio_tile.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/toast.dart';
import '../../../theme/colors.dart';
import '../../../theme/dimens.dart';
import '../../../theme/typography.dart';
import '../application/memo_document_actions.dart';
import '../application/memo_providers.dart';

/// 导出格式显示名：扩展名固定，图片使用当前语言名称。
String memoExportFormatLabel(MemoDocumentFormat format, AppLocalizations l) =>
    switch (format) {
      MemoDocumentFormat.pdf => 'PDF',
      MemoDocumentFormat.docx => 'Word',
      MemoDocumentFormat.md => 'Markdown',
      MemoDocumentFormat.png => l.memoPng,
    };

/// 账号密码导出选择：未手动改动时默认全选本内全部记录。
Set<String> memoCredentialExportSelection(
  Iterable<MemoEntry> entries,
  Set<String>? selection,
) => {
  for (final entry in entries)
    if (selection?.contains(entry.id) ?? true) entry.id,
};

/// 打开单篇备忘录的导出弹层：选择格式后导出当前这篇并交付分享。
Future<void> showMemoExportSheet(
  BuildContext context, {
  required MemoEntry entry,
}) => showAppSheet<void>(
  context: context,
  child: _MemoExportSheet(entry: entry),
);

/// 打开当前账号密码本的导出弹层：默认勾选本内全部记录后批量导出。
Future<void> showCredentialExportSheet(BuildContext context) =>
    showAppSheet<void>(context: context, child: const _CredentialExportSheet());

/// 导出格式单选：单篇与账号密码导出共用同一组格式和 Markdown 说明。
class _MemoExportFormatList extends StatelessWidget {
  const _MemoExportFormatList({
    required this.selected,
    required this.onChanged,
  });

  final MemoDocumentFormat selected;

  /// 导出进行中传入空值，格式与选择一起锁定。
  final ValueChanged<MemoDocumentFormat>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final format in MemoDocumentFormat.values)
          AppRadioTile(
            title: memoExportFormatLabel(format, l),
            selected: format == selected,
            onTap: onChanged == null ? null : () => onChanged!(format),
          ),
        // Markdown 是单文件格式，图片只保留占位；导出前明确告知用户。
        if (selected == MemoDocumentFormat.md)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimens.p16,
              AppDimens.p4,
              AppDimens.p16,
              AppDimens.p8,
            ),
            child: Text(
              l.memoMarkdownNoImages,
              style: AppTextTokens.label(context),
            ),
          ),
      ],
    );
  }
}

/// 一次导出任务：捕获固定快照后生成、复核并交付分享，结束时回收临时文件。
class _MemoExportTask {
  _MemoExportTask(this._ref, {required this.untitled, required this.origin});

  final WidgetRef _ref;

  /// 无标题笔记的占位名称由页面文案决定。
  final String untitled;

  /// 分享锚点使用弹层自身的渲染区域，平板弹窗据此定位。
  final Rect? origin;

  MemoDocumentJob? _job;
  bool _cancelled = false;

  /// 取消结果会传递给生成任务，长文导出在下一个复核点结束。
  bool get cancelled => _cancelled;

  void cancel() {
    _cancelled = true;
    _job?.cancelled = true;
  }

  /// 执行捕获、生成、复核与分享；失败与取消向上抛出，由弹层决定提示。
  Future<ShareResult> run(Future<MemoDocumentJob> Function() capture) async {
    final actions = _ref.read(memoDocumentActionsProvider);
    try {
      final job = await capture();
      _job = job;
      if (_cancelled) throw StateError('MEMO_EXPORT_CANCELLED');
      final file = await actions.generate(job, untitled: untitled);
      await actions.validate(job);
      if (_cancelled) throw StateError('MEMO_EXPORT_CANCELLED');
      return await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)], sharePositionOrigin: origin),
      );
    } finally {
      final job = _job;
      _job = null;
      await job?.dispose();
    }
  }
}

/// 两个导出弹层共用格式、忙碌状态、错误文案与可取消的导出任务。
abstract class _MemoExportFlowState<T extends ConsumerStatefulWidget>
    extends ConsumerState<T> {
  MemoDocumentFormat format = MemoDocumentFormat.pdf;
  bool busy = false;
  String? error;
  _MemoExportTask? _task;

  /// 弹层被关闭时停止生成，任务在结束时自行回收临时文件。
  @override
  void dispose() {
    _task?.cancel();
    super.dispose();
  }

  /// 分享锚点取弹层自身的渲染区域，无法取得时退回系统默认位置。
  Rect? get shareOrigin {
    final box = context.findRenderObject();
    return box is RenderBox && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
  }

  /// 执行一次导出：交付成功或用户取消后关闭弹层，失败保留弹层供重试。
  Future<void> runExport(Future<MemoDocumentJob> Function() capture) async {
    if (busy) return;
    final l = AppLocalizations.of(context);
    final task = _MemoExportTask(
      ref,
      untitled: l.memoUntitled,
      origin: shareOrigin,
    );
    _task = task;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final result = await task.run(capture);
      if (!mounted) return;
      if (result.status == ShareResultStatus.unavailable) {
        setState(() => error = l.memoExportFailed);
        return;
      }
      showToast(
        context,
        result.status == ShareResultStatus.success
            ? l.memoExportReady
            : l.memoExportCancelled,
      );
      _closeSheet();
    } catch (failure, stackTrace) {
      logger.warning(
        'MemoExport',
        '导出任务未完成: ${failure.runtimeType}',
        stackTrace,
      );
      if (!mounted) return;
      if (task.cancelled) {
        showToast(context, l.memoExportCancelled);
        _closeSheet();
      } else {
        setState(() {
          error = failure is MemoImageTooLarge
              ? l.memoPngTooLarge
              : l.memoExportFailed;
        });
      }
    } finally {
      if (_task == task) _task = null;
      if (mounted) setState(() => busy = false);
    }
  }

  /// 取消进行中的生成；完成回调按取消处理。
  void cancelExport() => _task?.cancel();

  /// 只关闭当前弹层，避免分享或取消结束后误关下层页面。
  void _closeSheet() {
    if (mounted && ModalRoute.of(context)?.isCurrent == true) {
      Navigator.of(context).pop();
    }
  }

  /// 弹层底部操作：错误提示、导出主操作与忙碌时的取消入口。
  Widget buildFooter(AppLocalizations l, {required bool enabled}) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (error != null) ...[
        Text(
          error!,
          textAlign: TextAlign.center,
          style: AppTextTokens.body(
            context,
          ).copyWith(color: AppTokens.error(context)),
        ),
        const SizedBox(height: AppDimens.p8),
      ],
      AppPrimaryButton(
        label: l.memoExport,
        busy: busy,
        onPressed: busy || !enabled ? null : () => onExport(),
      ),
      if (busy)
        TextButton(onPressed: cancelExport, child: Text(l.commonCancel)),
    ],
  );

  /// 子类提供本次导出的捕获入口，弹层只负责状态与提示。
  Future<void> onExport();
}

/// 单篇备忘录导出：入口固定当前这篇，只在这里选择格式。
class _MemoExportSheet extends ConsumerStatefulWidget {
  const _MemoExportSheet({required this.entry});

  final MemoEntry entry;

  @override
  ConsumerState<_MemoExportSheet> createState() => _MemoExportSheetState();
}

class _MemoExportSheetState extends _MemoExportFlowState<_MemoExportSheet> {
  /// 导出当前这篇所属本子，详情页从日历等其他入口打开时也不跟随当前本。
  @override
  Future<void> onExport() => runExport(
    () => ref
        .read(memoDocumentActionsProvider)
        .capture(widget.entry.id, format, bookId: widget.entry.memoBookId),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AppSheet(
      title: l.memoSelectFormat,
      footer: buildFooter(l, enabled: true),
      child: _MemoExportFormatList(
        selected: format,
        onChanged: busy
            ? null
            : (value) => setState(() {
                format = value;
                error = null;
              }),
      ),
    );
  }
}

/// 当前账号密码本的批量导出：默认全选，可逐条调整后生成分享。
class _CredentialExportSheet extends ConsumerStatefulWidget {
  const _CredentialExportSheet();

  @override
  ConsumerState<_CredentialExportSheet> createState() =>
      _CredentialExportSheetState();
}

class _CredentialExportSheetState
    extends _MemoExportFlowState<_CredentialExportSheet> {
  /// 手动调整后的选择集合；空值表示沿用默认全选。
  Set<String>? _selection;

  /// 勾选变化基于本内全部记录重算，列表刷新不会丢失已调整的选择。
  void _toggle(String id, bool checked, List<MemoEntry> entries) {
    final next = memoCredentialExportSelection(entries, _selection);
    if (checked) {
      next.add(id);
    } else {
      next.remove(id);
    }
    setState(() => _selection = next);
  }

  /// 导出前重新读取当前本与完整记录集，避免弹层打开后目录变化。
  @override
  Future<void> onExport() async {
    final book = ref.read(currentCredentialBookProvider).value;
    if (book == null) return;
    final entries =
        ref.read(memoExportEntriesProvider(book.id)).value ??
        const <MemoEntry>[];
    if (!book.isComplete || book.isStale) return;
    final selected = memoCredentialExportSelection(entries, _selection);
    if (selected.isEmpty) return;
    final l = AppLocalizations.of(context);
    await runExport(
      () => ref
          .read(memoDocumentActionsProvider)
          .captureCredentials(
            book.id,
            selected,
            format,
            countLabel: l.memoEntryCount(selected.length),
          ),
    );
  }

  /// 加载、无本、下载中、空本与失败共用同一弹层，只有可用记录能导出。
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final bookState = ref.watch(currentCredentialBookProvider);
    ref.listen(currentCredentialBookProvider, (previous, next) {
      if (next.hasError) {
        logger.error('MemoExport', '读取账号密码本失败', next.error, next.stackTrace);
      }
    });
    final book = bookState.value;
    final bookReady =
        book != null &&
        book.isComplete &&
        !book.isStale &&
        !bookState.isLoading &&
        !bookState.hasError;
    final entriesState = bookReady
        ? ref.watch(memoExportEntriesProvider(book.id))
        : null;
    final entries = bookReady
        ? entriesState?.value ?? const <MemoEntry>[]
        : const <MemoEntry>[];
    final selected = memoCredentialExportSelection(entries, _selection);
    final canExport =
        bookReady &&
        entriesState?.hasValue == true &&
        entries.isNotEmpty &&
        selected.isNotEmpty;
    return AppSheet(
      title: l.memoExport,
      footer: buildFooter(l, enabled: canExport),
      child: _content(l, bookState, book, entriesState, entries, selected),
    );
  }

  /// 目录与记录状态决定内容区，错误状态提供与页面一致的重试入口。
  Widget _content(
    AppLocalizations l,
    AsyncValue<MemoBook?> bookState,
    MemoBook? book,
    AsyncValue<List<MemoEntry>>? entriesState,
    List<MemoEntry> entries,
    Set<String> selected,
  ) {
    if (bookState.hasError) {
      return AppLoadError(
        message: l.memoLoadFailed,
        onRetry: () => ref.invalidate(memoBooksProvider),
      );
    }
    if (book == null) return AppEmpty(text: l.memoNoBooks);
    if (!book.isComplete || book.isStale) {
      return Text(l.memoDownloadRequired, style: AppTextTokens.body(context));
    }
    if (entriesState == null ||
        entriesState.isLoading && !entriesState.hasValue) {
      return const Center(child: CircularProgressIndicator());
    }
    if (entriesState.hasError) {
      return AppLoadError(
        message: l.memoLoadFailed,
        onRetry: () => ref.invalidate(memoExportEntriesProvider(book.id)),
      );
    }
    if (entries.isEmpty) return AppEmpty(text: l.memoNoEntries);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            TextButton(
              onPressed: busy ? null : () => setState(() => _selection = null),
              child: Text(l.categoryTemplateSelectAll),
            ),
            TextButton(
              onPressed: busy
                  ? null
                  : () => setState(() => _selection = <String>{}),
              child: Text(l.categoryTemplateDeselectAll),
            ),
            const Spacer(),
            Text(
              l.memoSelectedEntries(selected.length),
              style: AppTextTokens.label(
                context,
              ).copyWith(color: AppTokens.textSecondary(context)),
            ),
          ],
        ),
        Flexible(
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              return CheckboxListTile(
                title: Text(entry.title.isEmpty ? l.memoUntitled : entry.title),
                value: selected.contains(entry.id),
                onChanged: busy
                    ? null
                    : (value) => _toggle(entry.id, value == true, entries),
              );
            },
          ),
        ),
        const SizedBox(height: AppDimens.p8),
        Text(
          l.memoSelectFormat,
          style: AppTextTokens.body(
            context,
          ).copyWith(fontWeight: FontWeight.w600),
        ),
        _MemoExportFormatList(
          selected: format,
          onChanged: busy
              ? null
              : (value) => setState(() {
                  format = value;
                  error = null;
                }),
        ),
      ],
    );
  }
}
