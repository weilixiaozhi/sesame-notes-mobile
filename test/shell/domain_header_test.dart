import 'package:flutter_test/flutter_test.dart';
import 'package:sesame_notes/data/models/app_mode.dart';
import 'package:sesame_notes/shell/domain_header.dart';

/// 页签索引决定业务壳的页面映射，移除工具页后账号密码页签必须保持可达。
void main() {
  test('备忘录域只保留备忘与账号密码两个页签', () {
    expect(DomainHeader.tabs(AppMode.memos), [0, 4]);
  });

  test('其他业务域页签不受备忘录工具页移除影响', () {
    expect(DomainHeader.tabs(AppMode.bookkeeping), [0, 1]);
    expect(DomainHeader.tabs(AppMode.days), [0, 1]);
    expect(DomainHeader.tabs(AppMode.fitness), [0, 4, 1]);
  });
}
