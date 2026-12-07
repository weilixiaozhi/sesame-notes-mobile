import 'dart:ui' as ui;
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:sesame_notes/data/models/memo_delta.dart';
import 'memo_document.dart';
import 'memo_document_style.dart';

/// 单图超出明确的像素预算时终止，不能截断正文或悄悄拆图。
class MemoImageTooLarge implements Exception {
  const MemoImageTooLarge();
}

/// 取消的导出不再分配后续位图或编码缓冲，已创建的绘图资源仍统一释放。
class MemoImageCancelled implements Exception {
  /// 仅表示当前渲染已取消，不携带文档内容。
  const MemoImageCancelled();
}

/// PNG 使用文档字号的双倍像素，固定白底并保留标题、加粗、列表与缩进。
abstract final class MemoImage {
  static const width = 1200;
  static const maxHeight = 16000;
  static const maxPixels = 16000000;
  static const scale = 2.0;
  static Future<void>? _fonts;

  /// 字体注册只进行一次；失败后允许下一次导出重新加载。
  static Future<void> _loadFonts() async {
    try {
      final regular = FontLoader(MemoDocumentStyle.fontFamily)
        ..addFont(rootBundle.load(MemoDocumentStyle.fontAsset));
      final emoji = FontLoader('MemoExportEmoji')
        ..addFont(rootBundle.load(MemoDocumentStyle.emojiAsset));
      await Future.wait([regular.load(), emoji.load()]);
    } catch (_) {
      _fonts = null;
      rethrow;
    }
  }

