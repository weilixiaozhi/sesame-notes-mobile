import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sesame_notes/shared/providers/account_state_provider.dart';
import 'package:sesame_notes/shared/widgets/account_scoped_editor_gate.dart';

void main() {
  /// 页面挂在真实 Navigator 上，验证守卫关闭当前路由而不是整棵应用。
  Future<ProviderContainer> pumpEditor(
    WidgetTester tester, {
    required bool enabled,
  }) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container
        .read(accountStateProvider.notifier)
        .restorePending(userId: 'user-a');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => AccountScopedEditorGate(
                    enabled: enabled,
                    child: const Scaffold(body: Text('editor')),
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('editor'), findsOneWidget);
    return container;
  }

  testWidgets('账号退出关闭账号域编辑页', (tester) async {
    final container = await pumpEditor(tester, enabled: true);

    container.read(accountStateProvider.notifier).signOut();
    await tester.pumpAndSettle();

    expect(find.text('editor'), findsNothing);
  });

  testWidgets('本机域编辑页不随账号退出关闭', (tester) async {
    final container = await pumpEditor(tester, enabled: false);

    container.read(accountStateProvider.notifier).signOut();
    await tester.pumpAndSettle();

    expect(find.text('editor'), findsOneWidget);
  });

  testWidgets('编辑器上压着弹层时一并关闭，不误弹其它页面', (tester) async {
    final container = await pumpEditor(tester, enabled: true);
    final context = tester.element(find.text('editor'));
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('sheet')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('sheet'), findsOneWidget);

    container.read(accountStateProvider.notifier).signOut();
    await tester.pumpAndSettle();

    expect(find.text('sheet'), findsNothing);
    expect(find.text('editor'), findsNothing);
    expect(find.text('open'), findsOneWidget, reason: '只关闭编辑页与其上层弹层');
  });
}
