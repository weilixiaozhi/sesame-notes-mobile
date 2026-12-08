import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/features/memos/presentation/memo_editor_input_mode.dart';

/// 进入编辑并让键盘处于可见状态。
MemoEditorInputMode _editingWithKeyboard() => MemoEditorInputMode()
  ..setEditing(true)
  ..updateKeyboardInset(300);

void main() {
  test('编辑态用户收起键盘时退出编辑', () {
    final mode = _editingWithKeyboard();

    expect(mode.updateKeyboardInset(0), isTrue);
  });

  test('键盘高度变化但未收起时不退出编辑', () {
    final mode = _editingWithKeyboard();

    expect(mode.updateKeyboardInset(120), isFalse);
    expect(mode.updateKeyboardInset(0), isTrue);
  });

  test('弹层打开期间键盘收起不退出编辑，关闭后才重新判定', () {
    final mode = _editingWithKeyboard()..beginOverlay();
    expect(mode.hasOverlay, isTrue);

    expect(mode.updateKeyboardInset(0), isFalse);
    expect(mode.endOverlay(), isTrue);
    // 弹层关闭后键盘重新弹出再收起，仍按用户主动收起处理。
    mode.updateKeyboardInset(300);
    expect(mode.updateKeyboardInset(0), isTrue);
  });

  test('切后台导致的键盘收起不退出编辑', () {
    final mode = _editingWithKeyboard();
    mode.updateLifecycle(AppLifecycleState.paused);

    expect(mode.updateKeyboardInset(0), isFalse);
    // 回到前台后以当前键盘状态作为新基线，不会补判定一次退出。
    mode.updateLifecycle(AppLifecycleState.resumed);
    expect(mode.updateKeyboardInset(0), isFalse);
    mode.updateKeyboardInset(300);
    expect(mode.updateKeyboardInset(0), isTrue);
  });

  test('只读态不响应键盘变化', () {
    final mode = MemoEditorInputMode()..updateKeyboardInset(300);

    expect(mode.updateKeyboardInset(0), isFalse);
  });

  test('重新进入编辑时重置键盘基线，不会立即退出', () {
    final mode = _editingWithKeyboard();
    // 退出编辑后键盘隐藏，基线仍停留在上一次的高度。
    mode.setEditing(false);
    mode.setEditing(true);

    expect(mode.updateKeyboardInset(0), isFalse);
    mode.updateKeyboardInset(300);
    expect(mode.updateKeyboardInset(0), isTrue);
  });
}
