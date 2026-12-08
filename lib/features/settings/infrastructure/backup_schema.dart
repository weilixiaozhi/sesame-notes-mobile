import 'package:sesame_notes/data/db.dart';

/// 结构 13 起的数据都按当前业务规则恢复：14 只新增可重建的备忘录图片表，
/// 15 只新增可空的分摊 UUID 列，16 重建备忘录表并回填普通笔记手动顺序；
/// 更早结构缺少当前列，不在此列。
const minimumRestorableBackupSchema = 13;

/// 备份支持当前结构及之前三版结构，其他版本不能进入恢复流程。
bool supportsBackupSchema(int sourceVersion) =>
    sourceVersion >= minimumRestorableBackupSchema &&
    sourceVersion <= currentSchemaVersion;