  /// 图片按正文宽度等比缩放，解码后不再保留原始大图。
  static Future<ui.Image?> _decode(Uint8List bytes) async {
    try {
      final codec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: ((width - MemoDocumentStyle.pageMargin * 2) * scale)
            .round(),
      );
      final frame = await codec.getNextFrame();
      return frame.image;
    } catch (_) {
      return null;
    }
  }

  /// 分批测量后再分配整图；取消可以在排版批次和异步绘图边界结束后续工作。
  static Future<Uint8List> render(
    MemoDocument document, {
    bool Function()? isCancelled,
  }) async {
    final rows = <_MemoPngRow>[];
    final images = <ui.Image>[];
    ui.PictureRecorder? recorder;
    ui.Picture? picture;
    ui.Image? image;

    /// 只读取操作自身的取消状态，不在渲染过程中借用页面或账号引用。
    void checkCancelled() {
      if (isCancelled?.call() ?? false) throw const MemoImageCancelled();
    }

    /// 图片缺失或解码失败时绘制与 DOCX/PDF 一致的占位文字。
    TextPainter placeholder(double fontSize) => TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: '[图片不可用]',
        style: TextStyle(
          color: const Color(0xff666666),
          fontFamily: MemoDocumentStyle.fontFamily,
          fontSize: fontSize,
          height: MemoDocumentStyle.lineHeight,
        ),
      ),
    );

    try {
      checkCancelled();
      await (_fonts ??= _loadFonts());
      checkCancelled();
      const margin = MemoDocumentStyle.pageMargin * scale;
      const contentWidth = (width - MemoDocumentStyle.pageMargin * 2) * scale;
      var y = margin;
      final counters = List.filled(6, 0);
      final slice = Stopwatch()..start();
      var paragraphsInSlice = 0;
      for (final paragraph in document.paragraphs) {
        checkCancelled();
        final prefix = switch (paragraph.list) {
          'ordered' => '${++counters[paragraph.indent]}. ',
          'bullet' => '• ',
          'checked' => '[x] ',
          'unchecked' => '[ ] ',
          _ => '',
        };
        if (paragraph.list != 'ordered') counters[paragraph.indent] = 0;
        for (var i = paragraph.indent + 1; i < counters.length; i++) {
          counters[i] = 0;
        }
        final indent = paragraph.indent * MemoDocumentStyle.indent * scale;
        final x =
            margin +
            indent +
            (paragraph.blockquote ? MemoDocumentStyle.quoteIndent * scale : 0);
        final fontSize =
            scale *
            (paragraph.header == null
                ? MemoDocumentStyle.bodySize
                : MemoDocumentStyle.headingSizes[paragraph.header! - 1]);
        final textAlign = switch (paragraph.align) {
          'center' => TextAlign.center,
          'right' => TextAlign.right,
          'justify' => TextAlign.justify,
          _ => TextAlign.left,
        };
        // 图片段落通常没有文字；有文字时先排版文字，再按块输出图片。
        if (paragraph.text.isNotEmpty || paragraph.imageIds.isEmpty) {
          final textRuns = paragraph.runs.whereType<MemoTextRun>().toList();
          final painter = TextPainter(
            textDirection: TextDirection.ltr,
            textAlign: textAlign,
            text: TextSpan(
              style: TextStyle(
                color: const Color(0xff000000),
                fontFamily: MemoDocumentStyle.fontFamily,
                fontFamilyFallback: const ['MemoExportEmoji'],
                fontSize: fontSize,
                height: MemoDocumentStyle.lineHeight,
                fontWeight: paragraph.header == null
                    ? FontWeight.normal
                    : FontWeight.bold,
              ),
              children: [
                TextSpan(text: prefix),
                for (final run in textRuns)
                  TextSpan(
                    text: run.text,
                    style: _inlineStyle(run, paragraph, fontSize),
                  ),
                if (textRuns.isEmpty) const TextSpan(text: ' '),
              ],
            ),
          );
          painter.layout(maxWidth: width - margin - x);
          rows.add(
            _MemoPngRow(painter: painter, x: x, y: y, paragraph: paragraph),
          );
          // 连续代码行不留段间距，浅灰底色才能连成一整块。
          y +=
              painter.height +
              (paragraph.codeBlock
                  ? 0
                  : MemoDocumentStyle.paragraphSpacing * scale);
        }
        for (final mediaId in paragraph.imageIds) {
          final media = document.media[mediaId];
          final decoded = media == null ? null : await _decode(media.bytes);
          if (decoded == null) {
            final painter = placeholder(fontSize);
            painter.layout(maxWidth: contentWidth);
            rows.add(
              _MemoPngRow(
                painter: painter,
                x: margin,
                y: y,
                paragraph: paragraph,
              ),
            );
            y += painter.height + MemoDocumentStyle.paragraphSpacing * scale;
            continue;
          }
          // 等比缩放后居中绘制，超长图片整体按行高推进，不裁切。
          final drawWidth = contentWidth.toDouble();
          final drawHeight = drawWidth * decoded.height / decoded.width;
          images.add(decoded);
          rows.add(
            _MemoPngRow(
              painter: _ImagePainter(decoded, Size(drawWidth, drawHeight)),
              x: margin,
              y: y,
              paragraph: paragraph,
            ),
          );
          y += drawHeight + MemoDocumentStyle.paragraphSpacing * scale;
        }
        if (y + margin > maxHeight || width * (y + margin) > maxPixels) {
          throw const MemoImageTooLarge();
        }
        paragraphsInSlice++;
        if (paragraphsInSlice >= 16 ||
            slice.elapsed >= const Duration(milliseconds: 8)) {
          // 排版仍需使用引擎线程；让出事件循环后，取消点击与页面销毁可及时到达。
          await Future<void>.delayed(Duration.zero);
          checkCancelled();
          paragraphsInSlice = 0;
          slice.reset();
        }
      }
      checkCancelled();
      final height = (y + margin).ceil();
      recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawColor(const Color(0xffffffff), BlendMode.src);
      // 先铺代码块底色与引用竖线，再绘制文字和图片，避免覆盖正文。
      for (final row in rows) {
        final paragraph = row.paragraph;
        if (paragraph.codeBlock) {
          canvas.drawRect(
            Rect.fromLTRB(
              margin - 4 * scale,
              row.y - 4 * scale,
              width - margin + 4 * scale,
              row.y + row.painter.height + 4 * scale,
            ),
            Paint()
              ..color = _colorOf(
                MemoDocumentStyle.codeBackground,
                const Color(0xfff2f2f2),
              ),
          );
        }
        if (paragraph.blockquote) {
          canvas.drawRect(
            Rect.fromLTRB(
              row.x - MemoDocumentStyle.quoteIndent * scale + 4 * scale,
              row.y,
              row.x -
                  MemoDocumentStyle.quoteIndent * scale +
                  4 * scale +
                  MemoDocumentStyle.quoteBarWidth * scale,
              row.y + row.painter.height,
            ),
            Paint()
              ..color = _colorOf(
                MemoDocumentStyle.quoteBorder,
                const Color(0xffcccccc),
              ),
          );
        }
      }
      for (final row in rows) {
        row.painter.paint(canvas, Offset(row.x, row.y));
      }
      picture = recorder.endRecording();
      image = await picture.toImage(width, height);
      checkCancelled();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      checkCancelled();
      if (bytes == null) throw StateError('MEMO_PNG_ENCODING_FAILED');
      return bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes);
    } finally {
      image?.dispose();
      picture?.dispose();
      for (final decoded in images) {
        decoded.dispose();
      }
      // 绘制中异常时也结束尚未交付的录制，释放已记录的文字与绘图命令。
      if (recorder?.isRecording ?? false) recorder!.endRecording().dispose();
      for (final row in rows) {
        row.painter.dispose();
      }
    }
  }
}

