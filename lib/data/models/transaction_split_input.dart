/// AA 指定分摊输入(契约 TransactionSplit 的本地表达)。
/// 参与人统一引用成员 id(member_id);amount 为规范化 Decimal 字符串。
/// 同步载荷直接使用 member_id，与服务端成员单轨契约一致。
class TransactionSplitInput {
  /// 分摊稳定标识(服务端 split id);旧数据的行可能为 null,由写入层按成员匹配或生成。
  final String? id;
  final String memberId;
  final String amount;

  /// 保存稳定标识、参与人和已规范化的金额字符串。
  const TransactionSplitInput({
    this.id,
    required this.memberId,
    required this.amount,
  });
}
