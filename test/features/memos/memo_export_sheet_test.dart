import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/data/models/memo.dart';
import 'package:sesame_notes/features/memos/application/memo_document_actions.dart';
import 'package:sesame_notes/features/memos/presentation/memo_export_sheet.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';

/// 账号密码导出只需要记录身份与标题，本组用例不读取正文。
MemoEntry _entry(String id) => MemoEntry(
  id: id,
  memoBookId: 'book',
  bookType: 'credentials',
  title: id,
  createdAt: DateTime.utc(2026, 12, 8),
  updatedAt: DateTime.utc(2026, 12, 8),
);

/// 导出弹层共用的纯逻辑：格式显示名与账号密码默认全选。
void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final zh = lookupAppLocalizations(const Locale('zh'));

  test('导出格式显示名使用固定扩展名，图片使用当前语言名称', () {
    expect(memoExportFormatLabel(MemoDocumentFormat.pdf, en), 'PDF');
    expect(memoExportFormatLabel(MemoDocumentFormat.docx, en), 'Word');
    expect(memoExportFormatLabel(MemoDocumentFormat.md, en), 'Markdown');
    expect(memoExportFormatLabel(MemoDocumentFormat.png, en), en.memoPng);
    expect(memoExportFormatLabel(MemoDocumentFormat.png, zh), zh.memoPng);
    expect(
      memoExportFormatLabel(MemoDocumentFormat.png, zh),
      isNot(memoExportFormatLabel(MemoDocumentFormat.png, en)),
      reason: '图片名称随界面语言变化',
    );
  });

  test('账号密码导出未手动调整时默认全选本内全部记录', () {
    final entries = [_entry('a'), _entry('b'), _entry('c')];
    expect(memoCredentialExportSelection(entries, null), {'a', 'b', 'c'});
  });

  test('手动选择只保留仍在本内的记录，空选择不参与导出', () {
    final entries = [_entry('a'), _entry('b')];
    expect(memoCredentialExportSelection(entries, {'b'}), {'b'});
    expect(memoCredentialExportSelection(entries, {'removed'}), isEmpty);
    expect(memoCredentialExportSelection(entries, {}), isEmpty);
  });
}
