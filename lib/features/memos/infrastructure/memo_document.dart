import 'dart:typed_data';
import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:pdf/pdf.dart';
// 字体子集修复所需类型未由 pdf.dart 导出；锁定版本并用字体轮廓探针验证。
// ignore: implementation_imports
import 'package:pdf/src/pdf/format/array.dart';
// ignore: implementation_imports
import 'package:pdf/src/pdf/format/dict.dart';
// ignore: implementation_imports
import 'package:pdf/src/pdf/format/num.dart';
// ignore: implementation_imports
import 'package:pdf/src/pdf/obj/object_stream.dart';
import 'package:xml/xml.dart';
import 'package:flutter/widgets.dart' show Matrix4, StringCharacters;
import 'package:sesame_notes/data/models/memo_delta.dart';
import 'package:sesame_notes/data/models/memo.dart';
import 'memo_document_style.dart';

/// 导出时使用的图片字节与像素尺寸；抓取阶段统一加载，缺失时按占位处理。
class MemoDocumentMedia {
  final Uint8List bytes;
  final int width;
  final int height;
  final String extension;
  const MemoDocumentMedia({
    required this.bytes,
    required this.width,
    required this.height,
    required this.extension,
  });
}

/// 单篇笔记或多条账号记录共用不可变段落模型，交付前由调用方复核账号和目标。
class MemoDocument {
  final List<MemoParagraph> paragraphs;

  /// 正文引用的图片字节；没有对应项的引用在导出中降级为占位文字。
  final Map<String, MemoDocumentMedia> media;

  /// 将有序账号记录合并为一个文档，各格式使用完全相同的段落集合。
  MemoDocument.fromEntries(
    MemoBook book,
    List<MemoEntry> entries,
    String countLabel, {
    Map<String, MemoDocumentMedia> media = const {},
  }) : media = Map.unmodifiable(media),
       paragraphs = List.unmodifiable([
         MemoParagraph([MemoTextRun(book.name)], header: 1),
         MemoParagraph([MemoTextRun(countLabel)]),
         for (final entry in entries) ...[
           MemoParagraph([const MemoTextRun('────────────────')]),
           ...MemoDocument.fromEntry(book, entry).paragraphs,
         ],
       ]);

  MemoDocument({
    required String bookType,
    required Object body,
    this.media = const {},
  }) : paragraphs = memoParagraphs(body) {
    if (!['normal', 'credentials'].contains(bookType)) {
      throw const FormatException('MEMO_DOCUMENT_BOOK_TYPE');
    }
  }

  /// 账号卡转成带字段名的普通段落，三种阅读格式共用同一份内容。
  factory MemoDocument.fromEntry(
    MemoBook book,
    MemoEntry entry, {
    Map<String, MemoDocumentMedia> media = const {},
  }) => MemoDocument(
    bookType: book.type,
    media: media,
    body: entry.isCard
        ? {
            'ops': [
              if (entry.title.isNotEmpty) ...[
                {'insert': entry.title},
                {
                  'insert': '\n',
                  'attributes': {'header': 1},
                },
              ],
              for (final field in entry.fields)
                {'insert': '${field.label}：${field.value}\n'},
            ],
          }
        : entry.body!,
  );

  /// Markdown 源文保留空白；转义原文标点，格式标记仅由 writer 添加。
  String _markdownEscape(String text) => text.replaceAllMapped(
    RegExp(r'[\\`*_{}\[\]<>()#+\-.!|~&]'),
    (match) => '\\${match[0]}',
  );

  /// 行内代码用比内容更长的反引号围栏，首尾空白由 CommonMark 的剥层规则保留。
  String _markdownCodeSpan(String text) {
    var fenceLength = 1;
    for (final match in RegExp('`+').allMatches(text)) {
      if (match[0]!.length >= fenceLength) fenceLength = match[0]!.length + 1;
    }
    final fence = '`' * fenceLength;
    final pad =
        text.startsWith('`') ||
        text.endsWith('`') ||
        text.startsWith(' ') ||
        text.endsWith(' ') ||
        text.trim().isEmpty;
    return pad ? '$fence $text $fence' : '$fence$text$fence';
  }

  /// 链接地址中的括号与尖括号先编码，避免破坏 Markdown 链接边界。
  String _markdownLinkUrl(String url) => url
      .replaceAll('(', '%28')
      .replaceAll(')', '%29')
      .replaceAll('<', '%3C')
      .replaceAll('>', '%3E');

  /// Markdown 只输出可表达的样式：加粗、斜体、删除线、行内代码与链接。
  String _markdownInline(MemoTextRun run) {
    if (run.code) return _markdownCodeSpan(run.text);
    final escaped = _markdownEscape(run.text);
    if (escaped.trim().isEmpty) return escaped;
    // 首尾空白留在标记外，避免 Markdown 把定界符当作普通文本。
    final match = RegExp(r'^(\s*)([\s\S]*?)(\s*)$').firstMatch(escaped)!;
    var body = match[2]!;
    if (run.bold) body = '**$body**';
    if (run.italic) body = '*$body*';
    if (run.strike) body = '~~$body~~';
    final styled = '${match[1]}$body${match[3]}';
    return run.link == null
        ? styled
        : '[$styled](${_markdownLinkUrl(run.link!)})';
  }

