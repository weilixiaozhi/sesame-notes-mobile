import 'package:flutter/widgets.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/data/models/memo_delta.dart';
import 'package:sesame_notes/features/memos/presentation/memo_editor_format.dart';

/// 创建带一段正文的控制器，格式操作与真实编辑器共用同一文档模型。
QuillController _controller(String text) {
  final document = Document.fromJson([
    {'insert': text},
  ]);
  final controller = QuillController(
    document: document,
    selection: TextSelection.collapsed(offset: text.length - 1),
  );
  return controller;
}

/// 选区覆盖第一行文字，用于行内与段落格式操作。
void _selectLine(QuillController controller, String text) {
  controller.updateSelection(
    TextSelection(baseOffset: 0, extentOffset: text.length - 1),
    ChangeSource.local,
  );
}

Map<String, Object?> _delta(QuillController controller) => {
  'ops': controller.document.toDelta().toJson(),
};

void main() {
  test('行内格式写入后仍能通过 delta_v1 校验并完整往返', () {
    final controller = _controller('文本\n');
    addTearDown(controller.dispose);
    _selectLine(controller, '文本\n');
    memoToggleInline(controller, Attribute.italic);
    memoToggleInline(controller, Attribute.underline);
    memoToggleInline(controller, Attribute.strikeThrough);
    memoToggleInline(controller, Attribute.inlineCode);
    controller.formatSelection(Attribute.clone(Attribute.color, '#D93025'));
    controller.formatSelection(
      Attribute.clone(Attribute.background, '#FFF59D'),
    );
    controller.formatSelection(Attribute.clone(Attribute.size, '24'));
    memoSetLink(controller, 'https://example.com');
    final delta = _delta(controller);
    validateMemoDelta(delta);
    final attributes =
        ((delta['ops']! as List).first as Map)['attributes']! as Map;
    expect(attributes['italic'], isTrue);
    expect(attributes['underline'], isTrue);
    expect(attributes['strike'], isTrue);
    expect(attributes['code'], isTrue);
    expect(attributes['color'], '#D93025');
    expect(attributes['background'], '#FFF59D');
    expect(attributes['size'], '24');
    expect(attributes['link'], 'https://example.com');
  });

  test('标题、列表、引用与代码块互斥且对齐独立保留', () {
    final controller = _controller('段落\n');
    addTearDown(controller.dispose);
    _selectLine(controller, '段落\n');
    memoSetHeader(controller, 2);
    expect(
      controller.getSelectionStyle().attributes[Attribute.header.key]?.value,
      2,
    );
    memoSetList(controller, 'bullet');
    var attributes = controller.getSelectionStyle().attributes;
    expect(attributes.containsKey(Attribute.header.key), isFalse);
    expect(attributes[Attribute.list.key]?.value, 'bullet');
    memoToggleParagraphBlock(controller, Attribute.blockQuote);
    attributes = controller.getSelectionStyle().attributes;
    expect(attributes.containsKey(Attribute.list.key), isFalse);
    expect(attributes.containsKey(Attribute.blockQuote.key), isTrue);
    memoToggleParagraphBlock(controller, Attribute.codeBlock);
    attributes = controller.getSelectionStyle().attributes;
    expect(attributes.containsKey(Attribute.blockQuote.key), isFalse);
    expect(attributes.containsKey(Attribute.codeBlock.key), isTrue);
    memoSetAlign(controller, 'center');
    attributes = controller.getSelectionStyle().attributes;
    expect(attributes[Attribute.codeBlock.key], isNotNull);
    expect(attributes[Attribute.align.key]?.value, 'center');
    validateMemoDelta(_delta(controller));
  });

  test('清除格式移除全部受支持属性', () {
    final controller = _controller('清理\n');
    addTearDown(controller.dispose);
    _selectLine(controller, '清理\n');
    memoToggleInline(controller, Attribute.bold);
    memoSetHeader(controller, 1);
    memoSetAlign(controller, 'justify');
    controller.formatSelection(Attribute.clone(Attribute.size, '18'));
    memoClearFormat(controller);
    final attributes = controller.getSelectionStyle().attributes;
    for (final key in [
      'bold',
      'header',
      'align',
      'size',
      'indent',
      'list',
      'blockquote',
      'code-block',
    ]) {
      expect(attributes.containsKey(key), isFalse, reason: key);
    }
    final delta = _delta(controller);
    validateMemoDelta(delta);
    expect((delta['ops']! as List).first, equals({'insert': '清理\n'}));
  });
}
