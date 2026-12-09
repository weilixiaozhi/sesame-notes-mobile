import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sesame_notes/infrastructure/account/cloud_profile_cache.dart';
import 'package:sesame_notes/shared/providers/account_state_provider.dart';

/// 启动时发现「有云资料缓存但没有可用凭证」的账号。
///
/// 主动退出会清除资料缓存，因此这类账号只可能是凭证被动失效：需要引导
/// 重新登录并保留手机号，不能让用户在没有提示的情况下落到本地模式。
/// 资料只用于登录页预填，不恢复任何登录态。
class ExpiredSessionAccountNotifier extends Notifier<CloudProfile?> {
  @override
  CloudProfile? build() {
    // 登录成功后账号域恢复，提示状态随登录态自动清除。
    ref.listen(accountStateProvider, (previous, next) {
      if (next.isAuthenticated && state != null) state = null;
    });
    return null;
  }

  /// 启动恢复发现凭证失效：保留账号资料供登录页预填。
  void show(CloudProfile profile) => state = profile;

  /// 用户确认以本地模式继续，本次启动不再提示。
  void dismiss() => state = null;
}

/// 待重新登录的失效账号；null 表示没有需要提示的失效登录态。
final expiredSessionAccountProvider =
    NotifierProvider<ExpiredSessionAccountNotifier, CloudProfile?>(
      ExpiredSessionAccountNotifier.new,
    );