  /// 连续代码块合并为一个围栏块，围栏长度大于内容中最长的反引号串。
  String _markdownCodeFence(List<MemoParagraph> paragraphs, int start) {
    var longest = 2;
    for (
      var index = start;
      index < paragraphs.length && paragraphs[index].codeBlock;
      index++
    ) {
      for (final match in RegExp('`+').allMatches(paragraphs[index].text)) {
        if (match[0]!.length > longest) longest = match[0]!.length;
      }
    }
    return '`' * (longest + 1);
  }

  /// Markdown 输出；无法用 Markdown 表达的样式直接丢弃，不改写正文。
  String markdown() {
    final out = StringBuffer();
    final counters = List.filled(6, 0);
    var previousWasList = false;
    String? codeFence;
    var codeOpen = false;
    for (var index = 0; index < paragraphs.length; index++) {
      final paragraph = paragraphs[index];
      if (paragraph.codeBlock) {
        if (previousWasList) {
          out.writeln();
          previousWasList = false;
        }
        if (!codeOpen) {
          codeFence = _markdownCodeFence(paragraphs, index);
          out.writeln(codeFence);
          codeOpen = true;
        }
        out.writeln(paragraph.text);
        final continues =
            index + 1 < paragraphs.length && paragraphs[index + 1].codeBlock;
        if (!continues) {
          out.writeln(codeFence);
          out.writeln();
          codeFence = null;
          codeOpen = false;
        }
        continue;
      }
      if (previousWasList && paragraph.list == null) out.writeln();
      previousWasList = paragraph.list != null;
      var content = paragraph.runs.map((run) {
        // Markdown 单文件无法内嵌图片，保留可读占位；导出前由界面提示不包含图片。
        if (run is MemoImageRun) return '[图片]';
        return _markdownInline(run as MemoTextRun);
      }).join();
      final prefix = switch (paragraph.list) {
        'ordered' => '${++counters[paragraph.indent]}. ',
        'bullet' => '- ',
        'checked' => '- [x] ',
        'unchecked' => '- [ ] ',
        _ => '',
      };
      if (paragraph.list != 'ordered') counters[paragraph.indent] = 0;
      for (var depth = paragraph.indent + 1; depth < counters.length; depth++) {
        counters[depth] = 0;
      }
      final heading = paragraph.header == null
          ? ''
          : '${'#' * paragraph.header!} ';
      // 空段落用 CommonMark 原生 HTML 换行保留；开头空白避免被解析成代码块。
      if (paragraph.list == null && paragraph.header == null) {
        content = content.replaceFirstMapped(
          RegExp(r'^[ \t]+'),
          (m) => m[0]!.codeUnits.map((c) => '&#$c;').join(),
        );
      }
      if (paragraph.text.isEmpty &&
          paragraph.imageIds.isEmpty &&
          paragraph.list == null &&
          !paragraph.blockquote) {
        content = '<br>';
      }
      if (paragraph.blockquote) {
        out.writeln('> $content');
        // 连续引用行之间不留空行，引用结束后恢复段落间距。
        final continues =
            index + 1 < paragraphs.length && paragraphs[index + 1].blockquote;
        if (!continues) out.writeln();
        continue;
      }
      if (paragraph.list == null && paragraph.indent > 0) {
        out.writeln(
          '<div style="margin-left:${paragraph.indent * MemoDocumentStyle.indentEm}em">\n\n$heading$content\n\n</div>\n',
        );
        continue;
      }
      out.writeln(
        '${paragraph.list == null ? '' : '    ' * paragraph.indent}$prefix$heading$content',
      );
      if (paragraph.list == null) out.writeln();
    }
    return out.toString();
  }

