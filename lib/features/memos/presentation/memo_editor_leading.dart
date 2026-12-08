import 'package:flutter/widgets.dart';
import 'package:flutter_quill/flutter_quill.dart';

/// 代码块行号只使用块内行序号，不写入编辑器共享的缩进计数器。
///
/// Quill 默认让代码块行号与有序列表共用同一份缩进计数：代码块每渲染一行
/// 都会推进计数，导致紧跟其后的有序列表从 2 开始编号。这里仅为代码块
/// 提供行号，有序、无序与待办列表仍返回 null 交给默认实现。
Widget? memoLeadingBlockBuilder(Node node, LeadingConfig config) {
  if (config.attribute.key != Attribute.codeBlock.key) return null;
  final line = config.index;
  if (line == null) return null;
  return QuillNumberPoint(
    index: '$line',
    // 空计数表让行号组件既不复用也不推进共享计数。
    indentLevelCounts: const <int, int>{},
    count: config.count,
    style: config.style!,
    attrs: config.attrs,
    width: config.width!,
    padding: config.padding ?? 0,
  );
}
