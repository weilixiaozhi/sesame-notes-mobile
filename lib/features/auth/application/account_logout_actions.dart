/// 退出账号用例编排：确认弹窗之外的决策与副作用全部收敛在此。
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sesame_notes/infrastructure/api/api_client_provider.dart';
import 'package:sesame_notes/features/auth/application/account_switch_coordinator.dart';

/// 退出账号动作入口；每次退出流程用 [start] 固定身份代次。
class AccountLogoutActions {
  AccountLogoutActions(this.ref);

  final Ref ref;

  /// 开始一次退出流程：固定打开流程时的身份代次，确认期间切换账号后
  /// 任何动作都不会作用到新账号。
  AccountLogoutSession start() =>
      AccountLogoutSession(ref, ref.read(authIdentityGenerationProvider));
}

/// 单次退出流程的动作集合：账号与同步副作用只经统一协调器发出。
class AccountLogoutSession {
  AccountLogoutSession(this._ref, this._identityGeneration);

  final Ref _ref;
  final int _identityGeneration;

  /// 身份代次变化即拒绝继续，同步与退出都不得落到新账号上。
  void _validateIdentity() {
    if (_ref.read(authIdentityGenerationProvider) != _identityGeneration) {
      throw StateError('账号已改变，请重新操作');
    }
  }

  /// 执行本地退出；未推送修改随账号域丢弃，确认弹窗已向用户说明。
  Future<bool> logout() async {
    _validateIdentity();
    await _ref.read(accountSwitchCoordinatorProvider).logout();
    return true;
  }
}

/// 退出账号动作装配。
final accountLogoutActionsProvider = Provider<AccountLogoutActions>(
  AccountLogoutActions.new,
);
