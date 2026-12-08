import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_quill/flutter_quill.dart';

import '../../../core/logging/logger_service.dart';

/// 一次查找的命中结果与当前序号。
///
/// 只描述命中数据、计数文案与循环规则，不接触编辑器，便于单独验证边界。
@immutable
class MemoSearchMatches {
  const MemoSearchMatches({
    this.offsets = const <int>[],
    this.index = 0,
    this.length = 0,
  });

  /// 没有输入或没有命中时的空结果，底部面板据此显示 `0/0`。
  static const MemoSearchMatches empty = MemoSearchMatches();

  /// 每条命中在正文纯文本中的起始偏移。
  final List<int> offsets;

  /// 当前命中的下标。
  final int index;

  /// 命中文字的字符数，用于选中整段命中。
  final int length;

  /// 是否存在命中；决定左右跳转按钮是否可点。
  bool get hasMatches => offsets.isNotEmpty;

  /// 当前命中的起始偏移，无命中时为 null。
  int? get offset => hasMatches ? offsets[index] : null;

  /// 底部面板的计数文案：未输入或无命中时为 `0/0`，否则为 `当前/总数`。
  String get counter => hasMatches ? '${index + 1}/${offsets.length}' : '0/0';

  /// 切到下一条命中，越过末尾后回到第一条。
  MemoSearchMatches next() =>
      hasMatches ? _at((index + 1) % offsets.length) : this;

  /// 切到上一条命中，第一条之前回到末尾。
  MemoSearchMatches previous() =>
      hasMatches ? _at((index - 1 + offsets.length) % offsets.length) : this;

  /// 只更换当前序号，命中集合与命中长度保持不变。
  MemoSearchMatches _at(int nextIndex) =>
      MemoSearchMatches(offsets: offsets, index: nextIndex, length: length);
}

/// 备忘录只读态的正文查找状态机。
///
/// 负责输入防抖、命中计算、计数与上/下一条跳转；跳转时把命中范围写回编辑器
/// 选区，并通过 [onReveal] 让页面把命中滚动到可视区域。
class MemoSearchController extends ChangeNotifier {
  MemoSearchController({
    required this.editor,
    required this.onReveal,
    this.debounce = const Duration(milliseconds: 300),
  });

  /// 正文控制器：命中来自文档搜索，跳转结果写回选区。
  final QuillController editor;

  /// 命中位置变化时通知页面滚动正文视口。
  final ValueChanged<int> onReveal;

  /// 连续输入时的防抖间隔，停顿后才真正搜索。
  final Duration debounce;

  /// 查找输入框的文本控制器；每次打开都从空内容开始。
  final TextEditingController input = TextEditingController();

  Timer? _debounceTimer;
  bool _active = false;
  MemoSearchMatches _matches = MemoSearchMatches.empty;

  /// 浮层是否打开；页面据此隐藏只读顶栏与底部编辑胶囊。
  bool get active => _active;

  /// 当前命中结果与计数。
  MemoSearchMatches get matches => _matches;

  /// 打开查找：清空上次的关键字与命中，输入框随浮层自动聚焦。
  void start() {
    if (_active) return;
    _cancelPending();
    _active = true;
    _matches = MemoSearchMatches.empty;
    input.clear();
    notifyListeners();
  }

  /// 关闭查找：清空状态、折叠选区并通知页面恢复只读界面。
  void stop() {
    if (!_active) return;
    _cancelPending();
    // 关闭后把选区折叠到当前命中处，避免残留的命中选中态。
    final collapseTo = _matches.offset ?? 0;
    _active = false;
    _matches = MemoSearchMatches.empty;
    input.clear();
    _collapseSelection(collapseTo);
    notifyListeners();
  }

  /// 输入变化：清空时立即移除命中，其余内容在防抖结束后搜索。
  void onInputChanged(String value) {
    _cancelPending();
    if (!_active) return;
    if (value.isEmpty) {
      _clearMatches();
      return;
    }
    _debounceTimer = Timer(debounce, () => applyQuery(value));
  }

  /// 立即按 [value] 搜索，并把第一条命中设为当前项。
  void applyQuery(String value) {
    _cancelPending();
    if (!_active) return;
    if (value.isEmpty) {
      _clearMatches();
      return;
    }
    try {
      // 大小写与整词沿用文档搜索的默认规则，浮层不提供额外设置。
      final offsets = editor.document.search(value);
      _matches = MemoSearchMatches(offsets: offsets, length: value.length);
      _selectCurrent();
    } catch (error, stackTrace) {
      logger.error('MemoSearch', '正文查找失败', safeErrorSummary(error), stackTrace);
      _matches = MemoSearchMatches.empty;
    }
    notifyListeners();
  }

  /// 跳到下一条命中并选中。
  void next() {
    if (!_matches.hasMatches) return;
    _matches = _matches.next();
    _selectCurrent();
    notifyListeners();
  }

  /// 跳到上一条命中并选中。
  void previous() {
    if (!_matches.hasMatches) return;
    _matches = _matches.previous();
    _selectCurrent();
    notifyListeners();
  }

  /// 清空命中并把选区折叠在原位，计数随即回到 `0/0`。
  void _clearMatches() {
    _matches = MemoSearchMatches.empty;
    _collapseSelection(editor.selection.baseOffset);
    notifyListeners();
  }

  /// 选中当前命中，并请求页面把它滚动到可视区域。
  void _selectCurrent() {
    final offset = _matches.offset;
    if (offset == null) return;
    _setSelection(
      TextSelection(baseOffset: offset, extentOffset: offset + _matches.length),
    );
    onReveal(offset);
  }

  /// 折叠选区到 [offset]，越界时收敛到正文范围内。
  void _collapseSelection(int offset) {
    final max = editor.plainTextEditingValue.text.length;
    final target = offset < 0 ? 0 : (offset > max ? max : offset);
    _setSelection(TextSelection.collapsed(offset: target));
  }

  /// 选区更新失败只影响高亮，不影响计数与跳转结果。
  void _setSelection(TextSelection selection) {
    try {
      editor.updateSelection(selection, ChangeSource.local);
    } catch (error, stackTrace) {
      logger.error(
        'MemoSearch',
        '更新查找选区失败',
        safeErrorSummary(error),
        stackTrace,
      );
    }
  }

  /// 取消未执行的防抖任务，避免关闭后再触发一次搜索。
  void _cancelPending() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
  }

  @override
  void dispose() {
    _cancelPending();
    input.dispose();
    super.dispose();
  }
}
