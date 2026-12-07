/// 阅读文件使用固定打印规格；PDF 与 Word 共用，不随应用深色模式或系统字号变化。
abstract final class MemoDocumentStyle {
  static const fontFamily = 'Noto Sans SC';
  static const fontAsset = 'assets/memos/NotoSansSC.ttf';
  static const emojiAsset = 'assets/memos/NotoEmoji.ttf';
  // 打印尺寸单位为 point；Word 的字号为半 point，段落尺寸为 twip。
  static const bodySize = 11.0;
  static const headingSizes = [22.0, 18.0, 14.0];
  static const lineHeight = 1.5;
  static const paragraphSpacing = bodySize / 2;
  static const pageMargin = 48.0;
  static const indentEm = 2.0;
  static const indent = bodySize * indentEm;
  static const listHanging = 12.0;
  static const boldStroke = 0.2;
  static const textColor = '000000';
  // 代码块在 Word 中使用系统等宽字体，PDF/PNG 使用通用等宽族。
  static const codeFontFamily = 'Consolas';
  static const codeFontFamilyFlutter = 'monospace';
  // 行内代码与代码块共用浅灰底色，引用使用左侧竖线表达。
  static const codeBackground = 'F2F2F2';
  static const quoteBorder = 'CCCCCC';
  static const linkColor = '1A73E8';
  static const quoteIndent = 18.0;
  static const quoteBarWidth = 3.0;
  // Quill 字号以 CSS 像素表示，PDF 按 96 DPI 换算为 point。
  static const pixelToPoint = 0.75;
  static const inlineCodeScale = 0.95;
}
