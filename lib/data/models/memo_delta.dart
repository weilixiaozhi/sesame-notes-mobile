import 'package:sesame_notes/utils/text_validation.dart';

/// 单篇笔记允许的内联图片数量，与服务端上限一致。
const memoImageLimit = 20;

/// 图片引用只接受 UUID 媒体标识与可选显示比例，不接受地址或字节；
/// 显示比例是正文可用宽度的百分比，缺省表示占满正文宽度。
final _memoImageValue = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}(?:\|(?:[1-9][0-9]|100))?$',
);

/// 图片引用与显示宽度：宽度是正文可用宽度的百分比，跨设备按屏宽等比展示。
class MemoImageRef {
  final String id;
  final int percent;
  const MemoImageRef(this.id, this.percent);

  /// 写回正文的引用值；100% 保持与旧数据一致的纯标识格式。
  String get value => percent == 100 ? id : '$id|$percent';
}

/// 解析图片引用；格式非法时返回 null，由校验边界统一拒绝。
MemoImageRef? memoImageRefOf(Object? value) {
  if (value is! String || !_memoImageValue.hasMatch(value)) return null;
  final parts = value.split('|');
  final percent = parts.length == 1 ? 100 : int.parse(parts[1]);
  return MemoImageRef(parts[0], percent);
}

/// 生成写入正文的图片引用；100% 保持与旧数据一致的纯标识格式。
String memoImageValue(String id, int percent) =>
    percent == 100 ? id : '$id|$percent';

/// 链接长度上限，按 UTF-16 单元计算，与服务端及 Web 一致。
const memoLinkMaxLength = 2048;

/// 字号是固定枚举，三端渲染与导出共用同一组取值。
const memoTextSizes = ['12', '14', '16', '18', '20', '24', '28', '32'];

/// 行内颜色与高亮只接受六位十六进制值。
final _memoColorValue = RegExp(r'^#[0-9a-f]{6}$', caseSensitive: false);
final _memoLinkProtocol = RegExp(r'^https?://', caseSensitive: false);
final _memoLinkForbidden = RegExp(r'[\s\x00-\x1f\x7f]');

/// 校验 http/https 链接：必须有主机部分，不允许空白或控制字符。
bool isMemoLink(String value) {
  if (value.isEmpty || value.length > memoLinkMaxLength) return false;
  if (!_memoLinkProtocol.hasMatch(value)) return false;
  if (_memoLinkForbidden.hasMatch(value)) return false;
  final host = value
      .substring(value.indexOf('://') + 3)
      .split(RegExp(r'[/?#]'))
      .first;
  return host.isNotEmpty;
}

/// delta_v1 的纯校验边界；异常不携带正文，供本地写入、同步及恢复共用。
void validateMemoDelta(Object? value) {
  Never fail() => throw const FormatException('INVALID_MEMO_DELTA');
  if (value is! Map || value.keys.any((key) => key != 'ops')) fail();
  final ops = value['ops'];
  if (ops is! List || ops.isEmpty) fail();
  var images = 0;
  for (final op in ops) {
    if (op is! Map ||
        op.keys.any((key) => key != 'insert' && key != 'attributes')) {
      fail();
    }
    final insert = op['insert'];
    if (insert is Map) {
      // 图片引用只保存媒体标识与显示比例：不承载字节、地址或额外排版信息。
      if (insert.length != 1 ||
          memoImageRefOf(insert['memo_image']) == null ||
          op.containsKey('attributes')) {
        fail();
      }
      images++;
      if (images > memoImageLimit) fail();
      continue;
    }
    if (insert is! String || insert.isEmpty || !isWellFormedText(insert)) {
      fail();
    }
    if (!op.containsKey('attributes')) continue;
    final attributes = op['attributes'];
    if (attributes is! Map) fail();
    for (final key in attributes.keys) {
      final attribute = attributes[key];
      switch (key) {
        case 'bold' || 'italic' || 'underline' || 'strike' || 'code':
          if (attribute is! bool) fail();
        case 'link':
          if (attribute is! String || !isMemoLink(attribute)) fail();
        case 'color' || 'background':
          if (attribute is! String || !_memoColorValue.hasMatch(attribute)) {
            fail();
          }
        case 'size':
          if (attribute is! String || !memoTextSizes.contains(attribute)) {
            fail();
          }
        case 'header':
          if (attribute is! num || ![1, 2, 3].contains(attribute)) fail();
        case 'list':
          if (![
            'ordered',
            'bullet',
            'checked',
            'unchecked',
          ].contains(attribute)) {
            fail();
          }
        case 'indent':
          if (attribute is! num ||
              !attribute.isFinite ||
              attribute != attribute.truncateToDouble() ||
              attribute < 0 ||
              attribute > 5) {
            fail();
          }
        case 'align':
          if (!['left', 'center', 'right', 'justify'].contains(attribute)) {
            fail();
          }
        case 'blockquote':
          if (attribute is! bool) fail();
        case 'code-block':
          // Web 端 Quill 以 'plain' 表示无语法高亮的代码块，移动端写入布尔值。
          if (attribute != true && attribute != 'plain') fail();
        default:
          fail();
      }
    }
    // 与服务端一致，段落格式只作用于换行；标题、列表、引用与代码块互斥。
    if ([
          'header',
          'list',
          'indent',
          'align',
          'blockquote',
          'code-block',
        ].any(attributes.containsKey) &&
        !RegExp(r'^\n+$').hasMatch(insert)) {
      fail();
    }
    if ([
          'header',
          'list',
          'blockquote',
          'code-block',
        ].where(attributes.containsKey).length >
        1) {
      fail();
    }
  }
  // 正文始终以文字换行结束，图片引用不能成为最后一段。
  final last = ops.last as Map;
  final tail = last['insert'];
  if (tail is! String || !tail.endsWith('\n')) fail();
}

