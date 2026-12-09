import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:sesame_notes/data/models/memo.dart';
import 'package:sesame_notes/features/memos/presentation/widgets/memo_entry_tile.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/shared/widgets/calendar_entry_scope.dart';
import 'package:sesame_notes/theme/app_theme.dart';

/// 卡片行只需要标识、类型与时间，正文由详情页解释。
MemoEntry _cardEntry() => MemoEntry(
  id: 'card',
  memoBookId: 'book',
  bookType: memoBookTypeCredentials,
  title: '账号卡片',
  bodyJson: '{"fields":[]}',
  createdAt: DateTime.utc(2026, 12, 8, 9, 30),
  updatedAt: DateTime.utc(2026, 12, 8, 9, 30),
);

/// 普通笔记的摘要行来自预览文本，标题取首行。
MemoEntry _noteEntry() => MemoEntry(
  id: 'note',
  memoBookId: 'book',
  bookType: memoBookTypeNormal,
  title: '笔记标题',
  previewText: '第一行内容\n第二行摘要',
  createdAt: DateTime.utc(2026, 12, 8, 9, 30),
  updatedAt: DateTime.utc(2026, 12, 8, 9, 30),
);

/// 测试宿主：统一主题与中文环境，可选日历明细作用域。
Future<void> _pumpTile(
  WidgetTester tester,
  Widget tile, {
  bool calendar = false,
}) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.lightTheme(platform: TargetPlatform.android),
    locale: const Locale('zh'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: calendar ? CalendarEntryScope(child: tile) : tile),
  ),
);

/// 与列表行一致的日期时间文案，用于断言右侧 trailing 是否展示。
String _dateTime(MemoEntry entry) =>
    DateFormat.yMd('zh').add_Hm().format(entry.updatedAt.toLocal());

/// 日历明细行只展示时分。
String _time(MemoEntry entry) =>
    DateFormat.Hm('zh').format(entry.updatedAt.toLocal());

/// 列表行右侧日期时间开关与各列表形态的展示约定。
void main() {
  testWidgets('账号卡片明细行默认展示日期时间', (tester) async {
    final entry = _cardEntry();
    await _pumpTile(tester, MemoEntryTile(entry: entry));

    expect(find.text('账号卡片'), findsOneWidget);
    expect(find.text(_dateTime(entry)), findsOneWidget);
  });

  testWidgets('关闭日期开关后账号卡片行不再展示日期时间', (tester) async {
    final entry = _cardEntry();
    await _pumpTile(
      tester,
      MemoEntryTile(entry: entry, showTrailingDate: false),
    );

    expect(find.text('账号卡片'), findsOneWidget);
    expect(find.text(_dateTime(entry)), findsNothing);
  });

  testWidgets('日历作用域明细行保留时分时间', (tester) async {
    final entry = _noteEntry();
    await _pumpTile(tester, MemoEntryTile(entry: entry), calendar: true);

    expect(find.text(_time(entry)), findsOneWidget);
    expect(find.text(_dateTime(entry)), findsNothing);
  });

  testWidgets('普通备忘摘要卡片展示标题与正文摘要且不受日期开关影响', (tester) async {
    await _pumpTile(tester, MemoEntryTile(entry: _noteEntry()));

    expect(find.text('第一行内容'), findsOneWidget);
    expect(find.text('第二行摘要'), findsOneWidget);
    expect(find.text(_dateTime(_noteEntry())), findsNothing);
  });
}
