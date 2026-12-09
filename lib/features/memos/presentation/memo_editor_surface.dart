import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:sesame_notes/core/logging/logger_service.dart';
import 'package:sesame_notes/theme/dimens.dart';

import 'memo_editor_leading.dart';
import 'memo_editor_styles.dart';

/// 编辑会话只保留正文偏移，不持有任何已卸载编辑器的监听。
class MemoEditorScrollState {
  double offset = 0;
}

/// 页面请求正文重新获得输入焦点（例如弹层关闭后回到编辑）。
///
/// 通知对象与页面同生命周期，正文实例只在挂载期间监听，模式切换后由新实例
/// 继续接收请求，不依赖跨实例复用的 GlobalKey。
class MemoEditorFocusRequest extends ChangeNotifier {
  /// 请求当前正文实例聚焦并弹出键盘。
  void request() => notifyListeners();
}

/// 页面请求正文滚动到指定文本位置，例如查找命中的跳转。
///
/// 目标偏移随通知一起传递，重复命中同一位置时同样通知；实际滚动由当前挂载的
/// 正文实例执行，不依赖跨实例复用的 GlobalKey。
class MemoEditorRevealRequest extends ChangeNotifier {
  int? _offset;

  /// 最近一次请求的文本偏移；为 null 时没有待处理的滚动目标。
  int? get offset => _offset;

  /// 请求把 [offset] 处的正文滚动到可视区域。
  void reveal(int offset) {
    _offset = offset;
    notifyListeners();
  }
}

/// 页面请求正文收起选区工具条与选择手柄。
///
/// 页内面板打开期间点击正文只移动光标、不请求键盘，此时 Quill 的默认点击链
/// 被消费，工具条不会自行隐藏；页面通过该通道主动收起上次选择留下的浮层。
class MemoEditorToolbarDismissRequest extends ChangeNotifier {
  /// 请求当前正文实例收起选区工具条与选择手柄。
  void dismiss() => notifyListeners();
}

/// 将焦点树的卸载通知交给持有输入连接的编辑器实例。
class _MemoEditorFocusNode extends FocusNode {
  /// 输入连接与焦点由同一个模式实例持有。
  _MemoEditorFocusNode(this.closeInput);

  final VoidCallback closeInput;

  /// 持有者根据自身生命周期决定是否需要在焦点脱离前结束输入连接。
  @override
  void unfocus({UnfocusDisposition disposition = UnfocusDisposition.scope}) {
    closeInput();
    super.unfocus(disposition: disposition);
  }
}

/// 每个查看或编辑实例独立管理焦点，正文、选区与滚动位置由页面持有。
class MemoEditorSurface extends StatefulWidget {
  /// 模式切换使用新的 key，确保输入连接和输入法组合区监听完整初始化。
  const MemoEditorSurface({
    super.key,
    required this.controller,
    required this.scrollState,
    required this.readOnly,
    required this.onTapUp,
    required this.contextMenuBuilder,
    required this.onEditError,
    required this.embedBuilders,
    this.focusRequest,
    this.revealRequest,
    this.toolbarDismissRequest,
  });

  final QuillController controller;
  final MemoEditorScrollState scrollState;
  final bool readOnly;
  final bool Function(TapUpDetails, TextPosition Function(Offset)) onTapUp;
  final Widget Function(BuildContext, QuillRawEditorState) contextMenuBuilder;
  final VoidCallback onEditError;

  /// 页面通过它请求正文重新聚焦，用于弹层关闭后恢复键盘。
  final MemoEditorFocusRequest? focusRequest;

  /// 页面通过它请求把某段正文滚入视口，用于只读态的查找跳转。
  final MemoEditorRevealRequest? revealRequest;

  /// 页面通过它请求收起选区工具条，用于面板期间点击正文更新光标。
  final MemoEditorToolbarDismissRequest? toolbarDismissRequest;

  /// 正文自定义嵌入（图片）的渲染器；只读与编辑实例共用同一组。
  final Iterable<EmbedBuilder> embedBuilders;

  /// 焦点节点与实际编辑器状态具有相同生命周期。
  @override
  State<MemoEditorSurface> createState() => _MemoEditorSurfaceState();
}

class _MemoEditorSurfaceState extends State<MemoEditorSurface> {
  late final FocusNode _focus;
  final _editorKey = GlobalKey<EditorState>();
  late final ScrollController _scroll;
  QuillRawEditorState? _rawEditor;
  bool _detaching = false;