  /// 固定 OOXML 容器，文字中的制表符与换行使用 Word 的实际节点。
  Uint8List docx() {
    const ns = 'http://schemas.openxmlformats.org/wordprocessingml/2006/main';
    const drawingNs =
        'http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing';
    const mainNs = 'http://schemas.openxmlformats.org/drawingml/2006/main';
    const pictureNs =
        'http://schemas.openxmlformats.org/drawingml/2006/picture';
    const officeRelNs =
        'http://schemas.openxmlformats.org/officeDocument/2006/relationships';
    final xml = XmlBuilder();
    void element(String name, void Function() child) =>
        xml.element('w:$name', nest: child);

    /// 超链接按地址去重，文档关系在正文生成后统一追加。
    final links = <String, String>{};
    String linkId(String url) =>
        links.putIfAbsent(url, () => 'rIdLink${links.length + 1}');
    String escapeAttribute(String value) => value
        .replaceAll('&', '&amp;')
        .replaceAll('"', '&quot;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;');
    void run(MemoTextRun run, {bool codeBlock = false}) {
      if (run.text.runes.any(
        (c) =>
            (c < 32 && c != 9 && c != 10 && c != 13) ||
            c == 0xfffe ||
            c == 0xffff,
      )) {
        throw const FormatException('MEMO_DOCX_UNREPRESENTABLE_CHARACTER');
      }
      void content() => element('r', () {
        final code = run.code || codeBlock;
        final color =
            run.color ??
            (run.link != null ? MemoDocumentStyle.linkColor : null);
        final size = run.size == null
            ? null
            : (double.parse(run.size!) * 1.5).round();
        if (code ||
            run.bold ||
            run.italic ||
            run.strike ||
            run.underline ||
            run.link != null ||
            color != null ||
            size != null ||
            run.background != null) {
          element('rPr', () {
            // Word 属性按固定顺序输出，覆盖字体、字形、颜色、字号和底纹。
            if (code) {
              xml.element(
                'w:rFonts',
                attributes: {
                  'w:ascii': MemoDocumentStyle.codeFontFamily,
                  'w:hAnsi': MemoDocumentStyle.codeFontFamily,
                  'w:eastAsia': MemoDocumentStyle.codeFontFamily,
                },
              );
            }
            if (run.bold) xml.element('w:b');
            if (run.italic) xml.element('w:i');
            if (run.strike) xml.element('w:strike');
            if (color != null) {
              xml.element(
                'w:color',
                attributes: {'w:val': color.replaceFirst('#', '')},
              );
            }
            if (size != null) {
              xml.element('w:sz', attributes: {'w:val': '$size'});
              xml.element('w:szCs', attributes: {'w:val': '$size'});
            }
            // 链接沿用编辑器的下划线语义，显式下划线追加同一属性。
            if (run.underline || run.link != null) {
              xml.element('w:u', attributes: {'w:val': 'single'});
            }
            if (run.background != null) {
              xml.element(
                'w:shd',
                attributes: {
                  'w:val': 'clear',
                  'w:color': 'auto',
                  'w:fill': run.background!.replaceFirst('#', ''),
                },
              );
            }
          });
        }
        final pieces = run.text.split(RegExp(r'(\t|\n|\r)'));
        var offset = 0;
        for (final piece in pieces) {
          if (piece.isNotEmpty) {
            xml.element(
              'w:t',
              attributes: {'xml:space': 'preserve'},
              nest: piece,
            );
          }
          offset += piece.length;
          if (offset < run.text.length) {
            xml.element(run.text[offset] == '\t' ? 'w:tab' : 'w:br');
            offset++;
          }
        }
      });
      final link = run.link;
      if (link == null) {
        content();
        return;
      }
      xml.element(
        'w:hyperlink',
        attributes: {'r:id': linkId(link), 'w:history': '1'},
        nest: content,
      );
    }

    // 图片按出现顺序生成固定媒体部件与关系，同一标识复用同一部件。
    final imageParts = <String, ({String path, String relationship})>{};
    var nextImage = 1;
    void imageRun(MemoImageRun image) {
      final media = this.media[image.mediaId];
      // 字节缺失或格式 Word 不支持时保留可读占位，不生成损坏的图片关系。
      if (media == null || !['png', 'jpg'].contains(media.extension)) {
        run(const MemoTextRun('[图片]'));
        return;
      }
      final part = imageParts.putIfAbsent(image.mediaId, () {
        final index = nextImage++;
        return (
          path: 'word/media/image$index.${media.extension}',
          relationship: 'rIdImage$index',
        );
      });
      final naturalWidth = media.width * 9525.0;
      final naturalHeight = media.height * 9525.0;
      final contentWidth =
          (PdfPageFormat.a4.width - MemoDocumentStyle.pageMargin * 2) * 12700;
      final contentHeight =
          (PdfPageFormat.a4.height - MemoDocumentStyle.pageMargin * 2) * 12700;
      final scale = <double>[
        1,
        contentWidth / naturalWidth,
        contentHeight / naturalHeight,
      ].reduce((a, b) => a < b ? a : b);
      final width = (naturalWidth * scale).round();
      final height = (naturalHeight * scale).round();
      final docPrId = nextImage;
      xml.element(
        'w:r',
        nest: () {
          xml.element(
            'w:drawing',
            nest: () {
              xml.element(
                'wp:inline',
                namespaces: {'wp': drawingNs, 'a': mainNs, 'pic': pictureNs},
                nest: () {
                  xml.element(
                    'wp:extent',
                    attributes: {'cx': '$width', 'cy': '$height'},
                  );
                  xml.element(
                    'wp:docPr',
                    attributes: {'id': '$docPrId', 'name': '图片 $docPrId'},
                  );
                  xml.element(
                    'a:graphic',
                    nest: () {
                      xml.element(
                        'a:graphicData',
                        attributes: {
                          'uri':
                              'http://schemas.openxmlformats.org/drawingml/2006/picture',
                        },
                        nest: () {
                          xml.element(
                            'pic:pic',
                            nest: () {
                              xml.element(
                                'pic:nvPicPr',
                                nest: () {
                                  xml.element(
                                    'pic:cNvPr',
                                    attributes: {
                                      'id': '$docPrId',
                                      'name':
                                          'image$docPrId.${media.extension}',
                                    },
                                  );
                                  xml.element('pic:cNvPicPr');
                                },
                              );
                              xml.element(
                                'pic:blipFill',
                                nest: () {
                                  xml.element(
                                    'a:blip',
                                    attributes: {'r:embed': part.relationship},
                                    namespaces: {'r': officeRelNs},
                                  );
                                  xml.element(
                                    'a:stretch',
                                    nest: () {
                                      xml.element('a:fillRect');
                                    },
                                  );
                                },
                              );
                              xml.element(
                                'pic:spPr',
                                nest: () {
                                  xml.element(
                                    'a:xfrm',
                                    nest: () {
                                      xml.element(
                                        'a:off',
                                        attributes: {'x': '0', 'y': '0'},
                                      );
                                      xml.element(
                                        'a:ext',
                                        attributes: {
                                          'cx': '$width',
                                          'cy': '$height',
                                        },
                                      );
                                    },
                                  );
                                  xml.element(
                                    'a:prstGeom',
                                    attributes: {'prst': 'rect'},
                                    nest: () {
                                      xml.element('a:avLst');
                                    },
                                  );
                                },
                              );
                            },
                          );
                        },
                      );
                    },
                  );
                },
              );
            },
          );
        },
      );
    }

    final orderedIds = List<int?>.filled(6, null);
    final usedOrderedIds = <int>[];
    var nextOrderedId = 3;
    void paragraph(MemoParagraph p) {
      if (p.list == 'ordered' && orderedIds[p.indent] == null) {
        orderedIds[p.indent] = nextOrderedId++;
        usedOrderedIds.add(orderedIds[p.indent]!);
      } else if (p.list != 'ordered') {
        orderedIds[p.indent] = null;
      }
      for (var depth = p.indent + 1; depth < orderedIds.length; depth++) {
        orderedIds[depth] = null;
      }
      element('p', () {
        element('pPr', () {
          if (p.header != null) {
            xml.element(
              'w:pStyle',
              attributes: {'w:val': 'Heading${p.header}'},
            );
          }
          if (p.list != null) {
            element('numPr', () {
              xml.element('w:ilvl', attributes: {'w:val': '${p.indent}'});
              xml.element(
                'w:numId',
                attributes: {
                  'w:val': p.list == 'ordered'
                      ? '${orderedIds[p.indent]}'
                      : '2',
                },
              );
            });
          }
          if (p.blockquote) {
            element(
              'pBdr',
              () => xml.element(
                'w:left',
                attributes: {
                  'w:val': 'single',
                  'w:sz': '12',
                  'w:space': '8',
                  'w:color': MemoDocumentStyle.quoteBorder,
                },
              ),
            );
          }
          if (p.codeBlock) {
            xml.element(
              'w:shd',
              attributes: {
                'w:val': 'clear',
                'w:color': 'auto',
                'w:fill': MemoDocumentStyle.codeBackground,
              },
            );
            // 代码行之间保持紧凑，避免段后间距把连续背景切成多条。
            xml.element(
              'w:spacing',
              attributes: {'w:before': '0', 'w:after': '0'},
            );
          }
          final left =
              (p.blockquote ? 720 : 0) +
              (p.list == null && p.indent > 0
                  ? (p.indent * MemoDocumentStyle.indent * 20).round()
                  : 0);
          if (left > 0) {
            xml.element('w:ind', attributes: {'w:left': '$left'});
          }
          // 对齐在 Word 中独立于段落类型，justify 对应两端对齐。
          final align = switch (p.align) {
            'center' => 'center',
            'right' => 'right',
            'justify' => 'both',
            _ => null,
          };
          if (align != null) {
            xml.element('w:jc', attributes: {'w:val': align});
          }
        });
        if (p.list == 'checked' || p.list == 'unchecked') {
          run(MemoTextRun(p.list == 'checked' ? '[x] ' : '[ ] '));
        }
        for (final r in p.runs) {
          if (r is MemoTextRun) {
            run(r, codeBlock: p.codeBlock);
          } else if (r is MemoImageRun) {
            imageRun(r);
          }
        }
      });
    }

    xml.element(
      'w:document',
      namespaces: {
        ns: 'w',
        officeRelNs: 'r',
        drawingNs: 'wp',
        mainNs: 'a',
        pictureNs: 'pic',
      },
      nest: () => element('body', () {
        for (final p in paragraphs) {
          paragraph(p);
        }
        element('sectPr', () {
          xml.element(
            'w:pgSz',
            attributes: {
              'w:w': '${(PdfPageFormat.a4.width * 20).round()}',
              'w:h': '${(PdfPageFormat.a4.height * 20).round()}',
            },
          );
          xml.element(
            'w:pgMar',
            attributes: {
              for (final side in ['top', 'right', 'bottom', 'left'])
                'w:$side': '${(MemoDocumentStyle.pageMargin * 20).round()}',
            },
          );
        });
      }),
    );
    final numbering = XmlBuilder();
    numbering.element(
      'w:numbering',
      namespaces: {ns: 'w'},
      nest: () {
        for (var type = 1; type <= 2; type++) {
          numbering.element(
            'w:abstractNum',
            attributes: {'w:abstractNumId': '$type'},
            nest: () {
              for (var level = 0; level <= 5; level++) {
                numbering.element(
                  'w:lvl',
                  attributes: {'w:ilvl': '$level'},
                  nest: () {
                    numbering.element('w:start', attributes: {'w:val': '1'});
                    numbering.element(
                      'w:numFmt',
                      attributes: {'w:val': type == 1 ? 'decimal' : 'bullet'},
                    );
                    numbering.element(
                      'w:lvlText',
                      attributes: {'w:val': type == 1 ? '%${level + 1}.' : '•'},
                    );
                    numbering.element(
                      'w:pPr',
                      nest: () => numbering.element(
                        'w:ind',
                        attributes: {
                          'w:left':
                              '${((level + 1) * MemoDocumentStyle.indent * 20).round()}',
                          'w:hanging':
                              '${(MemoDocumentStyle.listHanging * 20).round()}',
                        },
                      ),
                    );
                  },
                );
              }
            },
          );
        }
        numbering.element(
          'w:num',
          attributes: {'w:numId': '2'},
          nest: () =>
              numbering.element('w:abstractNumId', attributes: {'w:val': '2'}),
        );
        for (final id in usedOrderedIds) {
          numbering.element(
            'w:num',
            attributes: {'w:numId': '$id'},
            nest: () {
              numbering.element('w:abstractNumId', attributes: {'w:val': '1'});
              for (var level = 0; level <= 5; level++) {
                numbering.element(
                  'w:lvlOverride',
                  attributes: {'w:ilvl': '$level'},
                  nest: () => numbering.element(
                    'w:startOverride',
                    attributes: {'w:val': '1'},
                  ),
                );
              }
            },
          );
        }
      },
    );
    final styles =
        '<w:styles xmlns:w="$ns">'
        '<w:docDefaults><w:rPrDefault><w:rPr>'
        '<w:rFonts w:ascii="${MemoDocumentStyle.fontFamily}" w:hAnsi="${MemoDocumentStyle.fontFamily}" w:eastAsia="${MemoDocumentStyle.fontFamily}"/>'
        '<w:sz w:val="${(MemoDocumentStyle.bodySize * 2).round()}"/>'
        '<w:color w:val="${MemoDocumentStyle.textColor}"/>'
        '</w:rPr></w:rPrDefault><w:pPrDefault><w:pPr>'
        '<w:spacing w:before="0" w:after="${(MemoDocumentStyle.paragraphSpacing * 20).round()}" w:line="${(MemoDocumentStyle.lineHeight * 240).round()}" w:lineRule="auto"/>'
        '</w:pPr></w:pPrDefault></w:docDefaults>'
        '${[1, 2, 3].map((n) => '<w:style w:type="paragraph" w:styleId="Heading$n"><w:name w:val="heading $n"/><w:rPr><w:b/><w:sz w:val="${(MemoDocumentStyle.headingSizes[n - 1] * 2).round()}"/></w:rPr></w:style>').join()}'
        '</w:styles>';
    final archive = Archive();
    final parts = <String, String>{
      '[Content_Types].xml':
          '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
          '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
          '<Default Extension="xml" ContentType="application/xml"/>'
          '${['png', if (imageParts.values.any((part) => part.path.endsWith('.jpg'))) 'jpg'].map((ext) => '<Default Extension="$ext" ContentType="image/${ext == 'jpg' ? 'jpeg' : ext}"/>').join()}'
          '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
          '<Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>'
          '<Override PartName="/word/numbering.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.numbering+xml"/>'
          '</Types>',
      '_rels/.rels':
          '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/></Relationships>',
      'word/_rels/document.xml.rels':
          '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
          '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>'
          '<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/numbering" Target="numbering.xml"/>'
          '${imageParts.values.map((part) => '<Relationship Id="${part.relationship}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/${part.path.split('/').last}"/>').join()}'
          '${links.entries.map((entry) => '<Relationship Id="${entry.value}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/hyperlink" Target="${escapeAttribute(entry.key)}" TargetMode="External"/>').join()}'
          '</Relationships>',
      'word/document.xml': xml.buildDocument().toXmlString(),
      'word/styles.xml': styles,
      'word/numbering.xml': numbering.buildDocument().toXmlString(),
    };
    for (final part in parts.entries) {
      // ZIP 长度按 UTF-8 字节计，archive 3 的 string 构造器会截断多字节正文。
      final bytes = utf8.encode(part.value);
      archive.addFile(ArchiveFile(part.key, bytes.length, bytes));
    }
    for (final entry in imageParts.entries) {
      final media = this.media[entry.key]!;
      archive.addFile(
        ArchiveFile(entry.value.path, media.bytes.length, media.bytes),
      );
    }
    return Uint8List.fromList(ZipEncoder().encode(archive)!);
  }

