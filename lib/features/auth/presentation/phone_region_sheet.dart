import 'package:flutter/material.dart';

import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/shared/widgets/app_sheet.dart';
import 'package:sesame_notes/shared/widgets/app_radio_tile.dart';

/// 常用区号列表（与 UI 稿冻结；可扩展，但 E.164 校验由服务端兜底）。
class PhoneRegion {
  final String code;
  final String label;

  const PhoneRegion(this.code, this.label);

  static const List<PhoneRegion> common = [
    PhoneRegion('+86', '中国大陆'),
    PhoneRegion('+852', '中国香港'),
    PhoneRegion('+853', '中国澳门'),
    PhoneRegion('+886', '中国台湾'),
    PhoneRegion('+1', '美国 / 加拿大'),
    PhoneRegion('+44', '英国'),
    PhoneRegion('+81', '日本'),
    PhoneRegion('+82', '韩国'),
    PhoneRegion('+65', '新加坡'),
    PhoneRegion('+61', '澳大利亚'),
  ];

  /// 默认选中中国大陆。
  static const PhoneRegion defaultRegion = PhoneRegion('+86', '中国大陆');

  /// 把 E.164 手机号拆成常用区号与本地号码；没有匹配的常用区号时返回 null。
  ///
  /// 登录页只做预填，不承担号码规范化：无法确定区号时留给用户重新选择，
  /// 不猜一个可能错误的区号。
  static ({PhoneRegion region, String number})? splitE164(String? phone) {
    final value = phone?.trim();
    if (value == null || !value.startsWith('+')) return null;
    final matched =
        common.where((region) => value.startsWith(region.code)).toList()
          ..sort((a, b) => b.code.length.compareTo(a.code.length));
    if (matched.isEmpty) return null;
    final region = matched.first;
    final number = value.substring(region.code.length);
    if (!RegExp(r'^\d+$').hasMatch(number)) return null;
    return (region: region, number: number);
  }
}

/// 区号选择复用公共弹层和单选行，保留点击即返回与显式取消。
Future<PhoneRegion?> showPhoneRegionSheet(
  BuildContext context, {
  PhoneRegion selected = PhoneRegion.defaultRegion,
}) => showAppSheet<PhoneRegion>(
  context: context,
  child: Builder(
    builder: (context) => AppSheet(
      title: AppLocalizations.of(context).authRegionSheetTitle,
      footer: TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(AppLocalizations.of(context).authRegionCancel),
      ),
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final region in PhoneRegion.common)
            AppRadioTile(
              title: region.label,
              subtitle: Text(region.code),
              selected: region.code == selected.code,
              onTap: () => Navigator.of(context).pop(region),
            ),
        ],
      ),
    ),
  ),
);
