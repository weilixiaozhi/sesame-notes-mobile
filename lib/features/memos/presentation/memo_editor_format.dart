import 'package:flutter_quill/flutter_quill.dart';

/// 编辑器支持的段落类型互斥集合；标题、列表、引用、代码块只能命中一种。
const List<Attribute> memoParagraphTypeAttributes = [
  Attribute.header,
  Attribute.list,
  Attribute.blockQuote,
  Attribute.codeBlock,
];

/// 清除格式需要移除的全部属性，顺序与工具栏分组一致。
const List<Attribute> memoClearableAttributes = [
  Attribute.bold,
  Attribute.italic,
  Attribute.underline,
  Attribute.strikeThrough,
  Attribute.inlineCode,
  Attribute.link,
  Attribute.color,
  Attribute.background,
  Attribute.size,
  Attribute.header,
  Attribute.list,
  Attribute.indent,
  Attribute.align,
  Attribute.blockQuote,
  Attribute.codeBlock,
];

/// 选区当前样式；选区无效时返回空样式，工具栏按未激活显示。
Style memoSelectionStyle(QuillController controller) =>
    controller.selection.isValid
    ? controller.getSelectionStyle()
    : const Style();

/// 行内属性是否已作用于当前选区。
bool memoInlineActive(QuillController controller, Attribute attribute) {
  final active = memoSelectionStyle(controller).attributes[attribute.key];
  return active != null && active.value == attribute.value;
}

/// 切换行内属性；重复点击同一属性移除它，撤销历史由控制器统一记录。
void memoToggleInline(QuillController controller, Attribute attribute) {
  final active = memoInlineActive(controller, attribute);
  controller.formatSelection(
    Attribute.clone(attribute, active ? null : attribute.value),
  );
}

/// 应用段落类型前清除互斥属性，避免写出标题与列表同时存在的正文。
void memoApplyParagraphType(QuillController controller, Attribute? type) {
  for (final attribute in memoParagraphTypeAttributes) {
    controller.formatSelection(Attribute.clone(attribute, null));
  }
  if (type != null) controller.formatSelection(type);
}

/// 设置标题层级；再次点击当前层级恢复正文。
void memoSetHeader(QuillController controller, int? level) {
  final active =
      memoSelectionStyle(controller).attributes[Attribute.header.key]?.value ==
      level;
  memoApplyParagraphType(
    controller,
    active || level == null ? null : Attribute.clone(Attribute.header, level),
  );
}

/// 设置列表类型；再次点击当前类型移除列表。
void memoSetList(QuillController controller, String? list) {
  final active =
      memoSelectionStyle(controller).attributes[Attribute.list.key]?.value ==
      list;
  memoApplyParagraphType(
    controller,
    active || list == null ? null : Attribute.clone(Attribute.list, list),
  );
}

/// 切换引用或代码块，二者与标题、列表互斥。
void memoToggleParagraphBlock(QuillController controller, Attribute block) {
  final active = memoSelectionStyle(controller).attributes[block.key] != null;
  memoApplyParagraphType(controller, active ? null : block);
}

/// 设置对齐；左对齐等同默认值，写回时直接移除属性。
void memoSetAlign(QuillController controller, String align) {
  controller.formatSelection(
    Attribute.clone(Attribute.align, align == 'left' ? null : align),
  );
}

/// 清除选区全部受支持的格式，段落属性同时作用于当前行。
void memoClearFormat(QuillController controller) {
  for (final attribute in memoClearableAttributes) {
    controller.formatSelection(Attribute.clone(attribute, null));
  }
}

/// 写入或移除链接；调用方负责在写入前校验协议与长度。
void memoSetLink(QuillController controller, String? link) {
  controller.formatSelection(Attribute.clone(Attribute.link, link));
}

/// 当前对齐值；缺省或 left 统一按左对齐展示。
String memoCurrentAlign(QuillController controller) {
  final value = memoSelectionStyle(
    controller,
  ).attributes[Attribute.align.key]?.value;
  return value is String ? value : 'left';
}

/// 调整缩进层级：0 表示无缩进，最大 5 级，越界时停在上限。
void memoIndent(QuillController controller, int delta) {
  final level =
      (memoSelectionStyle(controller).attributes[Attribute.indent.key]?.value
          as int?) ??
      0;
  final next = (level + delta).clamp(0, 5);
  controller.formatSelection(
    Attribute.clone(Attribute.indent, next == 0 ? null : next),
  );
}