/// PNG 排版结果中的一行文字或一张图片；段落语义用于绘制块级装饰。
class _MemoPngRow {
  _MemoPngRow({
    required this.painter,
    required this.x,
    required this.y,
    required this.paragraph,
  });
  final TextPainter painter;
  final double x;
  final double y;
  final MemoParagraph paragraph;
}

/// 把十六进制颜色还原为不透明颜色；校验边界已保证格式正确。
Color _colorOf(String hex, Color fallback) {
  try {
    return Color(0xff000000 | int.parse(hex.substring(1), radix: 16));
  } catch (_) {
    return fallback;
  }
}

/// PNG 行内样式与 PDF/DOCX 采用同一套取值：链接默认使用链接色并加下划线。
TextStyle _inlineStyle(
  MemoTextRun run,
  MemoParagraph paragraph,
  double parentSize,
) {
  final code = run.code || paragraph.codeBlock;
  final color = run.color != null
      ? _colorOf(run.color!, const Color(0xff000000))
      : run.link != null
      ? _colorOf(MemoDocumentStyle.linkColor, const Color(0xff1a73e8))
      : null;
  final decorations = <TextDecoration>[
    if (run.underline || run.link != null) TextDecoration.underline,
    if (run.strike) TextDecoration.lineThrough,
  ];
  return TextStyle(
    fontFamily: code ? MemoDocumentStyle.codeFontFamilyFlutter : null,
    fontFamilyFallback: code
        ? const [MemoDocumentStyle.fontFamily, 'MemoExportEmoji']
        : null,
    fontSize: run.size == null
        ? null
        : double.parse(run.size!) * MemoImage.scale,
    fontStyle: run.italic ? FontStyle.italic : null,
    fontWeight: run.bold ? FontWeight.bold : null,
    color: color,
    backgroundColor: run.background != null
        ? _colorOf(run.background!, const Color(0xfffff59d))
        : code
        ? _colorOf(MemoDocumentStyle.codeBackground, const Color(0xfff2f2f2))
        : null,
    decoration: decorations.isEmpty
        ? null
        : TextDecoration.combine(decorations),
    decorationColor: color,
  );
}

/// 图片绘制器沿用 TextPainter 的位置记录，取消与释放路径保持同一集合。
class _ImagePainter extends TextPainter {
  _ImagePainter(this.image, this.drawSize)
    : super(textDirection: TextDirection.ltr);
  final ui.Image image;
  final Size drawSize;

  @override
  void paint(Canvas canvas, Offset offset) {
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      offset & drawSize,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  @override
  double get height => drawSize.height;
}