  /// 按字素测量并分页，低层文字操作保留空格，支持行内样式、段落对齐与链接注解。
  Future<Uint8List> pdf(ByteData normalData, ByteData emojiData) async {
    final document = PdfDocument();
    final normal = _MemoPdfFont(document, normalData);
    final emoji = _MemoPdfFont(document, emojiData);
    final fonts = [normal, emoji];
    // 同一图片在整篇中只嵌入一次，重复引用复用同一对象。
    final images = <String, PdfImage>{};
    final pageWidth = PdfPageFormat.a4.width;
    final pageHeight = PdfPageFormat.a4.height;
    final margin = MemoDocumentStyle.pageMargin;
    final counters = List.filled(6, 0);
    var page = PdfPage(document, pageFormat: PdfPageFormat.a4);
    var canvas = page.getGraphics();
    var y = pageHeight - margin;

    PdfColor colorOf(String? hex) =>
        PdfColor.fromHex(hex ?? MemoDocumentStyle.textColor);

    /// 选择能覆盖整个字素的字体；缺少字形时明确失败而不是输出空白。
    _MemoPdfFont fontOf(String cluster) {
      final font = fonts.firstWhere(
        (candidate) =>
            cluster.runes.every(candidate.font.charToGlyphIndexMap.containsKey),
        orElse: () => normal,
      );
      if (cluster.runes.any(
        (code) => !font.font.charToGlyphIndexMap.containsKey(code),
      )) {
        throw const FormatException('MEMO_PDF_MISSING_GLYPH');
      }
      return font;
    }

    void newPage() {
      page = PdfPage(document, pageFormat: PdfPageFormat.a4);
      canvas = page.getGraphics();
      y = pageHeight - margin;
    }

    /// 逐簇绘制一行，背景、下划线、删除线、斜体与链接注解共用同一次定位。
    void drawLine(
      MemoParagraph paragraph,
      _MemoPdfLine line,
      double left, {
      required bool last,
      required bool advanceWhenEmpty,
    }) {
      final height = line.height;
      if (line.clusters.isEmpty && !advanceWhenEmpty) return;
      if (y < margin + height) newPage();
      final justify =
          paragraph.align == 'justify' && !last && line.clusters.length > 1;
      final extra = justify
          ? (line.maxWidth - line.width) / (line.clusters.length - 1)
          : 0.0;
      var x = left;
      if (!justify) {
        switch (paragraph.align) {
          case 'center':
            x += (line.maxWidth - line.width) / 2;
          case 'right':
            x += line.maxWidth - line.width;
        }
      }
      if (paragraph.codeBlock) {
        canvas.setColor(PdfColor.fromHex(MemoDocumentStyle.codeBackground));
        canvas.drawRect(
          left - 4,
          y - height * 0.28,
          line.maxWidth + 8,
          height * 1.06,
        );
        canvas.fillPath();
      }
      if (paragraph.blockquote) {
        canvas.setColor(PdfColor.fromHex(MemoDocumentStyle.quoteBorder));
        canvas.drawRect(
          left - MemoDocumentStyle.quoteIndent + 4,
          y - height * 0.28,
          MemoDocumentStyle.quoteBarWidth,
          height * 1.06,
        );
        canvas.fillPath();
      }
      String? link;
      var linkStart = 0.0;
      var linkEnd = 0.0;
      var linkSize = 0.0;
      void flushLink() {
        if (link == null) return;
        PdfAnnot(
          page,
          PdfAnnotUrlLink(
            rect: PdfRect.fromLBRT(
              linkStart,
              y - linkSize * 0.28,
              linkEnd,
              y + linkSize * 0.82,
            ),
            url: link!,
          ),
        );
        link = null;
      }

      for (final cluster in line.clusters) {
        if (cluster.background != null) {
          canvas.setColor(cluster.background!);
          canvas.drawRect(
            x,
            y - cluster.size * 0.28,
            cluster.width,
            cluster.size * 1.1,
          );
          canvas.fillPath();
        }
        canvas.setLineWidth(MemoDocumentStyle.boldStroke);
        canvas.setColor(cluster.color);
        final drawX = cluster.code
            ? x + (cluster.width - cluster.glyphWidth) / 2
            : x;
        if (cluster.italic) {
          // 字体没有独立斜体字形时，按基线做水平错切模拟斜体。
          canvas.saveContext();
          canvas.setTransform(
            Matrix4.identity()
              ..setEntry(0, 1, 0.21)
              ..setEntry(0, 3, -0.21 * y),
          );
          canvas.drawString(
            cluster.font,
            cluster.size,
            cluster.text,
            drawX,
            y,
            mode: cluster.bold || paragraph.header != null
                ? PdfTextRenderingMode.fillAndStroke
                : PdfTextRenderingMode.fill,
          );
          canvas.restoreContext();
        } else {
          canvas.drawString(
            cluster.font,
            cluster.size,
            cluster.text,
            drawX,
            y,
            mode: cluster.bold || paragraph.header != null
                ? PdfTextRenderingMode.fillAndStroke
                : PdfTextRenderingMode.fill,
          );
        }
        if (cluster.underline) {
          canvas.setColor(cluster.color);
          canvas.setLineWidth(cluster.size * 0.05);
          canvas.drawLine(
            x,
            y - cluster.size * 0.12,
            x + cluster.width,
            y - cluster.size * 0.12,
          );
          canvas.strokePath();
        }
        if (cluster.strike) {
          canvas.setColor(cluster.color);
          canvas.setLineWidth(cluster.size * 0.05);
          canvas.drawLine(
            x,
            y + cluster.size * 0.3,
            x + cluster.width,
            y + cluster.size * 0.3,
          );
          canvas.strokePath();
        }
        if (cluster.link != null) {
          if (link != cluster.link) {
            flushLink();
            link = cluster.link;
            linkStart = x;
          }
          linkEnd = x + cluster.width;
          linkSize = cluster.size;
        } else {
          flushLink();
        }
        x += cluster.width + extra;
      }
      flushLink();
      y -= height;
    }

    void draw(MemoParagraph p) {
      final baseSize = p.header == null
          ? MemoDocumentStyle.bodySize
          : MemoDocumentStyle.headingSizes[p.header! - 1];
      final left =
          margin +
          p.indent * MemoDocumentStyle.indent +
          (p.blockquote ? MemoDocumentStyle.quoteIndent : 0);
      final lineWidth = pageWidth - margin - left;
      var line = _MemoPdfLine(maxWidth: lineWidth, fallbackSize: baseSize);

      void flush({required bool last, bool advanceWhenEmpty = true}) {
        drawLine(p, line, left, last: last, advanceWhenEmpty: advanceWhenEmpty);
        line = _MemoPdfLine(maxWidth: lineWidth, fallbackSize: baseSize);
      }

      void addText(String text, MemoTextRun style) {
        if (text.isEmpty) return;
        final size = style.size == null
            ? baseSize
            : double.parse(style.size!) * MemoDocumentStyle.pixelToPoint;
        final code = style.code || p.codeBlock;
        final color = colorOf(
          style.color ??
              (style.link != null ? MemoDocumentStyle.linkColor : null),
        );
        final background = style.background != null
            ? colorOf(style.background)
            : code
            ? colorOf(MemoDocumentStyle.codeBackground)
            : null;
        for (final cluster in text.characters) {
          final font = fontOf(cluster);
          final glyphWidth = font.stringMetrics(cluster).advanceWidth * size;
          // 代码按固定字宽排版：CJK/表情占一个字宽，其余占 0.6 字宽。
          final wide =
              cluster.runes.any((rune) => rune > 0x2e7f) ||
              cluster.runes.length > 1;
          final width = code ? size * (wide ? 1.0 : 0.6) : glyphWidth;
          if (line.clusters.isNotEmpty && line.width + width > line.maxWidth) {
            flush(last: false);
          }
          line.clusters.add(
            _MemoPdfCluster(
              text: cluster,
              font: font,
              size: size,
              bold: style.bold,
              italic: style.italic,
              underline: style.underline || style.link != null,
              strike: style.strike,
              code: code,
              color: color,
              background: background,
              link: style.link,
              width: width,
              glyphWidth: glyphWidth,
            ),
          );
          line.width += width;
        }
      }

      final prefix = switch (p.list) {
        'ordered' => '${++counters[p.indent]}. ',
        'bullet' => '• ',
        'checked' => '[x] ',
        'unchecked' => '[ ] ',
        _ => '',
      };
      if (p.list != 'ordered') counters[p.indent] = 0;
      for (var depth = p.indent + 1; depth < counters.length; depth++) {
        counters[depth] = 0;
      }
      if (prefix.isNotEmpty) addText(prefix, MemoTextRun(prefix));
      for (final run in p.runs) {
        if (run is MemoTextRun) {
          addText(run.text, run);
          continue;
        }
        final image = run as MemoImageRun;
        flush(last: true, advanceWhenEmpty: false);
        final media = this.media[image.mediaId];
        // 字节缺失或格式不受支持时按与 DOCX 一致的占位文字绘制。
        if (media == null || !['png', 'jpg'].contains(media.extension)) {
          addText('[图片]', const MemoTextRun('[图片]'));
          flush(last: true);
          continue;
        }
        final maxWidth = pageWidth - margin - left;
        final scale = media.width > maxWidth ? maxWidth / media.width : 1.0;
        final width = media.width * scale;
        final height = media.height * scale;
        // 图片整体放不下时先换页，避免跨页裁切。
        if (y - height < margin + baseSize * MemoDocumentStyle.lineHeight) {
          newPage();
        }
        try {
          final pdfImage = images.putIfAbsent(
            image.mediaId,
            () => PdfImage.file(document, bytes: media.bytes),
          );
          canvas.drawImage(pdfImage, left, y - height, width, height);
        } catch (_) {
          // 图片解码失败不阻断整篇导出，正文与占位继续输出。
          addText('[图片]', const MemoTextRun('[图片]'));
          flush(last: true);
          continue;
        }
        y -= height;
      }
      flush(last: true);
      if (!p.codeBlock) y -= MemoDocumentStyle.paragraphSpacing;
    }

    for (final p in paragraphs) {
      draw(p);
    }
    return document.save();
  }
}

