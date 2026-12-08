import 'memo.dart';

/// 列表展示顺序：顺序键非空优先；普通笔记数值越大越靠上，账号密码卡片越小越靠上；
/// 空顺序键的旧行排在最后，同组按最近编辑和稳定身份排序。
///
/// 与仓储查询的 SQL 排序保持一致，运行时读取与按标识批量读取不能产生两种顺序。
int compareMemoEntryOrder(MemoEntry left, MemoEntry right) {
  final leftOrder = left.orderKey, rightOrder = right.orderKey;
  if ((leftOrder == null) != (rightOrder == null)) {
    return leftOrder == null ? 1 : -1;
  }
  if (leftOrder != null && rightOrder != null) {
    final order = left.isCard
        ? leftOrder.compareTo(rightOrder)
        : rightOrder.compareTo(leftOrder);
    if (order != 0) return order;
  }
  final updated = right.updatedAt.compareTo(left.updatedAt);
  if (updated != 0) return updated;
  return left.id.compareTo(right.id);
}

/// 分页只替换可见条目的原有位置，隐藏条目的相对顺序保持完整。
List<String> mergeEntryOrder(
  List<MemoEntry> entries,
  List<String> visibleIds,
  List<String> reorderedIds,
) {
  final fullIds = entries.map((entry) => entry.id).toSet();
  final visible = visibleIds.toSet();
  if (fullIds.length != entries.length ||
      visible.length != visibleIds.length ||
      reorderedIds.length != visibleIds.length ||
      reorderedIds.toSet().length != reorderedIds.length ||
      visibleIds.any((id) => !fullIds.contains(id)) ||
      reorderedIds.any((id) => !visible.contains(id))) {
    throw StateError('MEMO_ORDER_CHANGED');
  }
  var index = 0;
  return [
    for (final entry in entries)
      visible.contains(entry.id) ? reorderedIds[index++] : entry.id,
  ];
}
