import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/features/memos/presentation/memo_editor_surface.dart';
import 'package:sesame_notes/features/memos/presentation/memo_search_controller.dart';

/// 创建只读控制器，与详情页只读态的查找上下文保持一致。
QuillController _controller(String text) => QuillController(
  document: Document.fromJson([
    {'insert': text},
  ]),
  selection: const TextSelection.collapsed(offset: 0),
  readOnly: true,
);

void main() {
  test('无输入或无命中时显示 0/0，跳转不改变选区', () {
    final editor = _controller('普通备忘录正文\n');
    addTearDown(editor.dispose);
    final reveals = <int>[];
    final search = MemoSearchController(editor: editor, onReveal: reveals.add);
    addTearDown(search.dispose);

    expect(search.active, isFalse);
    expect(search.matches.hasMatches, isFalse);
    expect(search.matches.counter, '0/0');

    search.start();
    expect(search.active, isTrue);
    search.applyQuery('不存在的词');
    expect(search.matches.hasMatches, isFalse);
    expect(search.matches.counter, '0/0');

    final before = editor.selection;
    search.next();
    search.previous();
    expect(editor.selection, before);
    expect(reveals, isEmpty);
  });

  test('命中后显示 当前/总数 并循环跳转', () {
    final editor = _controller('备忘录 备忘录 备忘录\n');
    addTearDown(editor.dispose);
    final reveals = <int>[];
    final search = MemoSearchController(editor: editor, onReveal: reveals.add);
    addTearDown(search.dispose);

    search.start();
    search.applyQuery('备忘录');

    expect(search.matches.counter, '1/3');
    expect(editor.selection.baseOffset, 0);
    expect(editor.selection.extentOffset, 3);
    expect(reveals, [0]);

    search.next();
    expect(search.matches.counter, '2/3');
    expect(editor.selection.baseOffset, 4);
    expect(editor.selection.extentOffset, 7);
    expect(reveals, [0, 4]);

    search.next();
    expect(search.matches.counter, '3/3');
    expect(editor.selection.baseOffset, 8);

    // 末尾再下一条回到第一条，第一条上一条回到末尾。
    search.next();
    expect(search.matches.counter, '1/3');
    expect(editor.selection.baseOffset, 0);
    search.previous();
    expect(search.matches.counter, '3/3');
    expect(editor.selection.baseOffset, 8);
  });

  test('清空关键字立即移除命中并折叠选区', () {
    final editor = _controller('备忘录 备忘录\n');
    addTearDown(editor.dispose);
    final search = MemoSearchController(editor: editor, onReveal: (_) {});
    addTearDown(search.dispose);

    search.start();
    search.applyQuery('备忘录');
    expect(search.matches.counter, '1/2');

    editor.updateSelection(
      TextSelection.collapsed(offset: 4),
      ChangeSource.local,
    );
    search.applyQuery('');

    expect(search.matches.counter, '0/0');
    expect(editor.selection.isCollapsed, isTrue);
    expect(editor.selection.baseOffset, 4);
  });

  test('关闭查找清除状态并折叠当前命中处的选区', () {
    final editor = _controller('备忘录 备忘录\n');
    addTearDown(editor.dispose);
    final search = MemoSearchController(editor: editor, onReveal: (_) {});
    addTearDown(search.dispose);

    search.start();
    search.applyQuery('备忘录');
    search.next();
    expect(editor.selection.baseOffset, 4);

    search.stop();

    expect(search.active, isFalse);
    expect(search.matches.counter, '0/0');
    expect(search.input.text, isEmpty);
    expect(editor.selection.isCollapsed, isTrue);
    expect(editor.selection.baseOffset, 4);
  });

  test('输入防抖后只按最后一次内容搜索', () async {
    final editor = _controller('备忘录 备忘录\n');
    addTearDown(editor.dispose);
    final search = MemoSearchController(editor: editor, onReveal: (_) {});
    addTearDown(search.dispose);

    search.start();
    search.onInputChanged('备');
    search.onInputChanged('忘');
    // 防抖时间未到，命中仍为空。
    expect(search.matches.counter, '0/0');

    await Future<void>.delayed(const Duration(milliseconds: 350));

    expect(search.matches.counter, '1/2');
  });

  test('重新打开查找时清空上一次的关键字与命中', () {
    final editor = _controller('备忘录\n');
    addTearDown(editor.dispose);
    final search = MemoSearchController(editor: editor, onReveal: (_) {});
    addTearDown(search.dispose);

    search.start();
    search.applyQuery('备忘');
    expect(search.matches.counter, '1/1');

    search.stop();
    search.start();

    expect(search.input.text, isEmpty);
    expect(search.matches.counter, '0/0');
  });

  test('滚动请求保存偏移并在每次请求时通知正文实例', () {
    final request = MemoEditorRevealRequest();
    addTearDown(request.dispose);
    var notified = 0;
    request.addListener(() => notified++);

    request.reveal(12);
    expect(request.offset, 12);
    expect(notified, 1);

    // 重复命中同一位置时仍要通知，正文实例才能再次滚动。
    request.reveal(12);
    expect(notified, 2);
  });
}
