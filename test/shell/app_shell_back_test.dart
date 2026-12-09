import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/shell/app_shell.dart';

/// 返回手势决策：复选态优先退出选择，其余情况沿用切页/双击退出规则。
void main() {
  test('复选态任意页签的返回手势都只退出选择', () {
    for (final tabIndex in <int>[0, 1, 2, 3, 4]) {
      expect(
        resolveShellBackAction(tabIndex: tabIndex, selectionActive: true),
        ShellBackAction.exitSelection,
        reason: 'tabIndex=$tabIndex',
      );
    }
  });

  test('没有进行中的复选时保持原有返回动作', () {
    expect(resolveShellBackAction(tabIndex: 0), ShellBackAction.confirmExit);
    expect(
      resolveShellBackAction(tabIndex: 0, selectionActive: false),
      ShellBackAction.confirmExit,
    );
    for (final tabIndex in <int>[1, 2, 3, 4]) {
      expect(
        resolveShellBackAction(tabIndex: tabIndex, selectionActive: false),
        ShellBackAction.toDomainHomeTab,
        reason: 'tabIndex=$tabIndex',
      );
    }
  });
}
