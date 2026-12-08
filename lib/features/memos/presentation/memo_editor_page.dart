import 'package:sesame_notes/providers/product_analytics_providers.dart';
import 'package:sesame_notes/domain/analytics/product_analytics_actions.dart';
import 'package:sesame_notes/domain/analytics/product_analytics_context.dart';
import 'package:sesame_notes/shared/presentation/analytics/product_analytics_page_state.dart';
import 'package:sesame_notes/features/memos/application/memo_actions.dart';
import 'package:sesame_notes/shared/providers/memo_editor_session_provider.dart';
import 'package:sesame_notes/data/models/private_book.dart';
import 'package:sesame_notes/utils/text_validation.dart';
import 'package:sesame_notes/core/logging/logger_service.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_quill/quill_delta.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sesame_notes/infrastructure/api/api_client_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';
import '../../../data/models/memo.dart';
import '../../../data/models/memo_delta.dart';
import '../../../data/models/memo_fields.dart';
import '../../../data/repositories/local/memo_media_repository.dart';
import '../../../data/services/memo_media_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/providers/account_state_provider.dart';
import '../../../shared/providers/memo_media_providers.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/app_primary_button.dart';
import '../../../shared/widgets/app_form_section.dart';
import '../../../shared/widgets/app_empty.dart';
import '../../../shared/widgets/toast.dart';
import '../../../theme/dimens.dart';
import '../../../theme/colors.dart';
import '../../../theme/icons/app_icons.dart';
import '../../../theme/typography.dart';
import '../application/memo_draft.dart';
import '../application/memo_providers.dart';
import 'memo_editor_document.dart';
import 'memo_editor_format.dart';
import 'memo_editor_input_mode.dart';
import 'memo_editor_styles.dart';
import 'memo_editor_surface.dart';
import 'memo_entry_actions.dart';
import 'memo_export_sheet.dart';
import 'memo_image_embed.dart';
import 'memo_insert_sheet.dart';
import 'memo_search_controller.dart';
import 'memo_search_overlay.dart';
import 'widgets/memo_detail_header.dart';
import 'widgets/memo_editor_bottom_bar.dart';

/// 页面固定一个本子与 UUID；路由返回与后台保存共用同一个 flush。
class MemoEditorPage extends ConsumerStatefulWidget {
  final ProductAnalyticsContext? analyticsContext;
  final MemoBook book;
  final PrivateBookTarget target;
  final String entryId;
  final MemoEntry? entry;
  const MemoEditorPage({
    super.key,
    this.analyticsContext,
    required this.book,
    required this.target,
    required this.entryId,
    this.entry,
  });
  @override
  ConsumerState<MemoEditorPage> createState() => _MemoEditorPageState();
}

/// 卡片编辑器里的一行可增删字段；名称与取值各占一个输入框。
class _CardFieldRow {
  /// 稳定字段标识；从云端旧数据还原时可以为空，新增字段一律生成 UUID。
  final String? id;
  final label = TextEditingController();
  final value = TextEditingController();
  _CardFieldRow({this.id, String label = '', String value = ''}) {
    this.label.text = label;
    this.value.text = value;
  }
  void dispose() {
    label.dispose();
    value.dispose();
  }
}

/// 图片弹层的操作类型；比例值只在 resize 时携带。
enum _MemoImageAction { resize, save, cut, delete }