/// 读取图片 op 引用的媒体标识；非图片 op 返回 null。
String? memoImageIdOf(Object? op) {
  if (op is! Map) return null;
  final insert = op['insert'];
  if (insert is! Map) return null;
  return memoImageRefOf(insert['memo_image'])?.id;
}

/// 三种文档输出共用文字段和段落语义，终止换行不额外产生空段落。
sealed class MemoRun {
  const MemoRun();
}

class MemoTextRun extends MemoRun {
  final String text;
  final bool bold;
  final bool italic;
  final bool underline;
  final bool strike;
  final bool code;
  final String? link;
  final String? color;
  final String? background;
  final String? size;
  const MemoTextRun(
    this.text, {
    this.bold = false,
    this.italic = false,
    this.underline = false,
    this.strike = false,
    this.code = false,
    this.link,
    this.color,
    this.background,
    this.size,
  });
}

/// 正文中的一次图片引用；导出时按可承载的格式内嵌或降级为占位。
class MemoImageRun extends MemoRun {
  final String mediaId;
  const MemoImageRun(this.mediaId);
}

class MemoParagraph {
  final List<MemoRun> runs;
  final int? header;
  final String? list;
  final int indent;
  final String? align;
  final bool blockquote;
  final bool codeBlock;
  MemoParagraph(
    Iterable<MemoRun> runs, {
    this.header,
    this.list,
    this.indent = 0,
    this.align,
    this.blockquote = false,
    this.codeBlock = false,
  }) : runs = List.unmodifiable(runs);
  String get text =>
      runs.whereType<MemoTextRun>().map((run) => run.text).join();

  /// 段落是否只包含图片引用：导出时整段按图片处理。
  Iterable<String> get imageIds =>
      runs.whereType<MemoImageRun>().map((run) => run.mediaId);
}

/// 将单个文字操作的属性还原为导出共用的行内样式。
MemoTextRun _memoTextRun(String text, Map attributes) => MemoTextRun(
  text,
  bold: attributes['bold'] == true,
  italic: attributes['italic'] == true,
  underline: attributes['underline'] == true,
  strike: attributes['strike'] == true,
  code: attributes['code'] == true,
  link: attributes['link'] as String?,
  color: attributes['color'] as String?,
  background: attributes['background'] as String?,
  size: attributes['size'] as String?,
);

List<MemoParagraph> memoParagraphs(Object? body) {
  validateMemoDelta(body);
  final paragraphs = <MemoParagraph>[];
  var runs = <MemoRun>[];
  for (final op in (body as Map)['ops'] as List) {
    final imageId = memoImageIdOf(op);
    if (imageId != null) {
      runs.add(MemoImageRun(imageId));
      continue;
    }
    final attributes = (op['attributes'] as Map?) ?? const {};
    final pieces = (op['insert'] as String).split('\n');
    for (var index = 0; index < pieces.length; index++) {
      if (pieces[index].isNotEmpty) {
        runs.add(_memoTextRun(pieces[index], attributes));
      }
      if (index < pieces.length - 1) {
        paragraphs.add(
          MemoParagraph(
            runs,
            header: (attributes['header'] as num?)?.toInt(),
            list: attributes['list'] as String?,
            indent: (attributes['indent'] as num?)?.toInt() ?? 0,
            align: attributes['align'] as String?,
            blockquote: attributes['blockquote'] == true,
            codeBlock:
                attributes['code-block'] == true ||
                attributes['code-block'] == 'plain',
          ),
        );
        runs = [];
      }
    }
  }
  return List.unmodifiable(paragraphs);
}
