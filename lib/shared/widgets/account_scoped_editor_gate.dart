import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sesame_notes/infrastructure/api/api_client_provider.dart';
import 'package:sesame_notes/shared/providers/account_state_provider.dart';

/// 账号域编辑页的身份守卫：打开后账号或代次变化时关闭当前路由并丢弃输入。
///
/// 只有账号域页面接入（[enabled] 为 true）；本机本/本机分类等本机域页面
/// 不接入，账号退出或换号后仍可继续编辑。页面上的弹层（选择器、格式面板）
/// 会先被关闭，再关闭编辑页本身，避免误弹上层页面。
class AccountScopedEditorGate extends ConsumerStatefulWidget {
  const AccountScopedEditorGate({
    super.key,
    required this.child,
    this.enabled = true,
  });

  final Widget child;
  final bool enabled;

  @override
  ConsumerState<AccountScopedEditorGate> createState() =>
      _AccountScopedEditorGateState();
}

class _AccountScopedEditorGateState
    extends ConsumerState<AccountScopedEditorGate> {
  late final String? _account;
  late final int _generation;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    // 打开时的身份必须在首帧固定，不能等到变化后再惰性读取。
    _account = ref.read(currentAccountIdProvider);
    _generation = ref.read(authIdentityGenerationProvider);
    // 监听而不是依赖 build，页面被弹层覆盖时也能及时关闭。
    ref.listenManual(
      authIdentityGenerationProvider,
      (_, _) => _checkIdentity(),
    );
    ref.listenManual(currentAccountIdProvider, (_, _) => _checkIdentity());
  }

  /// 目标归属可能随异步查询才确定；从本机域变为账号域时补做一次身份校验。
  @override
  void didUpdateWidget(covariant AccountScopedEditorGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled && !oldWidget.enabled) _checkIdentity();
  }

  /// 身份变化后关闭当前编辑页；同一变化只处理一次。
  void _checkIdentity() {
    if (!widget.enabled || !mounted || _closing) return;
    if (ref.read(currentAccountIdProvider) == _account &&
        ref.read(authIdentityGenerationProvider) == _generation) {
      return;
    }
    _closing = true;
    // 等待当前帧完成后再关闭，避免在构建或通知期间弹栈。
    WidgetsBinding.instance.addPostFrameCallback((_) => _close());
  }

  /// 关闭编辑页自身；路由已不是当前页时先关闭压在其上的弹层。
  void _close() {
    if (!mounted) return;
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return;
    final navigator = Navigator.of(context);
    navigator.popUntil((current) => current == route || current.isFirst);
    if (mounted && ModalRoute.of(context) == route && navigator.canPop()) {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
