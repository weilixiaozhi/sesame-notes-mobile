import 'package:flutter/widgets.dart';

/// 编辑态下“键盘收起”的判定。
///
/// 只有“处于编辑态 + 弹层全部关闭 + 应用在前台”时，键盘从可见变为隐藏才视为
/// 用户主动收起键盘；弹层或系统选择器造成的键盘隐藏、切后台造成的键盘变化
/// 都由遮挡层计数与前后台状态过滤，不会退出编辑。
class MemoEditorInputMode {
  /// 当前打开中的弹层或系统选择器数量。
  int _overlayCount = 0;

  /// 上一次同步的键盘高度（逻辑像素）。
  double _keyboardInset = 0;

  /// 应用是否处于前台。
  bool _resumed = true;

  /// 页面是否处于编辑态。
  bool _editing = false;

  /// 是否有弹层或系统选择器正在显示。
  bool get hasOverlay => _overlayCount > 0;

  /// 编辑态切换由页面在状态变化时同步。
  ///
  /// 进入编辑时键盘尚未弹出，键盘基线归零，避免沿用上一次编辑会话的高度。
  void setEditing(bool value) {
    _editing = value;
    if (value) _keyboardInset = 0;
  }

  /// 弹层或系统选择器开始遮挡页面。
  void beginOverlay() {
    _overlayCount++;
  }

  /// 遮挡层关闭，返回是否已全部关闭。
  bool endOverlay() {
    if (_overlayCount > 0) _overlayCount--;
    return _overlayCount == 0;
  }

  /// 同步键盘高度，返回是否应因用户收起键盘而退出编辑。
  bool updateKeyboardInset(double inset) {
    final previous = _keyboardInset;
    _keyboardInset = inset;
    return _editing && !hasOverlay && _resumed && previous > 0 && inset == 0;
  }

  /// 前后台切换只重置键盘基线：切后台引起的键盘隐藏不算用户收键盘。
  void updateLifecycle(AppLifecycleState state) {
    _resumed = state == AppLifecycleState.resumed;
    _keyboardInset = 0;
  }
}