class _MemoEditorPageState extends ConsumerState<MemoEditorPage>
    with WidgetsBindingObserver {
  final _title = TextEditingController();
  final _fields = <_CardFieldRow>[];
  bool _fieldsReady = false;
  final _editorScrollState = MemoEditorScrollState();
  final _editorViewport = GlobalKey();
  late final QuillController _quill;
  late final MemoDraft _draft;
  late final MemoMediaService _media;

  /// 被剪切、等待移动到新光标位置的图片引用。
  String? _pendingImageValue;
  late final Set<Future<bool> Function()> _leaveGuards;
  StreamSubscription<DocChange>? _changes;
  bool _busy = false;
  bool _leave = false;
  bool _newCard = false;
  bool _creationRecorded = false;
  bool _explicitSaving = false;
  bool _saveFailed = false;

  /// 编辑态键盘与弹层状态；决定用户收起键盘时是否退出编辑。
  final _inputMode = MemoEditorInputMode();

  /// 弹层关闭后请求正文重新聚焦的通道。
  final _focusRequest = MemoEditorFocusRequest();

  /// 查找跳转时请求正文滚动到命中的通道。
  final _searchReveal = MemoEditorRevealRequest();

  /// 只读态的正文查找状态；浮层打开期间顶栏与底部胶囊换成查找 UI。
  late final MemoSearchController _search;

  /// 最近一次保存成功的条目快照；新建笔记退出编辑后仍可导出与删除。
  MemoEntry? _savedEntry;

  /// 条目已删除后不再写回草稿，避免自动保存把已删内容重新建出来。
  bool _deleted = false;

  /// 退出编辑与保存可能被返回手势和键盘隐藏同时触发，同一时刻只执行一次。
  bool _exiting = false;
  late final ProductAnalyticsContext _analyticsContext;
  late final ProductAnalyticsPageState _analyticsPages;
  String? _analyticsRouteKey;
  final _analyticsPageOwner = Object();
  late ProductAnalyticsContext _lastEditContext;
  ProductAnalyticsContext? _explicitSaveContext;
  late bool _readOnly;
  late final DateTime _createdAt;
  bool get _card => widget.book.type == 'credentials';
  bool get _identityValid =>
      ref.read(currentAccountIdProvider) == widget.target.accountId &&
      ref.read(authSessionProvider.notifier).identityGeneration ==
          widget.target.generation;
  String get _draftKey => memoDraftKey(widget.target.accountId, widget.entryId);

  /// 编辑器实际可操作模式决定页面名称，保存后的正文属于详情访问。
  String get _analyticsPageId => _card
      ? 'credentials.editor'
      : _readOnly
      ? 'memos.detail'
      : 'memos.editor';

  @override
  void initState() {
    super.initState();
    _analyticsPages = ref.read(productAnalyticsPageStateProvider);
    _analyticsContext =
        widget.analyticsContext ??
        ref.read(productAnalyticsControllerProvider).captureContext();
    _lastEditContext = _analyticsContext;
    WidgetsBinding.instance.addObserver(this);
    final protected = ref.read(memoProtectedDraftsProvider)[_draftKey];
    final entry = protected ?? widget.entry;
    _readOnly = !_card && entry != null && protected == null;
    _inputMode.setEditing(!_readOnly);
    _createdAt = entry?.createdAt ?? DateTime.now().toUtc();
    _newCard = entry == null;
    _title.text = entry?.title ?? '';
    _title.addListener(_changed);
    for (final field in entry?.fields ?? const <MemoField>[]) {
      _addRow(
        _CardFieldRow(id: field.id, label: field.label, value: field.value),
      );
    }
    _quill = MemoEditorController(
      readOnly: _readOnly,
      document: MemoEditorDocument.fromJson(
        _card || entry?.bodyJson == null
            ? [
                {
                  'insert': '\n',
                  'attributes': {'header': 1},
                },
              ]
            : (entry!.body as Map)['ops'] as List,
      ),
      onEditError: _showEditError,
      selection: const TextSelection.collapsed(offset: 0),
      // 固定依赖版本已验证此开关，外部粘贴只保留文字，避免引入未支持嵌入；
      // 空白笔记的一次性粘贴改按粘贴内容自身的格式铺开。
      config: QuillControllerConfig(
        // ignore: experimental_member_use
        clipboardConfig: QuillClipboardConfig(
          // ignore: experimental_member_use
          enableExternalRichPaste: false,
          // ignore: experimental_member_use
          onClipboardPaste: _pasteIntoBlankNote,
        ),
      ),
    );
    _search = MemoSearchController(
      editor: _quill,
      onReveal: _searchReveal.reveal,
    )..addListener(_searchChanged);
    _media = ref.read(memoMediaServiceProvider);
    unawaited(_media.prepareEntry(widget.entryId, entry?.bodyJson));
    final repository = ref.read(memoActionsProvider);
    _draft = MemoDraft(
      automatic: !_card,
      save: (entry) async {
        final analyticsContext = _explicitSaveContext ?? _lastEditContext;
        final explicitSave = _explicitSaving;
        final completed = ref
            .read(productAnalyticsControllerProvider)
            .captureCompletion(
              pageId: _card ? 'credentials.editor' : 'memos.editor',
              context: analyticsContext,
            );
        await repository.saveEntry(entry, widget.target);
        // 正文已经持久化，随后回收不再被引用的图片，失败不影响保存结果。
        unawaited(
          _media.cleanupAfterSave(widget.entryId, entry.bodyJson ?? ''),
        );
        // 自动保存与显式保存共用持久化边界，新建只统计首个成功写入。
        final created = widget.entry == null && !_creationRecorded;
        if (!created && !explicitSave) return;
        if (created) {
          _creationRecorded = true;
        }
        completed(
          _card
              ? created
                    ? ProductAction.credentialsCreated
                    : ProductAction.credentialsSaved
              : created
              ? ProductAction.memosNoteCreated
              : ProductAction.memosNoteSaved,
        );
      },
      onSnapshot: (value) => ref.read(memoProtectedDraftsProvider.notifier).set(
        {...ref.read(memoProtectedDraftsProvider), _draftKey: value},
      ),
    );
    _draft.addListener(_saveChanged);
    _leaveGuards = ref.read(memoEditorLeaveGuardsProvider)..add(_prepareLeave);
    _changes = _quill.document.changes.listen((_) {
      _restoreBlankTitle();
      _changed();
    });
    if (protected != null) _draft.edit(protected);
    ref.listenManual(authSessionProvider, (_, _) {
      if (!_identityValid && _draft.dirty) _draft.value;
    });
  }

  /// 将路由实例与实际页面模式绑定，保护草稿也按真实可编辑状态采集。
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    try {
      _analyticsRouteKey ??= GoRouterState.of(context).pageKey.value;
      _publishAnalyticsPage();
    } catch (error, stackTrace) {
      logger.error(
        'ProductAnalytics',
        '页面统计暂不可用，备忘录功能不受影响',
        error.runtimeType,
        stackTrace,
      );
    }
    // 新建卡片默认给出常用字段；已保存的卡片与草稿按自身字段还原。
    if (_fieldsReady || !_card || !_newCard) return;
    _fieldsReady = true;
    final l = AppLocalizations.of(context);
    for (final label in [
      l.memoAccount,
      l.memoPassword,
      l.memoPhone,
      l.memoEmail,
    ]) {
      _addRow(_CardFieldRow(id: const Uuid().v4(), label: label));
    }
  }

  /// 查看与编辑切换通过同一监听链路计数，动作来源与页面访问保持一致。
  void _publishAnalyticsPage() {
    final routeKey = _analyticsRouteKey;
    if (routeKey != null) {
      _analyticsPages.show(
        routeKey,
        _analyticsPageId,
        owner: _analyticsPageOwner,
      );
    }
  }

  /// 字段行的监听与插入集中一处，新增与还原共用同一份注册顺序。
  void _addRow(_CardFieldRow row) {
    _fields.add(row);
    row.label.addListener(_changed);
    row.value.addListener(_changed);
  }

  void _addField() {
    if (_fields.length >= memoFieldLimit) return;
    setState(() {
      _addRow(
        _CardFieldRow(
          id: const Uuid().v4(),
          label: AppLocalizations.of(context).memoNewField,
        ),
      );
    });
    _changed();
  }

  void _removeField(int index) {
    if (index < 0 || index >= _fields.length) return;
    final row = _fields[index];
    setState(() => _fields.removeAt(index));
    _changed();
    // 等本帧重建卸载输入框后再释放控制器，避免使用已释放的控制器。
    WidgetsBinding.instance.addPostFrameCallback((_) => row.dispose());
  }

  /// 正文由编辑器自行监听，只在保存失败状态变化时刷新页面外壳。
  void _saveChanged() {
    try {
      final failed = _draft.state == MemoSaveState.failed;
      if (mounted && failed != _saveFailed) {
        setState(() => _saveFailed = failed);
      }
      if (!_draft.dirty) {
        final drafts = {...ref.read(memoProtectedDraftsProvider)}
          ..remove(_draftKey);
        ref.read(memoProtectedDraftsProvider.notifier).set(drafts);
      }
    } catch (error, stackTrace) {
      logger.error(
        'MemoEditor',
        '更新备忘保存状态失败',
        safeErrorSummary(error),
        stackTrace,
      );
      _showEditError();
    }
  }

  /// 编辑中的输入持续刷新草稿；删除后的输入不再写回。
  void _changed() {
    if (_deleted || !_identityValid || _readOnly) return;
    _lastEditContext = ref
        .read(productAnalyticsControllerProvider)
        .captureContext(parent: _analyticsContext);
    _draft.editLazy(_captureSnapshot);
  }

  /// 新建笔记留下的空白正文：整篇只有一行，且除默认标题外没有其它行格式。
  bool get _blankNote {
    if (_card || _quill.document.length != 1) return false;
    final attributes = _quill.document.toDelta().first.attributes;
    return attributes == null ||
        (attributes.length == 1 &&
            attributes.containsKey(Attribute.header.key));
  }

  /// 编辑异常时保留页面并提示重试，技术诊断由文档层记录。
  void _showEditError() {
    if (mounted && _identityValid) {
      showToast(context, AppLocalizations.of(context).commonOperationFailed);
    }
  }

  /// 空笔记一次性粘贴：正文按粘贴内容自身的格式铺开。
  Future<bool> _pasteIntoBlankNote() async {
    if (!mounted || _readOnly || !_identityValid) return true;
    if (!_blankNote) return false;
    try {
      final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
      // 剪贴板返回时页面、会话或编辑状态可能已变化；消费此次操作，
      // 防止编辑器继续执行缺少身份检查的默认粘贴。
      if (!mounted || _readOnly || !_identityValid) return true;
      if (text == null || text.isEmpty) return true;
      final blank = _blankNote;
      final selection = _quill.selection;
      if (!selection.isValid) return true;
      // 等待期间已有输入时按当前选区插入，只有仍为空白的正文才整段铺开。
      final start = blank ? 0 : selection.start;
      final length = blank ? 0 : selection.end - selection.start;
      final rich =
          text == _quill.pastePlainText &&
          _quill.pastePlainText.isNotEmpty &&
          _quill.pasteDelta.isNotEmpty;
      // 空白模板中的整段粘贴有明确的正文格式，不作为手写标题拆分。
      final Object content = rich
          ? _quill.pasteDelta
          : blank
          ? (Delta()..insert(text))
          : text;
      _quill.replaceText(
        start,
        length,
        content,
        TextSelection.collapsed(offset: start + text.length),
      );
      if (blank) {
        // 仅清除空白模板末行的默认标题，保留已有正文及粘贴内容自身的格式。
        _quill.formatText(
          _quill.document.length - 1,
          1,
          Attribute.clone(Attribute.header, null),
        );
      }
      return true;
    } catch (error, stackTrace) {
      logger.error(
        'MemoEditor',
        '读取或粘贴剪贴板失败',
        safeErrorSummary(error),
        stackTrace,
      );
      if (mounted && _identityValid) {
        showToast(context, AppLocalizations.of(context).commonOperationFailed);
      }
      return true;
    }
  }

  /// 正文已引用的图片数量，与服务端一致的单篇上限。
  int get _imageCount => _quill.document
      .toDelta()
      .toJson()
      .where((op) => memoImageIdOf(op) != null)
      .length;

  /// 从相册选择图片：压缩后落库并插入正文，云端本由媒体服务异步上传。
  Future<void> _insertImage() async {
    if (_readOnly || _busy || !_identityValid) return;
    final l = AppLocalizations.of(context);
    if (_imageCount >= memoImageLimit) {
      showToast(context, l.memoImageLimitReached);
      return;
    }
    try {
      // 系统图片选择器同样按遮挡层处理，选择期间键盘收起不退出编辑。
      final picked = await _runOverlay(
        () => ImagePicker().pickImage(
          source: ImageSource.gallery,
          maxWidth: 2048,
          maxHeight: 2048,
          imageQuality: 85,
        ),
      );
      if (picked == null || !mounted) return;
      final bytes = await picked.readAsBytes();
      if (bytes.length > 8 * 1024 * 1024) {
        if (mounted) showToast(context, l.memoImageTooLarge);
        return;
      }
      final normalized = await _normalizeImage(bytes);
      final item = await _media.add(
        entryId: widget.entryId,
        bytes: normalized,
        cloud: widget.book.isCloud,
      );
      if (!mounted || !_identityValid) return;
      _insertImageValue(memoImageValue(item.id, 100));
    } catch (error, stackTrace) {
      logger.error(
        'MemoEditor',
        '插入备忘录图片失败',
        safeErrorSummary(error),
        stackTrace,
      );
      if (mounted && _identityValid) {
        showToast(context, l.memoImageInsertFailed);
      }
    }
  }

  /// 正文只保存可被 PDF/Word 承载的格式：WebP 首次插入时转为 PNG。
  Future<Uint8List> _normalizeImage(Uint8List bytes) async {
    final mime = memoMediaMimeOf(bytes);
    if (mime == null) throw const FormatException('MEMO_MEDIA_FORMAT');
    if (mime != 'image/webp') return bytes;
    final codec = await ui.instantiateImageCodec(bytes);
    try {
      final frame = await codec.getNextFrame();
      try {
        final data = await frame.image.toByteData(
          format: ui.ImageByteFormat.png,
        );
        if (data == null) throw StateError('MEMO_IMAGE_ENCODE_FAILED');
        return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      } finally {
        frame.image.dispose();
      }
    } finally {
      codec.dispose();
    }
  }

  /// 图片独占一段：两侧补换行，保证段落模型与三种文件导出都能稳定排版。
  void _insertImageValue(String value) {
    try {
      final document = _quill.document;
      final text = document.toPlainText();
      final selection = _quill.selection;
      final index = selection.isValid
          ? selection.start.clamp(0, document.length - 1)
          : document.length - 1;
      final length = selection.isValid ? selection.end - selection.start : 0;
      final before = index > 0 ? text.substring(index - 1, index) : '\n';
      final after = index < text.length
          ? text.substring(index, index + 1)
          : '\n';
      final change = Delta();
      if (before != '\n') change.insert('\n');
      change.insert({'memo_image': value});
      if (after != '\n') change.insert('\n');
      _quill.replaceText(
        index,
        length,
        change,
        TextSelection.collapsed(offset: index + change.length),
      );
    } catch (error, stackTrace) {
      logger.error(
        'MemoEditor',
        '写入备忘录图片引用失败',
        safeErrorSummary(error),
        stackTrace,
      );
      _showEditError();
    }
  }

  /// 点击图片后的操作：调整显示比例、保存、剪切到新位置或删除。
  Future<void> _handleImageTap(
    MemoImageRef image,
    Embed node,
    QuillController controller,
  ) async {
    final index = memoImageEmbedIndex(controller.document, node);
    if (index == null) return;
    final l = AppLocalizations.of(context);
    final action = await _runOverlay(
      () => showAppSheet<({_MemoImageAction kind, int? percent})>(
        context: context,
        heightFactor: 0.6,
        child: AppSheet(
          title: l.memoImageActionsTitle,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppDimens.p16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    l.memoImageSize,
                    style: AppTextTokens.label(context),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.p16,
                  vertical: AppDimens.p8,
                ),
                child: Wrap(
                  spacing: AppDimens.p8,
                  children: [
                    for (final percent in const [25, 50, 75, 100])
                      ChoiceChip(
                        label: Text('$percent%'),
                        selected: image.percent == percent,
                        onSelected: (_) => Navigator.pop(context, (
                          kind: _MemoImageAction.resize,
                          percent: percent,
                        )),
                      ),
                  ],
                ),
              ),
              const Divider(height: AppDimens.p16),
              ListTile(
                leading: const Icon(AppIcons.download),
                title: Text(l.memoImageSave),
                onTap: () => Navigator.pop(context, (
                  kind: _MemoImageAction.save,
                  percent: null,
                )),
              ),
              if (!_readOnly)
                ListTile(
                  leading: const Icon(AppIcons.copy),
                  title: Text(l.memoImageCut),
                  onTap: () => Navigator.pop(context, (
                    kind: _MemoImageAction.cut,
                    percent: null,
                  )),
                ),
              if (!_readOnly)
                ListTile(
                  leading: const Icon(AppIcons.delete),
                  title: Text(l.memoImageDelete),
                  onTap: () => Navigator.pop(context, (
                    kind: _MemoImageAction.delete,
                    percent: null,
                  )),
                ),
              const SizedBox(height: AppDimens.p8),
            ],
          ),
        ),
      ),
    );
    if (action == null || !mounted) return;
    switch (action.kind) {
      case _MemoImageAction.resize:
        _replaceImageValue(
          controller,
          index,
          memoImageValue(image.id, action.percent!),
        );
      case _MemoImageAction.save:
        await _saveMemoImage(image.id);
      case _MemoImageAction.cut:
        setState(() => _pendingImageValue = image.value);
        _deleteImageAt(controller, index);
        showToast(context, l.memoImageCutHint);
      case _MemoImageAction.delete:
        _deleteImageAt(controller, index);
    }
  }

  /// 只替换嵌入节点的数据，保留图片在正文中的位置与撤销历史。
  void _replaceImageValue(QuillController controller, int index, String value) {
    controller.replaceText(
      index,
      1,
      BlockEmbed('memo_image', value),
      TextSelection.collapsed(offset: index + 1),
    );
  }

  void _deleteImageAt(QuillController controller, int index) {
    controller.replaceText(
      index,
      1,
      '',
      TextSelection.collapsed(offset: index),
    );
  }

  /// 把图片字节写入临时文件后交由系统分享面板保存或发送。
  Future<void> _saveMemoImage(String mediaId) async {
    final l = AppLocalizations.of(context);
    try {
      final bytes = await _media.bytesOf(mediaId);
      if (bytes == null) {
        if (mounted) showToast(context, l.memoImageUnavailable);
        return;
      }
      final mime = memoMediaMimeOf(bytes);
      if (mime == null) {
        if (mounted) showToast(context, l.memoImageUnavailable);
        return;
      }
      final extension = mime == 'image/png'
          ? 'png'
          : mime == 'image/jpeg'
          ? 'jpg'
          : 'webp';
      final directory = await getTemporaryDirectory();
      final file = File(p.join(directory.path, 'memo_$mediaId.$extension'));
      await file.writeAsBytes(bytes, flush: true);
      if (!mounted) return;
      final box = context.findRenderObject() as RenderBox?;
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: mime)],
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
      try {
        await file.delete();
      } catch (_) {
        // 分享面板可能仍在读取该文件，删除失败留给临时目录自行回收。
      }
    } catch (error, stackTrace) {
      logger.error(
        'MemoEditor',
        '保存备忘录图片失败',
        safeErrorSummary(error),
        stackTrace,
      );
      if (mounted) showToast(context, l.memoImageSaveFailed);
    }
  }

  /// 把剪切暂存的图片插入到当前光标位置。
  void _pastePendingImage() {
    final value = _pendingImageValue;
    if (value == null) return;
    _insertImageValue(value);
    setState(() => _pendingImageValue = null);
  }

  /// 清空正文后恢复新建笔记的默认首行标题，手写首行与新建笔记保持一致。
  void _restoreBlankTitle() {
    if (_readOnly || !_blankNote) return;
    if (_quill.document.toDelta().first.attributes != null) return;
    _quill.formatText(0, 1, Attribute.h1);
  }

  MemoEntry _captureSnapshot() {
    final now = DateTime.now().toUtc();
    return MemoEntry(
      id: widget.entryId,
      memoBookId: widget.book.id,
      bookType: widget.book.type,
      // 普通笔记标题来自正文首行，按字符簇截取避免截断表情。
      title: _card
          ? _title.text
          : _quill.document
                .toPlainText()
                .replaceAll('\uFFFC', '')
                .trimLeft()
                .split('\n')
                .first
                .trim()
                .characters
                .take(20)
                .join(),
      createdAt: _createdAt,
      updatedAt: now,
      bodyJson: _card
          ? encodeMemoFields(_cardFields())
          : jsonEncode({'ops': _quill.document.toDelta().toJson()}),
      orderKey: widget.entry?.orderKey,
    );
  }

  /// 保存时丢弃名称与取值都为空的字段，其余按当前顺序写出并保留稳定 ID。
  List<MemoField> _cardFields() => [
    for (final row in _fields)
      if (row.label.text.trim().isNotEmpty || row.value.text.isNotEmpty)
        MemoField(
          id: row.id,
          label: row.label.text.trim(),
          value: row.value.text,
        ),
  ];

  /// 名称可以留空，但只要填了取值就必须有字段名；整张卡片不能完全为空。
  bool _cardValid() {
    final l = AppLocalizations.of(context);
    if (_fields.any(
      (row) => row.label.text.trim().isEmpty && row.value.text.isNotEmpty,
    )) {
      showToast(context, l.memoFieldNameRequired);
      return false;
    }
    if (!hasVisibleText(_title.text) && _cardFields().isEmpty) {
      showToast(context, l.memoCardEmpty);
      return false;
    }
    return true;
  }

  /// 显式保存记录点击与完成，自动保存不会制造重复的保存按钮行为。
  Future<bool> _save({bool explicit = false}) async {
    if (_deleted || _busy || !_identityValid) return false;
    final analyticsContext = ref
        .read(productAnalyticsControllerProvider)
        .captureContext(parent: _analyticsContext);
    if (explicit) {
      ref
          .read(productAnalyticsControllerProvider)
          .trackAction(
            pageId: _card ? 'credentials.editor' : 'memos.editor',
            action: _card
                ? ProductAction.credentialsSaveClick
                : ProductAction.memosNoteSaveClick,
            context: analyticsContext,
          );
    }
    if (_card && !_cardValid()) return false;
    if (explicit && (!_card || (!_draft.dirty && widget.entry == null))) {
      _changed();
    }
    setState(() => _busy = true);
    _explicitSaving = explicit;
    _explicitSaveContext = explicit ? analyticsContext : null;
    try {
      await _draft.flush();
      // 新建笔记保存后没有路由传入的快照，用本次写入的条目补上导出与删除入口。
      _savedEntry = _draft.value ?? _savedEntry;
      return mounted && _identityValid;
    } catch (error, stackTrace) {
      logger.error('MemoEditor', '保存内容失败，草稿已保留', error.runtimeType, stackTrace);
      if (mounted) {
        final l = AppLocalizations.of(context);
        showToast(
          context,
          error is StateError && error.message == 'MEMO_ORDER_CAPACITY'
              ? l.memoOrderCapacity
              : l.memoSaveFailed,
        );
      }
      return false;
    } finally {
      _explicitSaving = false;
      _explicitSaveContext = null;
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _prepareLeave() async {
    if (_deleted) return true;
    if (_busy) return false;
    if (_identityValid && _draft.dirty) {
      if (_card) {
        _discardCardDraft();
      } else if (!await _save()) {
        return false;
      }
    }
    return true;
  }

  /// 当前笔记的持久化条目：已保存过就用最新快照，否则用路由传入的条目。
  MemoEntry? get _entry => _savedEntry ?? widget.entry;

  /// 退出编辑态：先落盘，成功后才切回只读；失败保留编辑态与草稿。
  ///
  /// [explicit] 为 true 表示用户按了保存按钮，按显式保存记录埋点。
  Future<void> _exitEditing({required bool explicit}) async {
    if (_readOnly || _exiting) return;
    _exiting = true;
    try {
      if (!await _save(explicit: explicit) || !mounted) return;
      _inputMode.setEditing(false);
      FocusScope.of(context).unfocus();
      setState(() {
        _readOnly = true;
        _quill.readOnly = true;
      });
      _publishAnalyticsPage();
    } finally {
      _exiting = false;
    }
  }

  /// 底部「编辑」入口进入编辑态，选区内有光标时沿用原位置。
  void _startEditing() {
    if (!_readOnly || !_identityValid || _busy) return;
    try {
      setState(() {
        _readOnly = false;
        _quill.readOnly = false;
      });
      _inputMode.setEditing(true);
      _publishAnalyticsPage();
    } catch (error, stackTrace) {
      logger.error(
        'MemoEditor',
        '进入备忘录编辑失败',
        safeErrorSummary(error),
        stackTrace,
      );
      _showEditError();
    }
  }

  /// 查看态的点击只负责定位和切换模式，键盘由编辑实例完成布局后唤起。
  bool _beginEditing(
    TapUpDetails details,
    TextPosition Function(Offset) positionForOffset,
  ) {
    if (!_readOnly) return false;
    // 查找浮层打开时点击正文只用于查看，不切换到编辑态。
    if (_search.active) return true;
    if (!_identityValid || _busy) return true;
    try {
      final position = positionForOffset(details.globalPosition);
      final ignoreFocus = _quill.ignoreFocusOnTextChange;
      try {
        // 命中位置来自切换前的正文布局，更新选区时不向只读实例请求键盘。
        _quill.ignoreFocusOnTextChange = true;
        _quill.updateSelection(
          TextSelection.fromPosition(position),
          ChangeSource.local,
        );
      } finally {
        _quill.ignoreFocusOnTextChange = ignoreFocus;
      }
      setState(() {
        _readOnly = false;
        _quill.readOnly = false;
      });
      _inputMode.setEditing(true);
      _publishAnalyticsPage();
    } catch (error, stackTrace) {
      logger.error(
        'MemoEditor',
        '进入备忘录编辑失败',
        safeErrorSummary(error),
        stackTrace,
      );
      _showEditError();
    }
    // 此次点击已消费，避免默认点击链再次选择文字或请求键盘。
    return true;
  }

  void _discardCardDraft() {
    final drafts = {...ref.read(memoProtectedDraftsProvider)}
      ..remove(_draftKey);
    ref.read(memoProtectedDraftsProvider.notifier).set(drafts);
  }

  Future<void> _back() async {
    if (!await _prepareLeave()) return;
    if (mounted) {
      setState(() => _leave = true);
      Navigator.of(context).pop();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 前后台切换只更新键盘判定基线，不据此退出编辑态。
    _inputMode.updateLifecycle(state);
    if (!_card &&
        _identityValid &&
        (state == AppLifecycleState.inactive ||
            state == AppLifecycleState.paused)) {
      unawaited(_draft.flush().catchError((Object _) {}));
    }
  }

  /// 键盘可见性变化是“用户收起键盘”的主要来源；弹层与切后台不参与判定。
  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    if (!mounted || _card || _readOnly) return;
    if (_inputMode.updateKeyboardInset(_keyboardInset())) {
      unawaited(_exitEditing(explicit: false));
    }
  }

  /// 从当前视图读取键盘高度并换算为逻辑像素，避免依赖尚未重建的 MediaQuery。
  double _keyboardInset() {
    try {
      final view = View.of(context);
      return view.viewInsets.bottom / view.devicePixelRatio;
    } catch (error, stackTrace) {
      logger.error(
        'MemoEditor',
        '读取键盘高度失败',
        safeErrorSummary(error),
        stackTrace,
      );
      return 0;
    }
  }

  @override
  void dispose() {
    final routeKey = _analyticsRouteKey;
    if (routeKey != null) {
      _analyticsPages.remove(routeKey, owner: _analyticsPageOwner);
    }
    _leaveGuards.remove(_prepareLeave);
    WidgetsBinding.instance.removeObserver(this);
    _changes?.cancel();
    _focusRequest.dispose();
    _search.removeListener(_searchChanged);
    _search.dispose();
    _searchReveal.dispose();
    _draft.removeListener(_saveChanged);
    _draft.dispose();
    _title.dispose();
    for (final field in _fields) {
      field.dispose();
    }
    _quill.dispose();
    super.dispose();
  }

  /// 固定目标失效时隔离编辑界面，卡片和普通正文分别呈现各自保存入口。
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    ref.watch(currentAccountIdProvider);
    ref.watch(authIdentityGenerationProvider);
    final valid = _identityValid;
    final editing = valid && !_readOnly;
    // 查找只在只读态可用；浮层打开期间顶栏与底部胶囊换成查找 UI。
    final searching = valid && !editing && _search.active;
    final status = _saveFailed ? l.memoSaveFailed : '';
    final saveButton = AppPrimaryButton(
      busy: _busy,
      onPressed: () async {
        if (await _save(explicit: true)) await _back();
      },
      label: l.commonSave,
    );
    if (_card) {
      return PopScope(
        canPop: !_busy,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) _discardCardDraft();
        },
        child: SafeArea(
          top: false,
          child: AppSheet(
            header: AppEditorHeader(
              title: widget.entry == null ? l.memoNewCard : l.memoEditCard,
              onBack: _busy ? null : _back,
            ),
            footer: valid ? saveButton : null,
            child: valid
                ? _cardForm(l, status)
                : AppEmpty(text: l.memoUnavailable),
          ),
        ),
      );
    }
    return PopScope(
      canPop: _leave,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        // 查找浮层优先消费返回事件：只关闭查找，不离开页面也不进入编辑。
        if (searching) {
          _closeSearch();
        } else if (editing) {
          // 编辑态返回只退出编辑，不离开页面；只读态按离开守卫返回列表。
          unawaited(_exitEditing(explicit: false));
        } else {
          unawaited(_back());
        }
      },
      child: Scaffold(
        body: Column(
          children: [
            if (searching)
              MemoSearchHeader(
                controller: _search.input,
                onChanged: _search.onInputChanged,
                onCancel: _closeSearch,
              )
            else
              MemoDetailHeader(
                editing: editing,
                controller: _quill,
                onBack: editing
                    ? () => unawaited(_exitEditing(explicit: false))
                    : () => unawaited(_back()),
                onExport: valid && _entry != null && !editing
                    ? () => unawaited(_export())
                    : null,
                onFind: valid && !editing ? _openFind : null,
                onDelete: valid && _entry != null && !editing
                    ? () => unawaited(_deleteNote())
                    : null,
                onSave: editing && !_busy
                    ? () => unawaited(_exitEditing(explicit: true))
                    : null,
              ),
            Expanded(
              child: !valid
                  ? AppEmpty(text: l.memoUnavailable)
                  : SizedBox.expand(
                      key: _editorViewport,
                      child: MemoEditorSurface(
                        key: ValueKey(_readOnly),
                        controller: _quill,
                        scrollState: _editorScrollState,
                        readOnly: _readOnly,
                        focusRequest: _focusRequest,
                        revealRequest: _searchReveal,
                        contextMenuBuilder: _selectionMenu,
                        onTapUp: _beginEditing,
                        onEditError: _showEditError,
                        embedBuilders: [
                          MemoImageEmbedBuilder(onTap: _handleImageTap),
                        ],
                      ),
                    ),
            ),
            if (valid && editing && _saveFailed) _saveFailedHint(status),
            if (valid && editing)
              TextFieldTapRegion(
                child: MemoEditingBottomBar(
                  onFormat: () => unawaited(_showFormatPanel()),
                  onInsertImage: () => unawaited(_insertImage()),
                  onAdd: () => unawaited(_showAddSheet()),
                  onPasteImage: _pendingImageValue == null
                      ? null
                      : _pastePendingImage,
                ),
              )
            else if (searching)
              TextFieldTapRegion(
                child: MemoSearchMatchBar(
                  counter: _search.matches.counter,
                  onPrevious: _search.matches.hasMatches
                      ? _search.previous
                      : null,
                  onNext: _search.matches.hasMatches ? _search.next : null,
                ),
              )
            else if (valid)
              MemoReadOnlyBottomBar(onEdit: _busy ? null : _startEditing),
          ],
        ),
      ),
    );
  }

  /// 保存失败提示与内容区共用页面宽度，只读态不占据底部空间。
  Widget _saveFailedHint(String status) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.p16),
      child: Text(status, style: AppTextTokens.label(context)),
    ),
  );

  /// 文本菜单只在正文视口内定位，全选长文时也不覆盖头部或键盘上方的功能栏。
  Widget _selectionMenu(BuildContext context, QuillRawEditorState state) {
    final viewport =
        _editorViewport.currentContext!.findRenderObject() as RenderBox;
    final origin = viewport.localToGlobal(Offset.zero);
    final anchor = state.contextMenuAnchors.primaryAnchor - origin;
    final visibleAnchor = Offset(
      anchor.dx.clamp(0, viewport.size.width),
      anchor.dy.clamp(0, viewport.size.height),
    );
    return Positioned.fromRect(
      rect: origin & viewport.size,
      child: ClipRect(
        child: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          removeBottom: true,
          child: TextFieldTapRegion(
            child: AdaptiveTextSelectionToolbar.buttonItems(
              buttonItems: state.contextMenuButtonItems,
              anchors: TextSelectionToolbarAnchors(
                primaryAnchor: visibleAnchor,
                secondaryAnchor:
                    visibleAnchor +
                    Offset(
                      0,
                      state.renderEditor.preferredLineHeight(
                        _quill.selection.base,
                      ),
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _cardForm(AppLocalizations l, String status) => ListView(
    padding: EdgeInsets.zero,
    shrinkWrap: true,
    children: [
      AppFormSection(
        compact: true,
        title: l.memoName,
        child: TextFormField(
          style: AppTextTokens.input(context),
          controller: _title,
          minLines: 1,
          maxLines: null,
          decoration: InputDecoration(hintText: l.memoEnterName),
        ),
      ),
      for (var index = 0; index < _fields.length; index++)
        AppFormSection(
          compact: true,
          title: l.memoFieldIndex(index + 1),
          trailing: IconButton(
            tooltip: l.memoRemoveField,
            onPressed: () => _removeField(index),
            icon: const Icon(AppIcons.delete, size: AppDimens.icon16),
            color: AppTokens.iconSecondary(context),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          child: Column(
            children: [
              TextFormField(
                style: AppTextTokens.input(context),
                controller: _fields[index].label,
                minLines: 1,
                maxLines: null,
                decoration: InputDecoration(hintText: l.memoFieldName),
              ),
              const SizedBox(height: AppDimens.p8),
              // 字段取值可能承载密码，统一关闭联想与自动更正。
              TextFormField(
                style: AppTextTokens.input(context),
                controller: _fields[index].value,
                minLines: 1,
                maxLines: null,
                keyboardType: TextInputType.visiblePassword,
                autocorrect: false,
                enableSuggestions: false,
                enableIMEPersonalizedLearning: false,
                decoration: InputDecoration(hintText: l.memoFieldValue),
              ),
            ],
          ),
        ),
      Padding(
        padding: const EdgeInsets.only(bottom: AppDimens.p12),
        child: TextButton.icon(
          onPressed: _fields.length >= memoFieldLimit ? null : _addField,
          icon: const Icon(AppIcons.add, size: AppDimens.icon20),
          label: Text(l.memoAddField),
        ),
      ),
      if (_saveFailed)
        Semantics(
          liveRegion: true,
          child: Text(status, style: AppTextTokens.label(context)),
        ),
    ],
  );

  /// 弹层与系统选择器统一入口：打开期间压制“键盘收起即退出编辑”。
  ///
  /// 命令式弹层会主动收起键盘；关闭后若仍在编辑态则重新聚焦正文继续输入。
  Future<T> _runOverlay<T>(Future<T> Function() open) async {
    _inputMode.beginOverlay();
    if (!_readOnly) FocusScope.of(context).unfocus();
    try {
      return await open();
    } finally {
      if (_inputMode.endOverlay()) _resumeEditingInput();
    }
  }

  /// 弹层关闭后回到正文继续编辑；只读态或已离开页面时不做处理。
  void _resumeEditingInput() {
    if (!mounted || _readOnly || !_identityValid) return;
    // 等弹层退场动画开始后再请求焦点，避免请求被仍在栈顶的路由吞掉。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_readOnly) _focusRequest.request();
    });
  }

  /// 打开「添加」弹层：待办事项与代码块写入当前选区后立即关闭。
  Future<void> _showAddSheet() async {
    final l = AppLocalizations.of(context);
    try {
      await _runOverlay(() => showMemoInsertSheet(context, controller: _quill));
    } catch (error, stackTrace) {
      logger.error(
        'MemoEditor',
        '打开添加弹层失败',
        safeErrorSummary(error),
        stackTrace,
      );
      if (mounted && _identityValid) {
        showToast(context, l.commonOperationFailed);
      }
    }
  }

  /// 查找状态变化时刷新页面外壳：顶栏、底部胶囊与命中计数同步更新。
  void _searchChanged() {
    if (mounted) setState(() {});
  }

  /// 省略号菜单的查找入口：只读态打开浮层式查找。
  void _openFind() {
    if (_busy || !_identityValid || _search.active) return;
    _search.start();
  }

  /// 关闭查找浮层：清除命中与选区并收起键盘，恢复只读顶栏与编辑胶囊。
  void _closeSearch() {
    if (!_search.active || !mounted) return;
    _search.stop();
    FocusScope.of(context).unfocus();
  }

  /// 只读态导出当前这篇，格式选择与生成分享沿用现有导出流程。
  Future<void> _export() async {
    final entry = _entry;
    if (entry == null || _busy) return;
    await _runOverlay(() => showMemoExportSheet(context, entry: entry));
  }

  /// 省略号菜单删除：走统一删除弹窗，删除成功后返回列表。
  Future<void> _deleteNote() async {
    final entry = _entry;
    if (entry == null || _busy) return;
    // 统计目录只允许 memos_note_deleted 来自 app 页面 memos。
    final deleted = await _runOverlay(
      () => confirmMemoEntryDeletion(
        context,
        ref,
        entry,
        target: widget.target,
        pageId: 'memos',
      ),
    );
    if (!deleted || !mounted) return;
    // 条目已删除，清掉草稿并阻止后续自动保存把它重新建出来。
    _deleted = true;
    final drafts = {...ref.read(memoProtectedDraftsProvider)}
      ..remove(_draftKey);
    ref.read(memoProtectedDraftsProvider.notifier).set(drafts);
    setState(() => _leave = true);
    Navigator.of(context).pop();
  }

  /// 行内开关在当前选区命中时使用主操作色。
  Widget _inlineButton(String tooltip, IconData icon, Attribute attribute) {
    final active = memoInlineActive(_quill, attribute);
    return IconButton(
      tooltip: tooltip,
      icon: Icon(
        icon,
        size: AppDimens.icon20,
        color: active ? AppTokens.buttonPrimary(context) : null,
      ),
      onPressed: _busy ? null : () => memoToggleInline(_quill, attribute),
    );
  }

  /// 格式面板按段落、列表、对齐、字号、颜色与高亮分区，改动立即写回正文。
  Future<void> _showFormatPanel() async {
    final l = AppLocalizations.of(context);
    try {
      await _runOverlay(
        () => showAppSheet<void>(
          context: context,
          heightFactor: 0.8,
          child: AppSheet(
            title: l.memoFormatPanelTitle,
            child: ListenableBuilder(
              listenable: _quill,
              builder: (context, _) {
                final attributes = memoSelectionStyle(_quill).attributes;
                final header = attributes[Attribute.header.key]?.value;
                final list = attributes[Attribute.list.key]?.value;
                final body =
                    !attributes.containsKey(Attribute.header.key) &&
                    !attributes.containsKey(Attribute.list.key) &&
                    !attributes.containsKey(Attribute.blockQuote.key) &&
                    !attributes.containsKey(Attribute.codeBlock.key);
                return ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    // 行内格式与链接保留原有能力，面板顶部一行直达。
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppDimens.p16),
                      child: Wrap(
                        spacing: AppDimens.p8,
                        runSpacing: AppDimens.p8,
                        children: [
                          _inlineButton(
                            l.memoBold,
                            AppIcons.bold,
                            Attribute.bold,
                          ),
                          _inlineButton(
                            l.memoItalic,
                            AppIcons.italic,
                            Attribute.italic,
                          ),
                          _inlineButton(
                            l.memoUnderline,
                            AppIcons.underline,
                            Attribute.underline,
                          ),
                          _inlineButton(
                            l.memoStrikethrough,
                            AppIcons.strikethrough,
                            Attribute.strikeThrough,
                          ),
                          _inlineButton(
                            l.memoInlineCode,
                            AppIcons.inlineCode,
                            Attribute.inlineCode,
                          ),
                          IconButton(
                            tooltip: l.memoFormatLink,
                            icon: const Icon(
                              AppIcons.link,
                              size: AppDimens.icon20,
                            ),
                            onPressed: _busy || _quill.selection.isCollapsed
                                ? null
                                : _editLink,
                          ),
                        ],
                      ),
                    ),
                    _formatGroup(
                      context,
                      l.memoFormatParagraph,
                      Wrap(
                        spacing: AppDimens.p8,
                        runSpacing: AppDimens.p8,
                        children: [
                          _choice(context, l.memoFormatParagraph, body, () {
                            memoApplyParagraphType(_quill, null);
                          }),
                          for (final level in [1, 2, 3])
                            _choice(context, 'H$level', header == level, () {
                              memoSetHeader(_quill, level);
                            }),
                          _choice(
                            context,
                            l.memoQuote,
                            attributes.containsKey(Attribute.blockQuote.key),
                            () => memoToggleParagraphBlock(
                              _quill,
                              Attribute.blockQuote,
                            ),
                          ),
                          _choice(
                            context,
                            l.memoCodeBlock,
                            attributes.containsKey(Attribute.codeBlock.key),
                            () => memoToggleParagraphBlock(
                              _quill,
                              Attribute.codeBlock,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _formatGroup(
                      context,
                      l.memoFormatLists,
                      Row(
                        children: [
                          _listButton(
                            context,
                            list == 'ordered',
                            l.memoOrderedList,
                            AppIcons.orderedList,
                            'ordered',
                          ),
                          _listButton(
                            context,
                            list == 'bullet',
                            l.memoBulletList,
                            AppIcons.bulletList,
                            'bullet',
                          ),
                          _listButton(
                            context,
                            list == 'checked' || list == 'unchecked',
                            l.memoCheckList,
                            AppIcons.checklist,
                            'unchecked',
                          ),
                          const SizedBox(width: AppDimens.p8),
                          IconButton(
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).backButtonTooltip,
                            icon: const Icon(
                              AppIcons.indentDecrease,
                              size: AppDimens.icon20,
                            ),
                            onPressed: () => _indent(-1),
                          ),
                          IconButton(
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).nextPageTooltip,
                            icon: const Icon(
                              AppIcons.indentIncrease,
                              size: AppDimens.icon20,
                            ),
                            onPressed: () => _indent(1),
                          ),
                        ],
                      ),
                    ),
                    _formatGroup(
                      context,
                      l.memoFormatAlign,
                      Row(
                        children: [
                          _alignButton(
                            context,
                            'left',
                            l.memoAlignLeft,
                            AppIcons.alignLeft,
                          ),
                          _alignButton(
                            context,
                            'center',
                            l.memoAlignCenter,
                            AppIcons.alignCenter,
                          ),
                          _alignButton(
                            context,
                            'right',
                            l.memoAlignRight,
                            AppIcons.alignRight,
                          ),
                          _alignButton(
                            context,
                            'justify',
                            l.memoAlignJustify,
                            AppIcons.alignJustify,
                          ),
                        ],
                      ),
                    ),
                    _formatGroup(
                      context,
                      l.memoFormatSize,
                      _sizeChoices(context, l),
                    ),
                    _formatGroup(
                      context,
                      l.memoFormatColor,
                      _palette(context, l, highlight: false),
                    ),
                    _formatGroup(
                      context,
                      l.memoFormatHighlight,
                      _palette(context, l, highlight: true),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => memoClearFormat(_quill),
                        icon: const Icon(
                          AppIcons.clearFormat,
                          size: AppDimens.icon20,
                        ),
                        label: Text(l.memoFormatClear),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );
    } catch (error, stackTrace) {
      logger.error(
        'MemoEditor',
        '打开格式面板失败',
        safeErrorSummary(error),
        stackTrace,
      );
      if (mounted && _identityValid) {
        showToast(context, l.commonOperationFailed);
      }
    }
  }

  /// 面板分区与正文使用同一套标签和间距令牌。
  Widget _formatGroup(BuildContext context, String title, Widget child) =>
      Padding(
        padding: const EdgeInsets.only(bottom: AppDimens.p16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTextTokens.label(
                context,
              ).copyWith(color: AppTokens.textSecondary(context)),
            ),
            const SizedBox(height: AppDimens.p8),
            child,
          ],
        ),
      );

  Widget _choice(
    BuildContext context,
    String label,
    bool selected,
    VoidCallback onTap,
  ) => ChoiceChip(
    label: Text(label),
    selected: selected,
    visualDensity: VisualDensity.compact,
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    onSelected: (_) => onTap(),
  );

  Widget _listButton(
    BuildContext context,
    bool selected,
    String tooltip,
    IconData icon,
    String list,
  ) => IconButton(
    tooltip: tooltip,
    icon: Icon(
      icon,
      size: AppDimens.icon20,
      color: selected ? AppTokens.buttonPrimary(context) : null,
    ),
    onPressed: () => memoSetList(_quill, list),
  );

  Widget _alignButton(
    BuildContext context,
    String value,
    String tooltip,
    IconData icon,
  ) => IconButton(
    tooltip: tooltip,
    icon: Icon(
      icon,
      size: AppDimens.icon20,
      color: memoCurrentAlign(_quill) == value
          ? AppTokens.buttonPrimary(context)
          : null,
    ),
    onPressed: () => memoSetAlign(_quill, value),
  );

  /// 字号面板提供默认值与固定枚举，写回的是迁移到旧端也能识别的字符串。
  Widget _sizeChoices(BuildContext context, AppLocalizations l) {
    final current = memoSelectionStyle(
      _quill,
    ).attributes[Attribute.size.key]?.value;
    return Wrap(
      spacing: AppDimens.p8,
      runSpacing: AppDimens.p8,
      children: [
        _choice(context, l.memoFormatSizeDefault, current == null, () {
          _quill.formatSelection(Attribute.clone(Attribute.size, null));
        }),
        for (final size in memoTextSizes)
          _choice(context, size, current == size, () {
            _quill.formatSelection(Attribute.clone(Attribute.size, size));
          }),
      ],
    );
  }

  /// 颜色与高亮共用同一固定色板，默认项负责移除对应属性。
  Widget _palette(
    BuildContext context,
    AppLocalizations l, {
    required bool highlight,
  }) {
    final attribute = highlight ? Attribute.background : Attribute.color;
    final current = memoSelectionStyle(_quill).attributes[attribute.key]?.value;
    final selectedValue = current is String ? current.toUpperCase() : null;
    final palette = highlight ? memoHighlightPalette : memoTextColorPalette;
    return Wrap(
      spacing: AppDimens.p8,
      runSpacing: AppDimens.p8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _choice(
          context,
          highlight ? l.memoDefaultHighlight : l.memoDefaultColor,
          current == null,
          () => _quill.formatSelection(Attribute.clone(attribute, null)),
        ),
        for (final hex in palette)
          _swatch(
            context,
            hex,
            selectedValue == hex.toUpperCase(),
            () => _quill.formatSelection(Attribute.clone(attribute, hex)),
          ),
      ],
    );
  }

  Widget _swatch(
    BuildContext context,
    String hex,
    bool selected,
    VoidCallback onTap,
  ) {
    final color = Color(0xff000000 | int.parse(hex.substring(1), radix: 16));
    return Semantics(
      label: hex.toUpperCase(),
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: AppDimens.p32,
          height: AppDimens.p32,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected
                  ? AppTokens.buttonPrimary(context)
                  : AppTokens.border(context),
              width: selected ? 2 : 1,
            ),
          ),
          child: selected
              ? Icon(
                  AppIcons.check,
                  size: AppDimens.icon16,
                  color: color.computeLuminance() > 0.5
                      ? Colors.black
                      : Colors.white,
                )
              : null,
        ),
      ),
    );
  }

  /// 链接只接受 http/https 地址，空地址表示移除已有链接。
  Future<void> _editLink() async {
    final l = AppLocalizations.of(context);
    final existing = memoSelectionStyle(
      _quill,
    ).attributes[Attribute.link.key]?.value;
    final controller = TextEditingController(
      text: existing is String ? existing : '',
    );
    String? error;
    try {
      final value = await _runOverlay(
        () => showDialog<String>(
          context: context,
          builder: (context) => StatefulBuilder(
            builder: (context, update) {
              void submit() {
                final text = controller.text.trim();
                if (text.isEmpty) {
                  Navigator.pop(context, '');
                  return;
                }
                if (!isMemoLink(text)) {
                  update(() => error = l.memoLinkInvalid);
                  return;
                }
                Navigator.pop(context, text);
              }

              return AlertDialog(
                title: Text(l.memoLinkTitle),
                content: SizedBox(
                  width: 420,
                  child: TextField(
                    controller: controller,
                    autofocus: true,
                    keyboardType: TextInputType.url,
                    maxLength: memoLinkMaxLength,
                    decoration: InputDecoration(
                      hintText: l.memoLinkHint,
                      errorText: error,
                    ),
                    onSubmitted: (_) => submit(),
                  ),
                ),
                actions: [
                  if (existing is String && existing.isNotEmpty)
                    TextButton(
                      onPressed: () => Navigator.pop(context, ''),
                      child: Text(l.memoLinkRemove),
                    ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(l.commonCancel),
                  ),
                  TextButton(onPressed: submit, child: Text(l.commonConfirm)),
                ],
              );
            },
          ),
        ),
      );
      if (!mounted || value == null) return;
      memoSetLink(_quill, value.isEmpty ? null : value);
    } catch (error, stackTrace) {
      logger.error('MemoEditor', '编辑链接失败', safeErrorSummary(error), stackTrace);
      if (mounted && _identityValid) {
        showToast(context, l.commonOperationFailed);
      }
    } finally {
      controller.dispose();
    }
  }

  void _indent(int delta) {
    final level =
        (memoSelectionStyle(_quill).attributes[Attribute.indent.key]?.value
            as int? ??
        0);
    final next = (level + delta).clamp(0, 5);
    _quill.formatSelection(
      Attribute.clone(Attribute.indent, next == 0 ? null : next),
    );
  }
}
