import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/shared/widgets/app_analytics_period.dart';
import 'package:sesame_notes/theme/app_theme.dart';
import 'package:sesame_notes/theme/colors.dart';
import 'package:sesame_notes/theme/dimens.dart';
import 'package:sesame_notes/theme/icons/app_icons.dart';

/// 标题宿主：真实主题，页面标题入口单独占位。
Widget _host(Widget child) => MaterialApp(
  theme: AppTheme.lightTheme(platform: TargetPlatform.android),
  home: Scaffold(body: Center(child: child)),
);

/// 读取图标实际生效的颜色：按钮会把自己的前景色合并进子树 IconTheme。
Color? _renderedIconColor(WidgetTester tester) {
  final icon = find.byIcon(AppIcons.chevronDown);
  return IconTheme.of(tester.element(icon)).color;
}

void main() {
  testWidgets('年月标题与下拉箭头使用同一颜色', (tester) async {
    await tester.pumpWidget(
      _host(AppPeriodTitleButton(label: '2026年 12月', onPressed: () {})),
    );

    final context = tester.element(find.byType(AppPeriodTitleButton));
    final titleColor = tester.widget<Text>(find.text('2026年 12月')).style?.color;

    // 标题和箭头必须同色，避免出现标题为文字色、箭头为主题色的割裂外观。
    expect(titleColor, AppTokens.textPrimary(context));
    expect(_renderedIconColor(tester), titleColor);
    expect(
      tester.widget<Icon>(find.byIcon(AppIcons.chevronDown)).size,
      AppDimens.icon16,
    );
  });

  testWidgets('不可选择时只展示标题并隐藏下拉箭头', (tester) async {
    await tester.pumpWidget(
      _host(const AppPeriodTitleButton(label: '2026年 12月', onPressed: null)),
    );

    expect(find.text('2026年 12月'), findsOneWidget);
    expect(find.byIcon(AppIcons.chevronDown), findsNothing);
  });

  testWidgets('右侧出现回到本期操作时年月标题位置不变', (tester) async {
    /// 同一标题在有无右侧操作时的垂直位置，用于验证行高不受右侧按钮影响。
    Future<Offset> titlePosition({required bool withAction}) async {
      await tester.pumpWidget(
        _host(
          Row(
            children: [
              AppPeriodTitleButton(label: '2026年 12月', onPressed: () {}),
              if (withAction)
                AppPeriodHeaderAction(label: '回到本月', onPressed: () {}),
            ],
          ),
        ),
      );
      return tester.getTopLeft(find.text('2026年 12月'));
    }

    final withoutAction = await titlePosition(withAction: false);
    final withAction = await titlePosition(withAction: true);
    expect(withAction, withoutAction);
  });
}