  /// 先完成正文和工具栏布局，再创建输入连接并请求系统键盘。
  @override
  void initState() {
    super.initState();
    _focus = _MemoEditorFocusNode(_closeInputForDetach);
    widget.focusRequest?.addListener(_requestKeyboard);
    widget.revealRequest?.addListener(_revealRequested);
    widget.toolbarDismissRequest?.addListener(_dismissToolbar);
    _scroll = ScrollController(
      initialScrollOffset: widget.scrollState.offset,
      keepScrollOffset: false,
    )..addListener(_rememberScrollOffset);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        final editor = _editorKey.currentState;
        // 子组件先于当前组件销毁，提前保存观察者身份以便成对注销。
        if (editor is QuillRawEditorState) _rawEditor = editor;
        // 正常失焦先由编辑器处理，随后确认连接已关闭，避免组合区刷新再次抢占焦点。
        _focus.addListener(_focusChanged);
        if (!widget.readOnly && !widget.controller.readOnly) {
          editor?.requestKeyboard();
        }
      } catch (error, stackTrace) {
        logger.error(
          'MemoEditor',
          '打开备忘录输入键盘失败',
          safeErrorSummary(error),
          stackTrace,
        );
        widget.onEditError();
      }
    });
  }

  /// 页面请求重新聚焦时沿用编辑器自身的键盘请求入口。
  void _requestKeyboard() {
    if (!mounted || widget.readOnly) return;
    try {
      _editorKey.currentState?.requestKeyboard();
    } catch (error, stackTrace) {
      logger.error(
        'MemoEditor',
        '恢复备忘录输入焦点失败',
        safeErrorSummary(error),
        stackTrace,
      );
      widget.onEditError();
    }
  }

  /// 查找跳转时把命中的起始位置滚入视口，只读态不请求键盘。
  void _revealRequested() {
    final offset = widget.revealRequest?.offset;
    if (!mounted || offset == null) return;
    try {
      _editorKey.currentState?.bringIntoView(TextPosition(offset: offset));
    } catch (error, stackTrace) {
      logger.error(
        'MemoEditor',
        '滚动到查找命中失败',
        safeErrorSummary(error),
        stackTrace,
      );
    }
  }

  /// 收起正文的选区工具条与选择手柄；面板期间更新光标后立即解除旧选择浮层。
  void _dismissToolbar() {
    if (!mounted) return;
    try {
      final editor = _editorKey.currentState;
      if (editor is QuillRawEditorState) editor.hideToolbar();
    } catch (error, stackTrace) {
      logger.error(
        'MemoEditor',
        '收起备忘录选区工具条失败',
        safeErrorSummary(error),
        stackTrace,
      );
    }
  }

  /// 连续记录实际滚动位置，让滚动尚未停下的模式切换也能恢复当前视口。
  void _rememberScrollOffset() {
    if (_scroll.hasClients) widget.scrollState.offset = _scroll.offset;
  }

  /// 仅记录离树状态，输入连接由子焦点实际脱离时释放。
  @override
  void deactivate() {
    _detaching = true;
    super.deactivate();
  }

  /// 同帧重新挂载时仍沿用现有输入连接与焦点。
  @override
  void activate() {
    super.activate();
    _detaching = false;
  }

  /// 子焦点销毁发生在正文状态卸载之前，此时可以安全清理组合区。
  void _closeInputForDetach() {
    if (_detaching) _closeInputConnection();
  }

  /// 焦点域主动切走焦点时也同步关闭连接，不依赖正文是否已完成绘制。
  void _focusChanged() {
    if (!_focus.hasFocus) _closeInputConnection();
  }

  /// 输入连接先于编辑器释放，清理组合区仅影响输入法状态，不修改正文。
  void _closeInputConnection() {
    try {
      final editor = _rawEditor;
      if (editor != null && editor.mounted) editor.closeConnectionIfNeeded();
    } catch (error, stackTrace) {
      logger.error(
        'MemoEditor',
        '关闭备忘录输入连接失败',
        safeErrorSummary(error),
        stackTrace,
      );
    }
  }

  /// 模式实例释放其完整监听集合，焦点被直接卸载时也注销系统观察者。
  @override
  void dispose() {
    final editor = _rawEditor;
    if (editor != null) {
      // 焦点回调可重复注册同一观察者，释放该实例的全部注册记录。
      while (WidgetsBinding.instance.removeObserver(editor)) {}
    }
    _scroll.dispose();
    widget.focusRequest?.removeListener(_requestKeyboard);
    widget.revealRequest?.removeListener(_revealRequested);
    widget.toolbarDismissRequest?.removeListener(_dismissToolbar);
    _focus.dispose();
    super.dispose();
  }

  /// 复用应用排版令牌，自动聚焦由首帧完成后的统一入口负责。
  @override
  Widget build(BuildContext context) => QuillEditor(
    controller: widget.controller,
    focusNode: _focus,
    scrollController: _scroll,
    config: QuillEditorConfig(
      editorKey: _editorKey,
      padding: const EdgeInsets.all(AppDimens.p16),
      customStyles: memoEditorStyles(context),
      // Quill 默认让代码块行号推进有序列表共用的缩进计数，
      // 代码块之后的列表会从 2 开始编号；这里改用独立的行号实现。
      // ignore: experimental_member_use
      customLeadingBlockBuilder: memoLeadingBlockBuilder,
      contextMenuBuilder: widget.contextMenuBuilder,
      onTapUp: widget.onTapUp,
      embedBuilders: widget.embedBuilders,
      // 页内查找只匹配正文文字，图片嵌入不参与命中。
      // ignore: experimental_member_use
      searchConfig: const QuillSearchConfig(
        // ignore: experimental_member_use
        searchEmbedMode: SearchEmbedMode.none,
      ),
    ),
  );
}
