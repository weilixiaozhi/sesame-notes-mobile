import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/data/models/app_mode.dart';
import 'package:sesame_notes/domain/analytics/product_analytics_pages.dart';
import 'package:sesame_notes/router/product_analytics_routes.dart';

/// 根页签映射与页面白名单共同决定埋点归属，工具页移除后两侧必须一致。
void main() {
  test('备忘录根页面映射到备忘首页与账号密码列表', () {
    expect(productAnalyticsRootPage(AppMode.memos, 0), 'memos');
    expect(productAnalyticsRootPage(AppMode.memos, 1), 'memos');
    expect(productAnalyticsRootPage(AppMode.memos, 4), 'credentials');
  });

  test('共享页签与其他业务根页面映射保持不变', () {
    expect(productAnalyticsRootPage(AppMode.memos, 2), 'calendar');
    expect(productAnalyticsRootPage(AppMode.memos, 3), 'settings');
    expect(productAnalyticsRootPage(AppMode.days, 1), 'days.tools');
    expect(
      productAnalyticsRootPage(AppMode.bookkeeping, 1),
      'accounting.statistics',
    );
    expect(productAnalyticsRootPage(AppMode.fitness, 4), 'fitness.plans');
  });

  test('页面白名单移除备忘录工具页，保留日子工具页', () {
    expect(productAnalyticsPageIds, contains('memos'));
    expect(productAnalyticsPageIds, contains('credentials'));
    expect(productAnalyticsPageIds, isNot(contains('memos.tools')));
    expect(productAnalyticsPageIds, contains('days.tools'));
  });
}
