import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/data/models/memo_delta.dart';
import 'package:sesame_notes/features/memos/infrastructure/memo_document.dart';
import 'package:sesame_notes/features/memos/infrastructure/memo_image.dart';

/// 一段覆盖全部新增格式的正文，四种导出共用同一份内容模型。
Map<String, Object> _body() => {
  'ops': [
    {'insert': '标题'},
    {
      'insert': '\n',
      'attributes': {'header': 1, 'align': 'center'},
    },
    {
      'insert': '加粗',
      'attributes': {'bold': true},
    },
    {
      'insert': '斜体',
      'attributes': {'italic': true},
    },
    {
      'insert': '下划线',
      'attributes': {'underline': true},
    },
    {
      'insert': '删除线',
      'attributes': {'strike': true},
    },
    {
      'insert': '行内代码',
      'attributes': {'code': true},
    },
    {
      'insert': '红字',
      'attributes': {'color': '#D93025'},
    },
    {
      'insert': '黄底',
      'attributes': {'background': '#FFF59D'},
    },
    {
      'insert': '大字',
      'attributes': {'size': '24'},
    },
    {
      'insert': '链接',
      'attributes': {'link': 'https://example.com/a?b=1&c=2'},
    },
    {'insert': '\n'},
    {'insert': '引用'},
    {
      'insert': '\n',
      'attributes': {'blockquote': true, 'align': 'right'},
    },
    {'insert': 'code line'},
    {
      'insert': '\n',
      'attributes': {'code-block': true},
    },
    {'insert': 'x = 1'},
    {
      'insert': '\n',
      'attributes': {'code-block': true},
    },
  ],
};

/// 从生成的 ZIP 中读取指定文本部件。
String _zipText(Uint8List bytes, String name) {
  final archive = ZipDecoder().decodeBytes(bytes);
  return utf8.decode(
    archive.files.firstWhere((file) => file.name == name).content as List<int>,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('段落模型还原行内样式与段落语义', () {
    final paragraphs = memoParagraphs(_body());
    expect(paragraphs[0].header, 1);
    expect(paragraphs[0].align, 'center');
    final runs = paragraphs[1].runs.whereType<MemoTextRun>().toList();
    expect(runs[0].bold, isTrue);
    expect(runs[1].italic, isTrue);
    expect(runs[2].underline, isTrue);
    expect(runs[3].strike, isTrue);
    expect(runs[4].code, isTrue);
    expect(runs[5].color, '#D93025');
    expect(runs[6].background, '#FFF59D');
    expect(runs[7].size, '24');
    expect(runs[8].link, 'https://example.com/a?b=1&c=2');
    expect(paragraphs[2].blockquote, isTrue);
    expect(paragraphs[2].align, 'right');
    expect(paragraphs[3].codeBlock, isTrue);
    expect(paragraphs[4].codeBlock, isTrue);
  });

  test('Web 代码块语言标记按代码块处理', () {
    final paragraphs = memoParagraphs({
      'ops': [
        {'insert': 'x'},
        {
          'insert': '\n',
          'attributes': {'code-block': 'plain'},
        },
      ],
    });
    expect(paragraphs.single.codeBlock, isTrue);
  });

  test('Markdown 只保留可表达样式并丢弃其余格式', () {
    final markdown = MemoDocument(bookType: 'normal', body: _body()).markdown();
    expect(markdown, contains('# 标题'));
    expect(markdown, contains('**加粗**'));
    expect(markdown, contains('*斜体*'));
    expect(markdown, contains('~~删除线~~'));
    expect(markdown, contains('`行内代码`'));
    expect(markdown, contains('[链接](https://example.com/a?b=1&c=2)'));
    expect(markdown, contains('> 引用'));
    expect(markdown, contains('code line\nx = 1'));
    // 下划线、颜色、底纹、字号与对齐在 Markdown 中直接丢弃。
    expect(markdown, isNot(contains('__')));
    expect(markdown, isNot(contains('D93025')));
    expect(markdown, isNot(contains('FFF59D')));
    expect(markdown, isNot(contains('font-size')));
    expect(markdown, isNot(contains('text-align')));
    expect(markdown, isNot(contains('\\#')));
  });

  test('DOCX 输出字体样式、对齐、超链接、引用与代码块', () {
    final bytes = MemoDocument(bookType: 'normal', body: _body()).docx();
    final document = _zipText(bytes, 'word/document.xml');
    expect(document, contains('<w:jc w:val="center"/>'));
    expect(document, contains('<w:i/>'));
    expect(document, contains('<w:u w:val="single"/>'));
    expect(document, contains('<w:strike/>'));
    expect(document, contains('<w:color w:val="D93025"/>'));
    expect(document, contains('w:fill="FFF59D"'));
    expect(document, contains('<w:sz w:val="36"/>'));
    expect(document, contains('<w:hyperlink'));
    expect(document, contains('r:id="rIdLink1"'));
    expect(document, contains('<w:pBdr>'));
    expect(document, contains('w:color="CCCCCC"'));
    expect(document, contains('w:fill="F2F2F2"'));
    expect(document, contains('w:ascii="Consolas"'));
    final rels = _zipText(bytes, 'word/_rels/document.xml.rels');
    expect(rels, contains('TargetMode="External"'));
    expect(rels, contains('https://example.com/a?b=1&amp;c=2'));
  });

  test('PDF 与 PNG 含全部新样式时仍完整输出', () async {
    final document = MemoDocument(bookType: 'normal', body: _body());
    final regular = await rootBundle.load('assets/memos/NotoSansSC.ttf');
    final emoji = await rootBundle.load('assets/memos/NotoEmoji.ttf');
    final pdf = await document.pdf(regular, emoji);
    expect(utf8.decode(pdf.sublist(0, 4), allowMalformed: true), '%PDF');
    expect(pdf.length, greaterThan(1000));
    final png = await MemoImage.render(document);
    expect(png.sublist(0, 8), [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);
  });
}