/// PDF 行内排版单元：同一字素共享字体、字号与全部行内样式。
class _MemoPdfCluster {
  _MemoPdfCluster({
    required this.text,
    required this.font,
    required this.size,
    required this.bold,
    required this.italic,
    required this.underline,
    required this.strike,
    required this.code,
    required this.color,
    required this.background,
    required this.link,
    required this.width,
    required this.glyphWidth,
  });
  final String text;
  final _MemoPdfFont font;
  final double size;
  final bool bold;
  final bool italic;
  final bool underline;
  final bool strike;
  final bool code;
  final PdfColor color;
  final PdfColor? background;
  final String? link;
  final double width;
  final double glyphWidth;
}

/// PDF 中尚未交付的一行字素，宽度与高度在换行时确定。
class _MemoPdfLine {
  _MemoPdfLine({required this.maxWidth, required this.fallbackSize});
  final double maxWidth;
  final double fallbackSize;
  final clusters = <_MemoPdfCluster>[];
  double width = 0;
  double get height {
    var largest = fallbackSize;
    for (final cluster in clusters) {
      if (cluster.size > largest) largest = cluster.size;
    }
    return largest * MemoDocumentStyle.lineHeight;
  }
}

/// 修正 pdf 3.12 的重复字形子集与补充平面映射，不修改包缓存。
class _MemoPdfFont extends PdfTtfFont {
  _MemoPdfFont(super.document, super.data) {
    _glyphMap = PdfObjectStream(pdfDocument, isBinary: true);
    for (final code in [9, 10, 13]) {
      font.charToGlyphIndexMap[code] = font.charToGlyphIndexMap[32]!;
    }
  }
  late final PdfObjectStream _glyphMap;
  @override
  PdfFontMetrics glyphMetrics(int code) =>
      code == 10 || code == 13 ? PdfFontMetrics.zero : super.glyphMetrics(code);
  @override
  void prepare() {
    final codes = List<int>.of(unicodeCMap.cmap);
    final uniqueCodes = <int>[];
    final glyphIds = <int, int>{};
    final mapping = ByteData(codes.length * 2);
    for (var index = 0; index < codes.length; index++) {
      final glyph = font.charToGlyphIndexMap[codes[index]] ?? 0;
      final subset = glyphIds.putIfAbsent(glyph, () {
        uniqueCodes.add(
          glyph == font.charToGlyphIndexMap[32] ? 32 : codes[index],
        );
        return uniqueCodes.length - 1;
      });
      mapping.setUint16(index * 2, subset);
    }
    unicodeCMap.cmap
      ..clear()
      ..addAll(uniqueCodes);
    super.prepare();
    unicodeCMap.cmap
      ..clear()
      ..addAll(codes);
    _glyphMap.buf.putBytes(mapping.buffer.asUint8List());
    final descendant =
        (params['/DescendantFonts'] as PdfArray).values.single as PdfDict;
    descendant['/CIDToGIDMap'] = _glyphMap.ref();
    widthsObject.params.values
      ..clear()
      ..addAll(
        codes.map(
          (code) => PdfNum((glyphMetrics(code).advanceWidth * 1000).toInt()),
        ),
      );
    for (var index = 0; index < unicodeCMap.cmap.length; index++) {
      final code = unicodeCMap.cmap[index];
      if (code > 0xffff && code <= 0x10ffff) {
        final units = String.fromCharCode(code).codeUnits;
        unicodeCMap.cmap[index] = (units[0] << 16) | units[1];
      }
    }
  }
}
