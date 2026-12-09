import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sesame_notes/features/auth/application/session_expiry_provider.dart';
import 'package:sesame_notes/features/auth/presentation/login_page.dart';
import 'package:sesame_notes/features/auth/presentation/phone_region_sheet.dart';
import 'package:sesame_notes/infrastructure/account/cloud_profile_cache.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';

/// 失效引导登录页：保留账号、拦截离开，并区分两种离开选择。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;

  Future<void> pumpExpiredLogin(WidgetTester tester) async {
    container = ProviderContainer();
    addTearDown(container.dispose);
    container
        .read(expiredSessionAccountProvider.notifier)
        .show(
          const CloudProfile(
            userId: 'user-1',
            displayName: '缓存昵称',
            phone: '+8613800138000',
          ),
        );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AuthPage(
                        args: AuthLoginArgs(
                          phone: '13800138000',
                          region: PhoneRegion.defaultRegion,
                          expiredSession: true,
                        ),
                      ),
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  /// 结束前让 toast 计时器自然到期，避免留下未完成的定时器。
  Future<void> settleToast(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  }

  testWidgets('失效引导预填已保留账号并且密码为空', (tester) async {
    await pumpExpiredLogin(tester);

    expect(find.text('13800138000'), findsOneWidget);
    expect(find.text('登录已失效，请重新登录'), findsOneWidget);
    // 密码输入框没有预填内容。
    expect(find.widgetWithText(TextField, '13800138000'), findsOneWidget);

    await settleToast(tester);
  });

  testWidgets('返回登录页被拦截，选择知道了进入本地模式', (tester) async {
    await pumpExpiredLogin(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('登录已失效'), findsOneWidget);
    expect(find.text('不登录账号将使用本地模式，之前云端数据将无法查看和使用'), findsOneWidget);

    await tester.tap(find.text('知道了'));
    await tester.pumpAndSettle();

    expect(container.read(expiredSessionAccountProvider), isNull);
    expect(find.byType(AuthPage), findsNothing, reason: '确认后回到本地模式');
    await settleToast(tester);
  });

  testWidgets('返回登录页被拦截，选择重新登录留在登录页', (tester) async {
    await pumpExpiredLogin(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('重新登录'));
    await tester.pumpAndSettle();

    expect(container.read(expiredSessionAccountProvider), isNotNull);
    expect(find.byType(AuthPage), findsOneWidget);
    await settleToast(tester);
  });
}
