/// 由 flutter gen-l10n 自动生成，请勿手改。同一语言代码的区域变体（zh 与 zh_TW）合并于同一文件。

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get startupPreparationTitle => '暂时无法完成启动';

  @override
  String get startupPreparationMessage => '本地设置暂时无法读取，请重试后继续使用。';

  @override
  String get startupPreparing => '正在准备数据';

  @override
  String get appUpdateCancelDownload => '取消下载';

  @override
  String get appUpdateReady => '更新已下载，可继续安装。';

  @override
  String get appUpdatePaused => '等待网络恢复或系统重试。';

  @override
  String get appUpdateBackground => '正在后台下载，可关闭此窗口。';

  @override
  String get calendarAnniversary => '纪念日';

  @override
  String get calendarNote => '笔记';

  @override
  String get calendarCredential => '账号密码';

  @override
  String get calendarTraining => '训练';

  @override
  String get calendarTemplate => '模板';

  @override
  String get calendarPlan => '计划';

  @override
  String get syncCenterSubtitle => '查看同步状态，处理冲突、失败和待完成的操作';

  @override
  String get calendarEmptyDay => '当天暂无记录';

  @override
  String get fitnessHomeSyncing => '正在刷新健身数据';

  @override
  String get fitnessPullLocalSuccess => '已刷新本地健身数据';

  @override
  String get fitnessPullCloudSuccess => '已同步云端健身数据';

  @override
  String get fitnessPullCloudFailedButLocalOk => '本地健身数据已刷新，云端同步失败';

  @override
  String get fitnessDetailEmptyExercises => '暂无动作';

  @override
  String get fitnessWorkoutMissing => '暂时找不到这次训练';

  @override
  String get fitnessTemplateMissing => '暂时找不到这个模板';

  @override
  String get fitnessMissingDetailHint => '请返回上一页重新选择。';

  @override
  String get fitnessReorderHint => '长按标题拖动排序';

  @override
  String get fitnessHomeExerciseLabel => '动作';

  @override
  String get fitnessSetRestTime => '设置休息时间';

  @override
  String get fitnessWarmupLabel => '热身';

  @override
  String get fitnessRepUnit => '次';

  @override
  String get fitnessSideWeight => '单边重量';

  @override
  String get fitnessTotalWeight => '总重量';

  @override
  String get fitnessLeftKg => '左kg';

  @override
  String get fitnessRightKg => '右kg';

  @override
  String fitnessSideWeightValue(String left, String right) {
    return '左 $left / 右 $right kg';
  }

  @override
  String fitnessPlanTrainingDays(int count) {
    return '训练 $count 天';
  }

  @override
  String fitnessPlanRestDays(int count) {
    return '休息 $count 天';
  }

  @override
  String get fitnessExerciseTotal => '动作数';

  @override
  String fitnessSetCount(int count) {
    return '$count组';
  }

  @override
  String get fitnessFinishConfirm => '确定结束训练并保存当前用时和完成情况？之后可以重新开始。';

  @override
  String get fitnessStartUsingTemplate => '使用该模板开始训练';

  @override
  String get fitnessEdit => '编辑';

  @override
  String get fitnessMyPlans => '我的计划';

  @override
  String get fitnessMyTemplates => '我的模板';

  @override
  String get fitnessViewAll => '查看全部';

  @override
  String get fitnessCreateBlank => '添加训练';

  @override
  String get fitnessSelectedTraining => '我的训练';

  @override
  String get fitnessNoSelectedTraining => '当天暂无训练';

  @override
  String get fitnessNoPlans => '暂无训练计划';

  @override
  String get fitnessNoTemplates => '暂无训练模板';

  @override
  String get memoBackupLocalOnly => '本机备份已保存，云端上传失败，请稍后重试。';

  @override
  String get appTitle => '芝麻记';

  @override
  String get tabHome => '记账';

  @override
  String get tabAnalytics => '统计';

  @override
  String get tabCalendar => '日历';

  @override
  String get tabMine => '我';

  @override
  String get commonCancel => '取消';

  @override
  String get commonConfirm => '确定';

  @override
  String get commonSave => '保存';

  @override
  String get commonDelete => '删除';

  @override
  String get commonAdd => '添加';

  @override
  String get commonOk => '确定';

  @override
  String get commonDone => '完成';

  @override
  String commonSelectedCount(int count) {
    return '已选 $count 项';
  }

  @override
  String get commonSelectAll => '全选';

  @override
  String get commonDeselectAll => '取消全选';

  @override
  String get commonExitSelection => '退出选择';

  @override
  String commonDeleteSelectedCount(int count) {
    return '删除（$count）';
  }

  @override
  String commonDeletedCount(int count) {
    return '已删除 $count 项';
  }

  @override
  String commonDeleteTitleSingle(String object) {
    return '删除这条$object？';
  }

  @override
  String commonDeleteTitleBatch(String object, int count) {
    return '删除选中的 $count 条$object？';
  }

  @override
  String commonDeleteDetail(String detail) {
    return '将删除「$detail」。';
  }

  @override
  String get commonDeleteIrreversible => '此操作无法撤销。';

  @override
  String get commonDeleteFailed => '删除失败，请重试';

  @override
  String get homeSelectBillMonth => '选择账单月份';

  @override
  String get homePickerHint => '上下滑动数字以选择时间';

  @override
  String get homeBackToCurrentMonth => '回到当月';

  @override
  String get homeMonthExpense => '本月支出';

  @override
  String get homeDetailCategory => '分类';

  @override
  String get homeDetailDate => '记账日期';

  @override
  String get homeDetailAmount => '记账金额';

  @override
  String get homeDetailCurrency => '货币';

  @override
  String get homeDetailNativeAmount => '折合主货币';

  @override
  String get homeDetailMembers => '协作成员';

  @override
  String get homeDetailCreator => '创建者';

  @override
  String get homeDetailLastEditor => '最后编辑';

  @override
  String get homeDetailEditHistory => '编辑记录';

  @override
  String get homeDetailEditButton => '编辑记账';

  @override
  String get homeDetailNoHistory => '暂无编辑历史';

  @override
  String get txDeleteObject => '账单';

  @override
  String get commonEmpty => '暂无内容';

  @override
  String get commonError => '错误';

  @override
  String get commonFailed => '失败';

  @override
  String get commonOperationFailed => '操作失败，请稍后重试';

  @override
  String get commonRetry => '重试';

  @override
  String get commonBack => '返回';

  @override
  String get commonNext => '下一步';

  @override
  String get commonFinish => '完成';

  @override
  String get commonOther => '其他';

  @override
  String get commonSearch => '搜索';

  @override
  String get commonNoteHint => '备注…';

  @override
  String get commonSettings => '设置';

  @override
  String get commonCurrent => '当前';

  @override
  String get commonConfigure => '配置';

  @override
  String get commonPressAgainToExit => '再按一次退出应用';

  @override
  String get commonWeekdayMonday => '星期一';

  @override
  String get commonWeekdayTuesday => '星期二';

  @override
  String get commonWeekdayWednesday => '星期三';

  @override
  String get commonWeekdayThursday => '星期四';

  @override
  String get commonWeekdayFriday => '星期五';

  @override
  String get commonWeekdaySaturday => '星期六';

  @override
  String get commonWeekdaySunday => '星期日';

  @override
  String get homeExpense => '支出';

  @override
  String get homeNoRecords => '暂无记账记录';

  @override
  String get homeSelectDate => '选择日期';

  @override
  String homeYear(int year) {
    return '$year年';
  }

  @override
  String homeMonth(String month) {
    return '$month月';
  }

  @override
  String homeMonthExpenseOf(String month) {
    return '$month月支出';
  }

  @override
  String get homeBaseCurrencyNeedLedger => '请先创建账本';

  @override
  String homeBaseCurrencySwitched(String code) {
    return '已切换账本币种为 $code';
  }

  @override
  String get homePullCloudSuccess => '已同步云端账本数据';

  @override
  String get homePullCloudFailed => '刷新失败，请稍后重试';

  @override
  String get homePullLocalSuccess => '已刷新本地账本数据与配置';

  @override
  String get homePullCloudFailedButLocalOk => '云端同步失败，已刷新本地数据（汇率/配置）';

  @override
  String get homeSyncing => '正在刷新账本数据';

  @override
  String get dayHomeSyncing => '正在刷新纪念日本数据';

  @override
  String get dayPullLocalSuccess => '已刷新本地纪念日本数据';

  @override
  String get dayPullCloudSuccess => '已同步云端纪念日本数据';

  @override
  String get dayPullCloudFailedButLocalOk => '云端同步失败，已刷新本地纪念日本数据';

  @override
  String get dayPullLocalFailed => '本地纪念日本刷新失败，请稍后重试';

  @override
  String get dayPullCloudFailed => '云端纪念日本刷新失败，请稍后重试';

  @override
  String get analyticsMonth => '月';

  @override
  String get analyticsYear => '年';

  @override
  String get analyticsWeek => '周';

  @override
  String get analyticsTotalExpenseLabel => '总支出';

  @override
  String get analyticsCategoryLabel => '分类统计';

  @override
  String get analyticsExpenseRatio => '支出占比';

  @override
  String get analyticsThisWeek => '本周';

  @override
  String get analyticsBackToThisWeek => '回到本周';

  @override
  String get analyticsBackToThisMonth => '回到本月';

  @override
  String get analyticsBackToThisYear => '回到今年';

  @override
  String analyticsWeekN(int week) {
    return '第$week周';
  }

  @override
  String get analyticsSelectWeek => '选择周';

  @override
  String get ledgersTitle => '账本管理';

  @override
  String get ledgersArchivedTitle => '归档账本';

  @override
  String get ledgersArchivedLabel => '已归档';

  @override
  String get ledgersArchive => '归档账本';

  @override
  String get ledgersRestore => '恢复使用';

  @override
  String get ledgersArchiveSuccess => '账本已归档';

  @override
  String get ledgersRestoreSuccess => '账本已恢复使用';

  @override
  String get ledgersArchivedRestoreRequired => '账本已归档，请先恢复使用';

  @override
  String get ledgersNew => '添加账本';

  @override
  String get ledgersClear => '清空账本';

  @override
  String ledgersClearMessage(Object name) {
    return '确定要清空账本\"$name\"的所有账单吗？此操作不可恢复。\\n账本本身会保留，仅删除账单数据。';
  }

  @override
  String get ledgerDefaultName => '默认账本';

  @override
  String get ledgersEdit => '编辑账本';

  @override
  String get ledgersDelete => '删除账本';

  @override
  String get ledgersDeleteConfirm => '删除账本';

  @override
  String get ledgersDeleteMessage =>
      '确定要删除该账本及其全部记录吗？此操作不可恢复。\\n若云端存在备份，也会一并删除。';

  @override
  String get ledgersDeleted => '已删除';

  @override
  String get ledgersClearTitle => '清空账本';

  @override
  String get ledgersClearSuccess => '账本已清空';

  @override
  String get ledgersCreateSuccess => '账本创建成功';

  @override
  String get ledgerNameLabel => '账本名称';

  @override
  String get ledgerNameHint => '请输入账本名称';

  @override
  String get ledgersDefaultLedgerName => '默认账本';

  @override
  String get ledgersCurrency => '币种';

  @override
  String get ledgersMonthStartDay => '每月起始日';

  @override
  String get ledgersMonthStartDayHint =>
      '统计与预算以所选日期（1~31日）作为每月周期起点。当月没有该日期时，自动取当月最后一天（30、29或28日）。';

  @override
  String get ledgersMonthStartDayNatural => '1日（自然月）';

  @override
  String ledgersMonthStartDayValue(int day) {
    return '每月$day日';
  }

  @override
  String get ledgersSearchCurrency => '搜索：中文或代码';

  @override
  String get ledgersCreate => '添加账本';

  @override
  String ledgersRecords(String count) {
    return '笔数：$count';
  }

  @override
  String ledgersExpense(String expense) {
    return '支出：$expense';
  }

  @override
  String get ledgersEmpty => '暂无账本';

  @override
  String get ledgersSectionLocal => '本地账本';

  @override
  String get ledgersSectionCloud => '云端账本';

  @override
  String get joinSharedTitle => '加入共享账本';

  @override
  String get joinSharedCodeHint => '输入邀请码';

  @override
  String get joinSharedQuery => '查询';

  @override
  String get joinSharedQueryFailed => '邀请码无效或已过期';

  @override
  String get joinSharedAlreadyOwner => '你已经是该账本的 Owner，无需通过邀请码加入';

  @override
  String get joinSharedAccept => '接受邀请';

  @override
  String get joinSharedSuccess => '已加入账本';

  @override
  String get joinSharedNeedLogin => '加入共享账本需先登录';

  @override
  String get joinSharedPreviewTitle => '邀请详情';

  @override
  String get ledgersActionMoveToCloud => '移动到云端';

  @override
  String get ledgersActionMoveToLocal => '移动到本地';

  @override
  String get ledgersActionCopyToLocal => '复制到本地';

  @override
  String ledgersMoveToCloudMessage(String name) {
    return '账本\"$name\"的数据将上传到云端，并在各设备间同步。';
  }

  @override
  String ledgersMoveToLocalMessage(String name) {
    return '账本\"$name\"将从云端删除，仅保留在这台设备上，其他设备将不再能看到它。';
  }

  @override
  String ledgersCopyToLocalMessage(String name) {
    return '将账本\"$name\"复制一份到本地，云端原账本保持不变。';
  }

  @override
  String get ledgersMoveToCloudSuccess => '已移动到云端';

  @override
  String get ledgersMoveToLocalSuccess => '已移动到本地';

  @override
  String get ledgersCopyToLocalSuccess => '已复制到本地';

  @override
  String ledgersSwitched(String name) {
    return '已切换到账本\"$name\"';
  }

  @override
  String get categoryTitle => '分类管理';

  @override
  String get categoryExpense => '支出';

  @override
  String get categoryEmpty => '暂无分类';

  @override
  String get importReading => '读取文件中…';

  @override
  String get importPreparing => '准备中…';

  @override
  String get importConfirmMapping => '确认映射';

  @override
  String get importCategoryMapping => '分类映射';

  @override
  String get importNoDataParsed => '未解析到任何数据，请返回上一页检查 CSV 内容或分隔符。';

  @override
  String get importFieldAmount => '金额';

  @override
  String get importFieldNote => '备注';

  @override
  String get importNextStep => '下一步';

  @override
  String get importPreviousStep => '上一步';

  @override
  String get importStartImport => '开始导入';

  @override
  String get importInProgress => '正在导入…';

  @override
  String get importFetchingRates => '正在获取汇率…';

  @override
  String get importXlsxFormulaError => '检测到公式单元格，请先在 Excel 中另存为值后重试';

  @override
  String get importPrecheckTitle => '导入预检查';

  @override
  String importProgressRunning(Object done, Object total) {
    return '已处理：$done/$total';
  }

  @override
  String get importCancelled => '（已取消）';

  @override
  String get mineTitle => '我的';

  @override
  String get mineLanguageSettings => '语言设置';

  @override
  String get mineDiagnosticsLogExport => '导出诊断日志';

  @override
  String get diagnosticsLogEmpty => '暂无可导出的日志';

  @override
  String get languageTitle => '语言设置';

  @override
  String get languageChinese => '简体中文';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSystemDefault => '跟随系统';

  @override
  String get mineCloudService => '备份与云同步';

  @override
  String get cloudBackupUrlLabel => '服务地址';

  @override
  String get cloudBackupAnonKeyLabel => 'Anon Key';

  @override
  String get cloudBackupBucketLabel => '存储桶';

  @override
  String get cloudBackupAccountLabel => '账号';

  @override
  String get cloudBackupPasswordLabel => '密码';

  @override
  String get cloudBackupUsernameLabel => '用户名';

  @override
  String get cloudBackupRemotePathLabel => '远程路径';

  @override
  String get cloudBackupEndpointLabel => 'Endpoint';

  @override
  String get cloudBackupRegionLabel => 'Region';

  @override
  String get cloudBackupAccessKeyLabel => 'Access Key';

  @override
  String get cloudBackupSecretKeyLabel => 'Secret Key';

  @override
  String get cloudBackupSslLabel => '使用 SSL';

  @override
  String get cloudBackupPortLabel => '端口';

  @override
  String get cloudBackupNotConfigured => '未配置';

  @override
  String get cloudBackupConfiguredInactive => '已配置，当前未使用';

  @override
  String get cloudBackupActiveNoSuccess => '当前使用 · 尚无成功备份';

  @override
  String cloudBackupActiveLastSuccess(String time) {
    return '当前使用 · 上次成功 $time';
  }

  @override
  String get mineCategoryManagement => '分类管理';

  @override
  String get mineReminderSettings => '通知设置';

  @override
  String get categoryEditTitle => '编辑分类';

  @override
  String get categoryNewTitle => '添加分类';

  @override
  String get categoryDetailTooltip => '分类汇总';

  @override
  String get categoryDefaultTitle => '默认分类';

  @override
  String get categoryNameLabel => '分类名称';

  @override
  String get categoryNameHint => '请输入分类名称';

  @override
  String get categoryIconLabel => '分类图标';

  @override
  String get categoryCurrentIcon => '当前图标';

  @override
  String get categorySaveError => '保存失败';

  @override
  String categoryUpdated(Object name) {
    return '分类\"$name\"已更新';
  }

  @override
  String categoryCreated(Object name) {
    return '分类\"$name\"已创建';
  }

  @override
  String get categoryCannotDelete => '无法删除';

  @override
  String get categoryClearUnused => '清理未使用分类';

  @override
  String categoryClearUnusedMessage(Object count) {
    return '确定要删除 $count 个未使用的分类吗？此操作无法撤销。';
  }

  @override
  String get categoryClearUnusedListTitle => '将被删除的分类：';

  @override
  String get categoryClearUnusedEmpty => '暂无未使用的分类';

  @override
  String categoryClearUnusedSuccess(Object count) {
    return '已删除 $count 个分类';
  }

  @override
  String get categoryClearUnusedFailed => '清空失败';

  @override
  String get categoryDeleteError => '删除失败';

  @override
  String get categoryParentCategoryTitle => '所属分类';

  @override
  String get categorySelectParentHint => '请选择所属分类';

  @override
  String get categorySelectParentTitle => '选择所属分类';

  @override
  String get categoryHasSubCategories => '此分类包含子分类，无法更改所属分类';

  @override
  String get categorySearchCategory => '搜索分类';

  @override
  String get categoryTopLevelLabel => '分类';

  @override
  String get categorySecondLevelLabel => '子分类';

  @override
  String get appearanceThemeMode => '显示模式';

  @override
  String get appearanceThemeModeSystem => '跟随系统';

  @override
  String get appearanceThemeModeLight => '亮色模式';

  @override
  String get appearanceThemeModeDark => '暗黑模式';

  @override
  String get reminderTitle => '记账提醒';

  @override
  String get reminderBody => '别忘了记录今天的支出哦 💰';

  @override
  String get reminderDailyTitle => '记账提醒';

  @override
  String get reminderTimeTitle => '每日提醒时间';

  @override
  String get commonSelectTime => '选择时间';

  @override
  String get reminderPermissionRequired => '请在系统设置中允许通知，并开启对应提醒渠道';

  @override
  String get reminderCheckBattery => '耗电管理';

  @override
  String get reminderStatusUnavailable => '暂时无法读取状态，请稍后重试';

  @override
  String get reminderStatusLoading => '正在读取系统设置…';

  @override
  String get reminderChannelNotCreated => '尚未创建';

  @override
  String get reminderBatteryIgnored => '耗电管理：已豁免系统省电限制';

  @override
  String get reminderBatteryNotIgnored => '耗电管理：未豁免系统省电限制';

  @override
  String get reminderCheckChannel => '通知管理';

  @override
  String get reminderStatusNotificationLabel => '通知';

  @override
  String get reminderStatusImportanceLabel => '重要性';

  @override
  String get reminderStatusSoundLabel => '声音';

  @override
  String get reminderStatusVibrationLabel => '振动';

  @override
  String get reminderStatusDndLabel => '勿扰';

  @override
  String get reminderStatusOn => '开启';

  @override
  String get reminderStatusOff => '关闭';

  @override
  String get reminderStatusDndBypass => '允许打扰';

  @override
  String get reminderStatusDndFollow => '遵循系统';

  @override
  String get reminderImportanceHigh => '高';

  @override
  String get reminderImportanceDefault => '默认';

  @override
  String get reminderImportanceLow => '低';

  @override
  String get reminderImportanceMin => '最低';

  @override
  String get reminderImportanceNone => '关闭';

  @override
  String get reminderImportanceUnknown => '未知';

  @override
  String get reminderOpenAppSettings => '应用设置';

  @override
  String get reminderAutoStartSettings => '自启动设置';

  @override
  String get reminderAutoStartAdvice =>
      '当前设备无法直接打开自启动页面，请在系统设置中手动开启。\n\n一加、OPPO、realme：设置 → 应用 → 自启动 → 芝麻记。\n\n其他设备：搜索“自启动”或“应用启动管理”，允许芝麻记自启动。菜单名称可能因系统版本不同。';

  @override
  String get reminderDescription =>
      '设置仅对当前设备生效。关闭通知会暂停所有提醒，并保留各项配置。纪念日按天合并提醒，预先安排未来一年，在打开应用、日期或记录变化时更新。';

  @override
  String get reminderAndroidInstructions =>
      '• 在通知管理中分别开启记账、纪念日和健身休息提醒，声音与振动也在此设置。\n• 允许“闹钟和提醒”权限，减少提醒延迟。系统可能显示下一次闹钟标志；记账和纪念日使用普通通知，健身休息结束按设置发出声音或振动。\n• 后台运行和自启动需分别开启。耗电管理状态仅反映系统省电豁免，厂商限制需单独检查。\n• 强行停止应用可能清除提醒排期，重新打开芝麻记可恢复未来提醒。静音和勿扰模式可能影响提示声音。';

  @override
  String get categoryDetailLoadFailed => '加载失败，请重试';

  @override
  String get categoryDetailSummaryTitle => '分类汇总';

  @override
  String get categoryDetailTotalCount => '总笔数';

  @override
  String get categoryDetailTotalAmount => '总金额';

  @override
  String get categoryDetailAverageAmount => '平均金额';

  @override
  String get categoryDetailSortTitle => '排序';

  @override
  String get categoryDetailSortTimeDesc => '时间↓';

  @override
  String get categoryDetailSortTimeAsc => '时间↑';

  @override
  String get categoryDetailSortAmountDesc => '金额↓';

  @override
  String get categoryDetailSortAmountAsc => '金额↑';

  @override
  String get categoryDetailNoTransactions => '暂无交易记录';

  @override
  String get categoryDetailNoTransactionsSubtext => '该分类下暂无交易记录';

  @override
  String categoryMigrationTransactionLabel(int count) {
    return '$count笔';
  }

  @override
  String categoryTemplateSelectedCount(int count) {
    return '本次已勾选 $count 项';
  }

  @override
  String get categoryTemplateSelectAll => '全选';

  @override
  String get categoryTemplateDeselectAll => '取消全选';

  @override
  String get categoryTemplateConfirmTitle => '确认添加';

  @override
  String categoryTemplateConfirmMessage(int count) {
    return '确定将勾选的 $count 个分类加入分类表吗？';
  }

  @override
  String categoryTemplateAddSuccess(int count) {
    return '已添加 $count 个分类';
  }

  @override
  String get categoryManageAdd => '添加分类';

  @override
  String get categoryManageDelete => '批量删除分类';

  @override
  String get categoryManageConfirmDelete => '确认删除';

  @override
  String get categoryManageReorderHint => '长按调整分类顺序';

  @override
  String get categorySelectParentsTitle => '选择父分类';

  @override
  String get categoryChildrenTitle => '子分类';

  @override
  String categoryManageSubcategoryCount(int count) {
    return '子分类：$count';
  }

  @override
  String categorySubcategoryCount(int count) {
    return '$count 个子分类';
  }

  @override
  String categoryTransactionBreakdown(int direct, int total) {
    return '直属交易 $direct 笔 · 共 $total 笔';
  }

  @override
  String get categorySharedManageBannerOwner => '共享账本：分类的新增、修改、删除会同步给所有成员';

  @override
  String get categorySharedManageBannerEditor =>
      '共享账本记账使用所有者的分类；此处的编辑仅影响你的个人分类';

  @override
  String get categorySortSaveFailed => '排序保存失败，请重试';

  @override
  String get categoryDeleteOptionAll => '删除分类及其全部子分类和数据';

  @override
  String get categoryDeleteOptionMigrate => '删除分类及其子分类并迁移所有数据到其他分类';

  @override
  String get categoryDeleteOptionPromote => '删除分类及其直接数据，子分类及其数据独立保留';

  @override
  String get categoryDeleteSelectedTitle => '删除选中的分类';

  @override
  String categoryDeleteSelectedSubtitleWithSub(int count) {
    return '确定要删除 $count 个选中分类并且清空分类下的数据吗？（包含子分类和数据）此操作无法撤销。';
  }

  @override
  String categoryDeleteSelectedSubtitleWithoutSub(int count) {
    return '确定要删除 $count 个选中分类并且清空分类下的数据吗？（不含子分类和数据）此操作无法撤销。';
  }

  @override
  String get categoryMigrateSelectTargetTitle => '选择数据迁移到的分类';

  @override
  String get categoryMigrateConfirmButton => '确定（迁移分类数据并删除分类）';

  @override
  String categoryMigrateChildLabel(Object parent) {
    return '所属：$parent';
  }

  @override
  String get subcategoryAdd => '添加子分类';

  @override
  String get subcategoryDelete => '批量删除';

  @override
  String get subcategoryDeleteOptionAll => '删除分类和分类下的所有数据';

  @override
  String get subcategoryDeleteOptionMigrate => '删除分类并迁移分类下的所有数据到其他分类';

  @override
  String subcategoryDeleteSelectedSubtitle(int count) {
    return '确定要删除 $count 个选中分类并且清空分类下的数据吗？此操作无法撤销。';
  }

  @override
  String get subcategoryEmpty => '暂无子分类';

  @override
  String get cloudFirstSaveSwitchTitle => '配置已保存';

  @override
  String get cloudFirstSaveSwitchMessage => '是否立即切换到该云服务作为当前同步配置?';

  @override
  String get cloudSaveOnlyNoSwitch => '暂不切换';

  @override
  String get cloudSaveAndSwitch => '立即切换';

  @override
  String get cloudClearConfig => '清除配置';

  @override
  String get cloudClearConfigConfirmTitle => '清除云端配置';

  @override
  String get cloudClearConfigConfirmMessage =>
      '确定要清除该云端服务的配置吗？\n云端已备份的数据不会被删除，你可以随时重新配置并恢复。';

  @override
  String get cloudClearConfigDone => '配置已清除';

  @override
  String get authLogin => '登录';

  @override
  String get authPassword => '密码';

  @override
  String get authErrorInvalidCredentials => '手机号或密码错误';

  @override
  String get authErrorRateLimit => '操作过于频繁，请稍后再试。';

  @override
  String get authErrorNetworkIssue => '网络异常，请检查网络后重试。';

  @override
  String get authErrorServerNotConfigured =>
      '此版本未配置账号服务器，暂时无法登录或注册。你可以返回并继续使用本地功能。';

  @override
  String get exportCsvHeaderType => '类型';

  @override
  String get exportCsvHeaderCategory => '分类';

  @override
  String get exportCsvHeaderSubCategory => '子分类';

  @override
  String get exportCsvHeaderAmount => '金额';

  @override
  String get exportCsvHeaderNote => '备注';

  @override
  String get exportCsvHeaderTime => '时间';

  @override
  String get exportSuccessTitle => '导出成功';

  @override
  String get exportFailedTitle => '导出失败';

  @override
  String get exportTypeExpense => '支出';

  @override
  String get currencyCNY => '人民币';

  @override
  String get currencyUSD => '美元';

  @override
  String get currencyEUR => '欧元';

  @override
  String get currencyJPY => '日元';

  @override
  String get currencyHKD => '港币';

  @override
  String get currencyTWD => '新台币';

  @override
  String get currencyGBP => '英镑';

  @override
  String get currencyAUD => '澳元';

  @override
  String get currencyCAD => '加元';

  @override
  String get currencyKRW => '韩元';

  @override
  String get currencySGD => '新加坡元';

  @override
  String get currencyMYR => '马来西亚林吉特';

  @override
  String get currencyTHB => '泰铢';

  @override
  String get currencyIDR => '印尼卢比';

  @override
  String get currencyPHP => '菲律宾比索';

  @override
  String get currencyVND => '越南盾';

  @override
  String get currencyINR => '印度卢比';

  @override
  String get currencyRUB => '俄罗斯卢布';

  @override
  String get currencyBYN => '白俄罗斯卢布';

  @override
  String get currencyNZD => '新西兰元';

  @override
  String get currencyCHF => '瑞士法郎';

  @override
  String get currencySEK => '瑞典克朗';

  @override
  String get currencyNOK => '挪威克朗';

  @override
  String get currencyDKK => '丹麦克朗';

  @override
  String get currencyBRL => '巴西雷亚尔';

  @override
  String get currencyMXN => '墨西哥比索';

  @override
  String get currencyTRY => '土耳其里拉';

  @override
  String get currencyZAR => '南非兰特';

  @override
  String get currencyAED => '阿联酋迪拉姆';

  @override
  String get currencySAR => '沙特里亚尔';

  @override
  String get currencyPLN => '波兰兹罗提';

  @override
  String get currencyCZK => '捷克克朗';

  @override
  String get currencyHUF => '匈牙利福林';

  @override
  String get currencyARS => '阿根廷比索';

  @override
  String get currencyCLP => '智利比索';

  @override
  String get currencyCOP => '哥伦比亚比索';

  @override
  String get currencyPEN => '秘鲁索尔';

  @override
  String get currencyEGP => '埃及镑';

  @override
  String get currencyNGN => '尼日利亚奈拉';

  @override
  String get currencyKZT => '哈萨克斯坦坚戈';

  @override
  String get currencyUAH => '乌克兰格里夫纳';

  @override
  String get currencyILS => '以色列新谢克尔';

  @override
  String get currencyPKR => '巴基斯坦卢比';

  @override
  String get currencyBDT => '孟加拉塔卡';

  @override
  String get currencyLKR => '斯里兰卡卢比';

  @override
  String get currencyMMK => '缅甸元';

  @override
  String get recurringTransactionEnabled => '启用';

  @override
  String get recurringTransactionDisabled => '关闭';

  @override
  String get recurringTransactionTitle => '周期账单';

  @override
  String get recurringTransactionAdd => '添加周期账单';

  @override
  String get recurringTransactionEdit => '编辑周期账单';

  @override
  String get recurringTransactionFrequency => '周期频率';

  @override
  String get recurringTransactionDaily => '每天';

  @override
  String get recurringTransactionWeekly => '每周';

  @override
  String get recurringTransactionMonthly => '每月';

  @override
  String get recurringTransactionYearly => '每年';

  @override
  String get recurringTransactionInterval => '间隔';

  @override
  String get recurringTransactionDayOfMonth => '每月第几天';

  @override
  String get recurringTransactionStartDate => '开始日期';

  @override
  String get recurringTransactionEndDate => '结束日期';

  @override
  String get recurringTransactionNoEndDate => '永久周期';

  @override
  String get recurringTransactionDeleteConfirm => '确定要删除这个周期账单吗？';

  @override
  String get recurringTransactionEndBeforeStart => '结束日期不能早于开始日期';

  @override
  String recurringTransactionEveryNDays(int n) {
    return '每 $n 天';
  }

  @override
  String recurringTransactionEveryNWeeks(int n) {
    return '每 $n 周';
  }

  @override
  String recurringTransactionEveryNMonths(int n) {
    return '每 $n 个月';
  }

  @override
  String recurringTransactionEveryNYears(int n) {
    return '每 $n 年';
  }

  @override
  String get ledgerSelectTitle => '选择账本';

  @override
  String get cloudTestConnection => '测试连接';

  @override
  String cloudLastTestTime(String time) {
    return '上次测试时间：$time';
  }

  @override
  String get cloudLocalStorageTitle => '本地存储';

  @override
  String get cloudLocalStorageSubtitle => '数据仅保存在本地设备';

  @override
  String get localBackupPageTitle => '本地存储';

  @override
  String get localBackupAutoTitle => '自动本地备份';

  @override
  String get localBackupAutoSubtitle => '每天首次打开应用时自动备份数据库快照';

  @override
  String get localBackupNowTooltip => '立即备份';

  @override
  String get localBackupSuccess => '备份成功';

  @override
  String get localBackupFailed => '备份失败，请检查可用存储空间';

  @override
  String get localBackupListHint => '选择一个数据进行恢复：';

  @override
  String get localBackupImportFromFile => '导入文件恢复';

  @override
  String get localBackupImportInvalidFile => '请选择 .snbak 格式的备份文件';

  @override
  String get localBackupListEmpty => '暂无备份';

  @override
  String get cloudCustomSupabaseTitle => '自定义 Supabase';

  @override
  String get cloudCustomSupabaseSubtitle => '点击配置自建Supabase服务';

  @override
  String get cloudCustomWebdavTitle => '自定义 WebDAV';

  @override
  String get cloudCustomWebdavSubtitle => '点击配置坚果云/Nextcloud等';

  @override
  String get cloudCustomS3Title => 'S3 协议存储';

  @override
  String get cloudCustomS3Subtitle => 'AWS S3 / Cloudflare R2 / MinIO';

  @override
  String get cloudTabOffline => '离线模式';

  @override
  String get cloudTabBackup => '备份同步';

  @override
  String get cloudBackupEntryLocalOnly => '仅本地备份';

  @override
  String get cloudBackupEntryFailed => '上次备份失败，将自动重试';

  @override
  String get cloudBackupStatusTitle => '备份状态';

  @override
  String get cloudBackupUploadNow => '立即上传到云端';

  @override
  String get cloudBackupUploading => '正在上传…';

  @override
  String get cloudBackupUploadSuccess => '上传成功';

  @override
  String get cloudBackupRestoreFromCloud => '从云端恢复';

  @override
  String get cloudBackupDownloading => '正在下载…';

  @override
  String get cloudBackupDownloadSuccess => '已下载，即将打开恢复页';

  @override
  String get cloudBackupDownloadFailed => '下载失败，请检查云端配置与网络';

  @override
  String get cloudBackupNoRemote => '云端暂无备份';

  @override
  String get cloudBackupAutoSyncTitle => '自动备份到云端';

  @override
  String get cloudBackupAutoSyncSubtitle => '每次自动备份时同步上传到云端';

  @override
  String get localBackupRestoreHint => '点击备份进入恢复流程';

  @override
  String get cloudStatusNotTested => '未测试';

  @override
  String get cloudStatusNormal => '连接正常';

  @override
  String get cloudStatusFailed => '连接失败';

  @override
  String get cloudTestSuccessMessage => '连接正常,配置有效';

  @override
  String get cloudTestFailedMessage => '连接失败';

  @override
  String get cloudSwitchConfirmTitle => '切换云服务';

  @override
  String get cloudSwitchConfirmMessage => '切换云服务将登出当前账号,确认切换?';

  @override
  String get cloudSwitchFailedTitle => '切换失败';

  @override
  String get cloudSwitchFailedConfigMissing => '请先配置该云服务';

  @override
  String get cloudConfigInvalidMessage => '请填写完整信息';

  @override
  String get cloudSaveFailed => '保存失败';

  @override
  String cloudSwitchedTo(String type) {
    return '已切换到$type';
  }

  @override
  String get cloudConfigureSupabaseTitle => '配置 Supabase';

  @override
  String get cloudConfigureWebdavTitle => '配置 WebDAV';

  @override
  String get cloudConfigureS3Title => '配置 S3';

  @override
  String get welcomeHomeBookkeeping => '记账';

  @override
  String get welcomeHomeAnniversary => '纪念日';

  @override
  String get welcomeHomeFitness => '健身';

  @override
  String get welcomeHomeMemo => '备忘录';

  @override
  String get calendarToday => '回到今天';

  @override
  String get commonUncategorized => '未分类';

  @override
  String get appLockTitle => '应用上锁';

  @override
  String get appLockEnable => '启用应用锁';

  @override
  String get appLockEnableDesc => '启动和切回应用时需要验证身份';

  @override
  String get appLockSetPin => '设置密码';

  @override
  String get appLockChangePin => '修改密码';

  @override
  String get appLockVerifyPin => '验证密码';

  @override
  String get appLockVerifyCurrentPin => '请输入当前密码';

  @override
  String get appLockSetNewPin => '请设置新密码';

  @override
  String get appLockConfirmPin => '请再次输入密码';

  @override
  String get appLockEnterPin => '请输入密码';

  @override
  String get appLockPinSetSuccess => '密码设置成功';

  @override
  String get appLockDisabled => '应用锁已关闭';

  @override
  String get appLockBiometric => '生物识别解锁';

  @override
  String get appLockBiometricDesc => '使用Face ID或指纹快速解锁';

  @override
  String get appLockBiometricReason => '请验证身份以解锁芝麻记';

  @override
  String get appLockTimeout => '自动锁定时间';

  @override
  String get appLockTimeoutImmediate => '立即';

  @override
  String get appLockTimeout1Min => '1分钟后';

  @override
  String get appLockTimeout5Min => '5分钟后';

  @override
  String get appLockTimeout15Min => '15分钟后';

  @override
  String dayOfMonth(int day) {
    return '每月$day日';
  }

  @override
  String get sharedRoleOwner => '所有者';

  @override
  String get sharedRoleEditor => '编辑者';

  @override
  String get commonCopied => '已复制';

  @override
  String get sharedInviteFormRole => '角色';

  @override
  String get sharedInviteFormExpiry => '有效期';

  @override
  String sharedInviteExpiryDays(int n) {
    return '$n 天';
  }

  @override
  String get sharedInviteGenerate => '生成邀请码';

  @override
  String get sharedInviteGenerateAnother => '重新生成邀请码';

  @override
  String get sharedInviteCopyCode => '复制邀请码';

  @override
  String get sharedInviteShareCode => '分享邀请码';

  @override
  String sharedInviteExpiresAt(String dt) {
    return '邀请将在 $dt 失效';
  }

  @override
  String get sharedInviteWarning => '邀请码仅可使用一次。重新生成将使本账本此前尚未使用的邀请码失效。';

  @override
  String get sharedInviteInstruction =>
      '请对方从记账首页进入账本列表，再选择加入共享账本。 新邀请码生成成功后，此账本之前未使用的邀请码自动失效。';

  @override
  String sharedInviteShareText(String ledger, String code) {
    return '邀请你加入芝麻记共享账本「$ledger」\n\n邀请码:$code\n\n打开芝麻记 → 我的 → 加入共享账本，输入此码即可。';
  }

  @override
  String get ledgerAaDescription => '记录成员各自承担的费用';

  @override
  String ledgerMemberCount(int count) {
    return '$count 人';
  }

  @override
  String get ledgerOwnerDescription => '管理账本与成员';

  @override
  String get ledgerEditorDescription => '共同记账与编辑';

  @override
  String ledgerInviteDescription(String ledger) {
    return '邀请朋友加入「$ledger」，一起记账。';
  }

  @override
  String get ledgerInviteRoleDescription => '可查看和编辑账本中的记录。';

  @override
  String get ledgerInviteMembers => '邀请成员';

  @override
  String get sharedMembersStatsAllTime => '全部时间';

  @override
  String sharedMembersStatsSummary(
    int memberCount,
    int txCount,
    String currency,
  ) {
    return '$memberCount 位支出人 · $txCount 笔支出 · $currency';
  }

  @override
  String get sharedMembersStatsDistribution => '支出分布';

  @override
  String get sharedMembersStatsSortHint => '按支出金额从高到低';

  @override
  String get sharedMembersStatsScopeHint =>
      '按支出人统计，金额折算为本位币；未指定支出人的记录不计入。此处为实际支出，不代表 AA 应摊金额。';

  @override
  String get ledgerBasicSettings => '基本设置';

  @override
  String get ledgerAaLabel => 'AA 分摊';

  @override
  String get ledgerMembersTitle => '账本成员';

  @override
  String get ledgerVirtualMembersTitle => '虚拟成员';

  @override
  String get sharedMembersExpenseTotal => '成员支出合计';

  @override
  String get sharedMembersPageTitle => '成员管理';

  @override
  String get ledgersLeaveAndDelete => '退出并删除';

  @override
  String get ledgersLeaveAndDeleteConfirm => '退出并删除账本';

  @override
  String ledgersLeaveAndDeleteMessage(String name) {
    return '确定要退出并删除共享账本「$name」吗？\\n退出后云端将移除你的成员身份，本地数据全部清空，且无法再访问其中的交易。';
  }

  @override
  String get ledgersLeaveAndDeleteSuccess => '已退出并删除账本';

  @override
  String get ledgersDeleteShared => '删除共享账本';

  @override
  String get ledgersDeleteSharedConfirm => '删除共享账本';

  @override
  String ledgersDeleteSharedMessage(String name) {
    return '确定要删除共享账本「$name」吗？\\n此操作会一并移除所有协作者并清空他们的本地数据，不可恢复。';
  }

  @override
  String get ledgersDeleteSharedSuccess => '已删除共享账本';

  @override
  String get sharedMembersRemoveTitle => '移除成员';

  @override
  String get sharedMembersRemoveCta => '移除该成员';

  @override
  String sharedMembersRemoveConfirm(String name) {
    return '确定移除 $name?ta 将立即失去对该账本的访问。';
  }

  @override
  String get sharedMembersRemoved => '已移除成员';

  @override
  String get sharedMembersRemoveFailed => '移除成员失败，请稍后重试';

  @override
  String get sharedMembersSaveFirst => '请先保存账本';

  @override
  String get sharedMembersLoadFailed => '成员列表加载失败';

  @override
  String get sharedMembersRetry => '重试';

  @override
  String sharedTxCreatedBy(String name) {
    return '$name 创建';
  }

  @override
  String sharedTxEditedBy(String name) {
    return '$name 最后编辑';
  }

  @override
  String sharedTxCreatedAndEditedBy(String name) {
    return '$name 创建并编辑';
  }

  @override
  String get sharedMembersStatsTitle => '成员支出';

  @override
  String get sharedMembersStatsEmpty => '暂无记账';

  @override
  String sharedMembersStatsTxCount(int count) {
    return '$count笔';
  }

  @override
  String get exchangeRatePageTitle => '汇率管理';

  @override
  String get rateSourceAuto => '自动';

  @override
  String get rateSourceManual => '手动';

  @override
  String rateUpdatedAt(String date) {
    return '$date 更新';
  }

  @override
  String get rateNotFetched => '未获取';

  @override
  String get rateEditTitle => '编辑汇率';

  @override
  String rateInverseHint(String base, String rate, String quote) {
    return '反向参考:1 $base ≈ $rate $quote';
  }

  @override
  String get rateResetToAuto => '恢复自动';

  @override
  String get rateRefreshSuccess => '汇率已更新';

  @override
  String get rateRefreshFailed => '获取失败,可手动设置汇率';

  @override
  String get rateDisclaimer => '数据来源:开源汇率数据,每日更新;折算仅供参考,可能与银行实际牌价有差异。';

  @override
  String get txRateLabel => '汇率';

  @override
  String get txRateMissingHint => '请手动填写本笔汇率后保存';

  @override
  String get ledgerBaseCurrencyLabel => '账本币种';

  @override
  String statsConvertedFootnote(Object currency) {
    return '含外币,已按各笔记账时汇率折算为 $currency';
  }

  @override
  String get ledgerCurrencyChangeRecalcHint => '修改本位币将按当前汇率重算全部历史交易的折算值';

  @override
  String get ledgerCurrencyChangeRecalcWarning =>
      '历史折算值将按最新汇率重算并覆盖，往返切换（切走再切回）也无法还原原始折算值';

  @override
  String get recalcForeignTxBanner => '检测到该账本有未折算的外币交易';

  @override
  String get recalcForeignTxAction => '按当前汇率重算折算';

  @override
  String recalcForeignTxDone(Object count) {
    return '已重算 $count 笔外币交易的折算值';
  }

  @override
  String get txCurrencyPickerTitle => '选择币种';

  @override
  String get txAddEntryTitle => '记一笔';

  @override
  String get txDeleteLongPress => '长按清空';

  @override
  String get txSelectDateTimeTitle => '选择交易时间';

  @override
  String get txSelectDateTimeHint => '上下滑动数字以选择时间';

  @override
  String get txEditCategory => '编辑分类';

  @override
  String get txEditCategoryReadOnly => '编辑分类（共享账本只读）';

  @override
  String get txLedgerBaseCurrency => '账本币种';

  @override
  String recalcSyncCountHint(Object count) {
    return '将重算并同步 $count 笔交易';
  }

  @override
  String get analyticsLoadFailed => '加载失败，请重试';

  @override
  String get analyticsRetry => '重试';

  @override
  String get exportCsvHeaderCurrency => '币种';

  @override
  String get importFieldCurrency => '币种';

  @override
  String get currencyMOP => '澳门元';

  @override
  String get currencyMNT => '蒙古图格里克';

  @override
  String get currencyKPW => '朝鲜元';

  @override
  String get currencyKHR => '柬埔寨瑞尔';

  @override
  String get currencyLAK => '老挝基普';

  @override
  String get currencyBND => '文莱元';

  @override
  String get currencyNPR => '尼泊尔卢比';

  @override
  String get currencyBTN => '不丹努尔特鲁姆';

  @override
  String get currencyMVR => '马尔代夫拉菲亚';

  @override
  String get currencyAFN => '阿富汗尼';

  @override
  String get currencyUZS => '乌兹别克斯坦索姆';

  @override
  String get currencyTJS => '塔吉克斯坦索莫尼';

  @override
  String get currencyTMT => '土库曼斯坦马纳特';

  @override
  String get currencyKGS => '吉尔吉斯斯坦索姆';

  @override
  String get currencyQAR => '卡塔尔里亚尔';

  @override
  String get currencyKWD => '科威特第纳尔';

  @override
  String get currencyBHD => '巴林第纳尔';

  @override
  String get currencyOMR => '阿曼里亚尔';

  @override
  String get currencyJOD => '约旦第纳尔';

  @override
  String get currencyLBP => '黎巴嫩镑';

  @override
  String get currencyIQD => '伊拉克第纳尔';

  @override
  String get currencyIRR => '伊朗里亚尔';

  @override
  String get currencyYER => '也门里亚尔';

  @override
  String get currencySYP => '叙利亚镑';

  @override
  String get currencyGEL => '格鲁吉亚拉里';

  @override
  String get currencyAMD => '亚美尼亚德拉姆';

  @override
  String get currencyAZN => '阿塞拜疆马纳特';

  @override
  String get currencyRON => '罗马尼亚列伊';

  @override
  String get currencyBGN => '保加利亚列弗';

  @override
  String get currencyRSD => '塞尔维亚第纳尔';

  @override
  String get currencyISK => '冰岛克朗';

  @override
  String get currencyMDL => '摩尔多瓦列伊';

  @override
  String get currencyALL => '阿尔巴尼亚列克';

  @override
  String get currencyMKD => '北马其顿第纳尔';

  @override
  String get currencyBAM => '波黑可兑换马克';

  @override
  String get currencyGIP => '直布罗陀镑';

  @override
  String get currencyGTQ => '危地马拉格查尔';

  @override
  String get currencyHNL => '洪都拉斯伦皮拉';

  @override
  String get currencyNIO => '尼加拉瓜科多巴';

  @override
  String get currencyCRC => '哥斯达黎加科朗';

  @override
  String get currencyPAB => '巴拿马巴波亚';

  @override
  String get currencyDOP => '多米尼加比索';

  @override
  String get currencyCUP => '古巴比索';

  @override
  String get currencyJMD => '牙买加元';

  @override
  String get currencyTTD => '特立尼达和多巴哥元';

  @override
  String get currencyBSD => '巴哈马元';

  @override
  String get currencyBBD => '巴巴多斯元';

  @override
  String get currencyBZD => '伯利兹元';

  @override
  String get currencyHTG => '海地古德';

  @override
  String get currencyKYD => '开曼群岛元';

  @override
  String get currencyAWG => '阿鲁巴弗罗林';

  @override
  String get currencyBMD => '百慕大元';

  @override
  String get currencyUYU => '乌拉圭比索';

  @override
  String get currencyPYG => '巴拉圭瓜拉尼';

  @override
  String get currencyBOB => '玻利维亚诺';

  @override
  String get currencyVES => '委内瑞拉玻利瓦尔';

  @override
  String get currencyGYD => '圭亚那元';

  @override
  String get currencySRD => '苏里南元';

  @override
  String get currencyFJD => '斐济元';

  @override
  String get currencyPGK => '巴布亚新几内亚基那';

  @override
  String get currencySBD => '所罗门群岛元';

  @override
  String get currencyTOP => '汤加潘加';

  @override
  String get currencyVUV => '瓦努阿图瓦图';

  @override
  String get currencyWST => '萨摩亚塔拉';

  @override
  String get currencyKES => '肯尼亚先令';

  @override
  String get currencyGHS => '加纳塞地';

  @override
  String get currencyMAD => '摩洛哥迪拉姆';

  @override
  String get currencyDZD => '阿尔及利亚第纳尔';

  @override
  String get currencyTND => '突尼斯第纳尔';

  @override
  String get currencyLYD => '利比亚第纳尔';

  @override
  String get currencyETB => '埃塞俄比亚比尔';

  @override
  String get currencyUGX => '乌干达先令';

  @override
  String get currencyTZS => '坦桑尼亚先令';

  @override
  String get currencyRWF => '卢旺达法郎';

  @override
  String get currencyMUR => '毛里求斯卢比';

  @override
  String get currencyBWP => '博茨瓦纳普拉';

  @override
  String get currencyNAD => '纳米比亚元';

  @override
  String get currencyZMW => '赞比亚克瓦查';

  @override
  String get currencyMWK => '马拉维克瓦查';

  @override
  String get currencyMZN => '莫桑比克梅蒂卡尔';

  @override
  String get currencyAOA => '安哥拉宽扎';

  @override
  String get currencyCDF => '刚果法郎';

  @override
  String get currencyGMD => '冈比亚达拉西';

  @override
  String get currencyGNF => '几内亚法郎';

  @override
  String get currencyLRD => '利比里亚元';

  @override
  String get currencySLE => '塞拉利昂利昂';

  @override
  String get currencySDG => '苏丹镑';

  @override
  String get currencySSP => '南苏丹镑';

  @override
  String get currencySOS => '索马里先令';

  @override
  String get currencyDJF => '吉布提法郎';

  @override
  String get currencyERN => '厄立特里亚纳克法';

  @override
  String get currencyBIF => '布隆迪法郎';

  @override
  String get currencyCVE => '佛得角埃斯库多';

  @override
  String get currencySTN => '圣多美多布拉';

  @override
  String get currencySCR => '塞舌尔卢比';

  @override
  String get currencyKMF => '科摩罗法郎';

  @override
  String get currencyLSL => '莱索托洛蒂';

  @override
  String get currencySZL => '斯威士兰里兰吉尼';

  @override
  String get currencyMGA => '马达加斯加阿里亚里';

  @override
  String get currencyMRU => '毛里塔尼亚乌吉亚';

  @override
  String get detailImportExportTitle => '数据导入导出';

  @override
  String get detailImportExportImportTitle => '导入数据';

  @override
  String get detailImportExportImportSubtitle => '选择业务和目标，确认文件内容后导入';

  @override
  String get detailImportExportExportTitle => '导出数据';

  @override
  String get detailImportExportExportSubtitle => '选择业务和数据来源，导出全部内容';

  @override
  String get detailImportExportImportPoint1 => '先选择业务和目标本或健身空间，再选择文件并确认导入。';

  @override
  String get detailImportExportImportPoint2 =>
      '支持 CSV、TSV、TXT、XLSX、JSON。各类数据均可修改字段映射、选择记录并查看导入进度；无需文件版本、来源应用或内部标识。';

  @override
  String get detailImportExportImportPoint3 =>
      '重复导入同一文件会跳过已导入记录；预览后可勾选导入内容。健身计划支持表格导入，导入偏好会替换目标空间的偏好。';

  @override
  String get detailImportExportExportPoint1 =>
      '默认勾选记账、纪念日、备忘录和健身，各选择一个本或健身空间，导出其中的全部内容。';

  @override
  String get detailImportExportExportPoint2 =>
      '记账导出全部明细，纪念日导出全部事项，备忘录导出全部内容；健身导出空间内的训练记录、计划、模板和健身偏好（含计时状态）。';

  @override
  String get detailImportExportExportPoint3 =>
      '记账和纪念日导出为 CSV，备忘录和完整健身数据导出为 JSON；各业务生成独立文件，通过系统面板保存或分享。';

  @override
  String get detailExportAction => '导出';

  @override
  String exchangeRateCurrentLedger(Object name) {
    return '当前账本：$name';
  }

  @override
  String get exchangeRateInfoTitle => '关于账本币种';

  @override
  String get exchangeRateInfoMessage =>
      '账本币种是当前账本的本位币：账本内的外币交易会按汇率折算成账本币种，在统计页和资产总览中统一汇总比较。每个账本各有自己的账本币种，你可以随时切换；切换后将按最新汇率重算本账本全部交易的折算值。\n\n汇率默认从公开数据源每日自动拉取，也支持你点击下方列表中的「编辑」为任意币种手动设置汇率——手动汇率会覆盖自动数据并立即生效。';

  @override
  String get rateEditLabel => '编辑';

  @override
  String get rateInvalidInput => '请输入有效的汇率值（大于 0 的数字）';

  @override
  String get currencyManageTitle => '管理展示币种';

  @override
  String get currencyManageEntry => '币种管理';

  @override
  String currencyManageCount(Object count) {
    return '已选 $count 个币种';
  }

  @override
  String get currencyManageBaseLocked => '账本本位币，不可隐藏';

  @override
  String get currencyManageHint => '隐藏的币种不影响已有交易记录，可随时在此重新启用。';

  @override
  String get detailImportExportMigrateTitle => '迁移提示';

  @override
  String get detailImportExportMigrateTip =>
      '导出后可导入另一个本或健身空间；复制、转为本地或转为云端可在对应的管理页面操作。';

  @override
  String get ledgerMetaReadOnlyToast => '协作者无权修改账本信息';

  @override
  String get aaStatisticsTitle => '分摊统计';

  @override
  String get aaStatisticsTotalAmount => '分摊总额';

  @override
  String get aaStatisticsPerPerson => '分摊详情';

  @override
  String get aaStatisticsPaid => '分摊实付';

  @override
  String get aaStatisticsPaidAll => '总付';

  @override
  String get aaStatisticsShare => '应摊';

  @override
  String get aaStatisticsNet => '差额';

  @override
  String get aaStatisticsNetReceive => '应收';

  @override
  String get aaStatisticsNetPay => '应付';

  @override
  String get aaStatisticsTransferPlan => '转账方案';

  @override
  String get aaStatisticsTransferSeparator => '付给';

  @override
  String get aaStatisticsNoTransfers => '已结清，无需转账';

  @override
  String get aaStatisticsExcluded => '不分摊';

  @override
  String aaStatisticsParticipantCount(int count) {
    return '分摊人数 $count 人';
  }

  @override
  String get aaStatisticsExcludedEmpty => '暂无不分摊的交易';

  @override
  String get aaStatisticsViewDetails => '查看详情';

  @override
  String get aaStatisticsBillSummary => '账单汇总';

  @override
  String get aaStatisticsNetReceiveAmount => '应收金额';

  @override
  String get aaStatisticsNetPayAmount => '应付金额';

  @override
  String get aaStatisticsSettled => '已结清';

  @override
  String get aaStatisticsModePerPerson => '人均分摊';

  @override
  String get aaStatisticsModeCustom => '指定金额';

  @override
  String get aaStatisticsSplitDetail => '分摊明细';

  @override
  String get aaStatisticsPayerPrefix => '付款';

  @override
  String get aaStatisticsMemberTxEmpty => '暂无该成员的账单';

  @override
  String get aaEditTitle => '编辑分摊';

  @override
  String get aaEditSplitButton => '编辑分摊';

  @override
  String get aaPayer => '支出人';

  @override
  String get aaSplitMode => '分摊方式';

  @override
  String get aaParticipants => '参与人';

  @override
  String get aaModePerPerson => '人均分摊';

  @override
  String get aaModeCustom => '指定分摊';

  @override
  String get aaModeNoSplit => '不分摊';

  @override
  String get aaParticipantsAll => '全部成员';

  @override
  String get aaParticipantsUnit => '人';

  @override
  String get aaVirtualUserNameHint => '输入昵称';

  @override
  String aaVirtualUserDeleteConfirm(String name) {
    return '确定删除虚拟用户「$name」吗？';
  }

  @override
  String get aaVirtualUserInUse => '该虚拟用户名下有账，不可删除';

  @override
  String aaVirtualUserDefaultName(int index) {
    return '虚拟用户$index';
  }

  @override
  String get aaUnknownUser => '未知';

  @override
  String get ledgerAaStatisticsEntry => '分摊统计';

  @override
  String get aaNoParticipants => '请先添加参与人';

  @override
  String get aaSplitAmountIncomplete => '请填写全部参与人的金额';

  @override
  String get restoreStep2Title => '备份内容';

  @override
  String get restoreApply => '立即恢复';

  @override
  String get restoreApplying => '正在应用…';

  @override
  String get restoreDone => '恢复完成';

  @override
  String get restoreOpenFailed => '无法打开备份：文件已损坏或不是备份文件';

  @override
  String get restoreApplyFailed => '恢复失败，未做任何更改（已整体回滚）';

  @override
  String get restoreCloudForkHint => '这是云账本，但不是当前账号，将恢复为本地副本';

  @override
  String get restoreFileNotFound => '备份文件不存在';

  @override
  String get restoreSectionLocal => '本地账本';

  @override
  String get restoreSectionCloud => '云端账本';

  @override
  String restoreMemberCount(int count) {
    return '$count 位成员';
  }

  @override
  String restoreConflictWarning(int count) {
    return '有 $count 个未解决冲突（按备份时状态恢复）';
  }

  @override
  String get restoreSchemaUnsupported => '备份结构版本不受支持，请选择当前版本创建的备份';

  @override
  String get authWelcomeBack => '欢迎回来';

  @override
  String get authWelcomeSubtitle => '登录你的芝麻记账号';

  @override
  String get authPhone => '手机号';

  @override
  String get authPhoneHint => '请输入手机号';

  @override
  String get authPasswordHint => '请输入密码';

  @override
  String get authRegisterPasswordHint => '设置登录密码';

  @override
  String get authConfirmPasswordHint => '再次输入密码';

  @override
  String get authPasswordShow => '显示';

  @override
  String get authPasswordHide => '隐藏';

  @override
  String get authRegionSheetTitle => '选择区号';

  @override
  String get authRegionCancel => '取消';

  @override
  String get authNoAccount => '还没有账号？立即注册';

  @override
  String get authSessionExpiredToast => '登录已失效，请重新登录';

  @override
  String get authSessionExpiredTitle => '登录已失效';

  @override
  String get authSessionExpiredLeaveMessage => '不登录账号将使用本地模式，之前云端数据将无法查看和使用';

  @override
  String get authSessionExpiredAcknowledge => '知道了';

  @override
  String get authSessionExpiredRelogin => '重新登录';

  @override
  String get authInvalidPhone => '请输入有效的手机号';

  @override
  String get authInvalidPassword => '请输入密码';

  @override
  String get authPasswordMismatch => '两次输入的密码不一致';

  @override
  String get authErrorPhoneAlreadyRegistered => '该手机号已注册';

  @override
  String get authErrorServer => '服务暂时不可用，请稍后重试';

  @override
  String get authErrorOther => '操作失败，请稍后重试';

  @override
  String get authConfirmPassword => '确认密码';

  @override
  String get authAlreadyHaveAccount => '已有账号？立即登录';

  @override
  String get authRegister => '注册';

  @override
  String get mineLocalName => '单机芝麻仔';

  @override
  String get mineLocalSubtitle => '本地使用 · 未登录';

  @override
  String get mineLoginRegister => '登录 / 注册';

  @override
  String get mineLoginValue => '登录后可使用云账本和共享功能';

  @override
  String mineSesameNumber(String number) {
    return '芝麻号 $number';
  }

  @override
  String get profileTitle => '个人资料';

  @override
  String get profileNickname => '昵称';

  @override
  String get profileSesameNumber => '芝麻号';

  @override
  String get profileGender => '性别';

  @override
  String get profilePhone => '手机号';

  @override
  String get profileGenderUnset => '未设置';

  @override
  String get profileGenderMale => '男';

  @override
  String get profileGenderFemale => '女';

  @override
  String get profileChangePassword => '修改密码';

  @override
  String get profileLogout => '退出登录';

  @override
  String get profileLogoutHint => '退出账号会保留这台设备上的所有本地本。云端本仍保存在账号中，重新登录后可同步恢复。';

  @override
  String get profileLogoutConfirmTitle => '退出登录';

  @override
  String get profileLogoutConfirmMessage => '确定要退出当前账号吗？存在未保存或未同步的内容，退出登录后将丢失。';

  @override
  String get profileBasicInfo => '基本资料';

  @override
  String get profileAccountInfo => '账号信息';

  @override
  String get editNameTitle => '编辑昵称';

  @override
  String get editNameSave => '保存';

  @override
  String get editNameEmpty => '昵称不能为空';

  @override
  String get editNameHint => '昵称无唯一要求，可与其他人重名。支持中文、英文、数字和 Emoji。';

  @override
  String get editNameClear => '清空昵称';

  @override
  String get editNameSaved => '昵称已保存';

  @override
  String get editNameSaveFailed => '保存失败，请稍后重试';

  @override
  String get editGenderTitle => '性别';

  @override
  String get editGenderSaved => '性别已保存';

  @override
  String get editGenderPrivacyHint => '性别仅本人可见，不对共享账本其他成员展示。';

  @override
  String get avatarPreviewTitle => '头像';

  @override
  String get avatarClose => '关闭';

  @override
  String get avatarFromGallery => '从相册选择';

  @override
  String get avatarRestoreDefault => '恢复默认头像';

  @override
  String get avatarUploadFailed => '头像上传失败，请稍后重试';

  @override
  String get avatarRestored => '已恢复默认头像';

  @override
  String get avatarTooLarge => '图片过大，请选择较小的图片';

  @override
  String get avatarInvalid => '无法识别该图片，请重新选择';

  @override
  String get changePasswordTitle => '修改密码';

  @override
  String get changePasswordCurrent => '当前密码';

  @override
  String get changePasswordCurrentHint => '输入当前密码';

  @override
  String get changePasswordNew => '新密码';

  @override
  String get changePasswordNewHint => '设置新密码';

  @override
  String get changePasswordConfirm => '确认新密码';

  @override
  String get changePasswordConfirmHint => '再次输入新密码';

  @override
  String get changePasswordHint => '密码最多 128 个字符。修改后其他设备会退出登录，当前设备保持登录。';

  @override
  String get changePasswordNewRequired => '请输入新密码';

  @override
  String get changePasswordTooLong => '密码最多 128 个字符';

  @override
  String get changePasswordMismatch => '两次输入的新密码不一致';

  @override
  String get changePasswordCurrentInvalid => '当前密码错误';

  @override
  String get changePasswordSuccess => '密码已修改';

  @override
  String get changePasswordSubmit => '保存';

  @override
  String get changePasswordFailed => '修改失败，请稍后重试';

  @override
  String get daysTools => '工具';

  @override
  String get dayBooksTitle => '纪念日本管理';

  @override
  String get dayBookNew => '添加纪念日本';

  @override
  String get dayBookEdit => '编辑纪念日本';

  @override
  String get dayBookEmpty => '暂无纪念日本';

  @override
  String get dayEventsEmpty => '暂无纪念日';

  @override
  String get dayEventDeleteObject => '纪念日';

  @override
  String get dayNoNext => '支持范围内暂无下一次日期';

  @override
  String get dayBirthday => '生日';

  @override
  String get dayAnniversary => '纪念日';

  @override
  String get dayCountdown => '倒数日';

  @override
  String get dayStage => '阶段记录';

  @override
  String get dayAdd => '添加纪念日';

  @override
  String get dayEdit => '编辑纪念日';

  @override
  String get dayName => '名称';

  @override
  String get dayDate => '日期';

  @override
  String get dayBirthDate => '出生日期';

  @override
  String get dayStart => '开始时间';

  @override
  String get dayEnd => '结束时间';

  @override
  String get dayNextDate => '下次时间';

  @override
  String get daySolar => '公历';

  @override
  String get dayLunar => '农历';

  @override
  String get dayLeapMonth => '闰月';

  @override
  String get dayRepeat => '循环';

  @override
  String get dayNoRepeat => '不循环';

  @override
  String get dayYearly => '每年';

  @override
  String get dayFixedDate => '具体日期';

  @override
  String get dayIntervalDays => 'X 天倒数';

  @override
  String get dayStatistic => '统计';

  @override
  String get dayAge => '周岁';

  @override
  String get dayYears => '年 / 月 / 日';

  @override
  String get dayDays => '天数';

  @override
  String get dayToday => '今天';

  @override
  String get daySaveFailed => '保存失败，请重试';

  @override
  String get dayInvalid => '请检查名称、日期与循环设置';

  @override
  String get dayRecordInvalid => '日期数据异常，请重新确认日期';

  @override
  String dayDateOutOfRange(String first, String last) {
    return '计算结果超出支持范围：$first 至 $last';
  }

  @override
  String get dayTargetUnavailable => '所属纪念日本已不可用，请保留输入后重试';

  @override
  String get dayDifference => '日期间隔';

  @override
  String get dayOffset => '日期推算';

  @override
  String get dayHolidays => '节日';

  @override
  String get dayLocal => '本地纪念日本';

  @override
  String get dayCloud => '云端纪念日本';

  @override
  String get dayBookPending => '待同步';

  @override
  String get dayBookStale => '同步身份失效';

  @override
  String get dayDay => '日';

  @override
  String get dayCalculate => '计算';

  @override
  String dayRemaining(int count) {
    return '还有$count天';
  }

  @override
  String dayElapsed(int count) {
    return '已过$count天';
  }

  @override
  String dayAgeValue(int count) {
    return '$count周岁';
  }

  @override
  String dayDeleteBook(String name, int count) {
    return '确定删除纪念日本「$name」及其中的 $count 条纪念日吗？';
  }

  @override
  String get dayCloudDeleteHint => '删除将同步到其他设备';

  @override
  String get dayNewYear => '元旦';

  @override
  String get dayLabour => '劳动节';

  @override
  String get dayNational => '国庆节';

  @override
  String get daySpring => '春节';

  @override
  String get dayLantern => '元宵';

  @override
  String get dayDragonBoat => '端午';

  @override
  String get dayQixi => '七夕';

  @override
  String get dayMidAutumn => '中秋';

  @override
  String get dayDoubleNinth => '重阳';

  @override
  String get dayNewYearsEve => '除夕';

  @override
  String get dayQingming => '清明';

  @override
  String get commonPrevious => '上一步';

  @override
  String get dayBackupSection => '纪念日';

  @override
  String get dayCsvImportSummary => '导入预览';

  @override
  String get dayDefaultBookName => '默认纪念日';

  @override
  String get dayExportSection => '导出纪念日';

  @override
  String get exportSelectAtLeastOne => '请至少选择一项';

  @override
  String get importContentDays => '纪念日';

  @override
  String get importContentLedger => '记账';

  @override
  String get importContentTitle => '选择导入内容';

  @override
  String get ledgerExportSection => '导出记账';

  @override
  String daySyncPending(int count) {
    return '待同步 $count 项';
  }

  @override
  String daySyncRejected(int count) {
    return '需修正 $count 项';
  }

  @override
  String daySyncConflicts(int count) {
    return '$count 个同步冲突';
  }

  @override
  String get dayRestorePending => '本地恢复已完成，选中的云端本正在恢复';

  @override
  String get shareHandedToSystem => '文件已交给系统分享，请在目标应用确认保存结果';

  @override
  String get startupDatabaseTitle => '无法打开当前数据';

  @override
  String get startupDatabaseMessage =>
      '当前数据结构与此版本不一致，或数据库暂时无法读取。请保留原数据库文件，从与此版本兼容的备份恢复后重新启动。应用不会自动清空或修改原文件。';

  @override
  String get dayCachedExportWarning =>
      '此云端本同步尚未完成或曾发生错误，导出内容可能不是最新。是否继续导出本设备已有内容？';

  @override
  String get dayType => '类型';

  @override
  String get dayUpcomingTitle => '即将到来的纪念日';

  @override
  String dayAnniversaryValue(int count) {
    return '$count周年';
  }

  @override
  String dayDaysValue(int count) {
    return '$count天';
  }

  @override
  String dayRemainingDuration(String duration) {
    return '还有$duration';
  }

  @override
  String dayElapsedDuration(String duration) {
    return '已过$duration';
  }

  @override
  String dayTotalDuration(String duration) {
    return '共$duration';
  }

  @override
  String dayYearsValue(int count) {
    return '$count年';
  }

  @override
  String dayMonthsValue(int count) {
    return '$count个月';
  }

  @override
  String get dayRepeatQuestion => '是否循环';

  @override
  String get dayCalculationResult => '计算结果：';

  @override
  String dayOffsetBefore(int count) {
    return '$count 天前';
  }

  @override
  String dayOffsetAfter(int count) {
    return '$count 天后';
  }

  @override
  String get dayNameHint => '请输入纪念日名称';

  @override
  String get dayDaysHint => '请输入天数';

  @override
  String dayDifferenceFullSpan(int years, int months, int days) {
    return '相差$years年$months个月$days天';
  }

  @override
  String dayDifferenceTotalDays(int days) {
    return '相差$days天';
  }

  @override
  String get memosTab => '备忘录';

  @override
  String get memoNormal => '普通本';

  @override
  String get memoCredentials => '账号密码本';

  @override
  String get memoEditCard => '编辑账号密码';

  @override
  String get memoName => '名称';

  @override
  String get memoEnterName => '请输入名称';

  @override
  String get memoDefaultBookName => '默认备忘录';

  @override
  String get memoCredentialDefaultBookName => '默认账号密码本';

  @override
  String get memoBooks => '备忘录本';

  @override
  String get memoBooksManagement => '备忘录本管理';

  @override
  String get memoBookType => '备忘录类型';

  @override
  String get memoCreateBookTitle => '添加本子';

  @override
  String get memoStorageLocal => '本机';

  @override
  String get memoStorageCloud => '云端';

  @override
  String get memoBookName => '备忘录名称';

  @override
  String get memoRename => '重命名';

  @override
  String get memoNoBooks => '暂无备忘录本，请先添加一本';

  @override
  String get memoNoEntries => '暂无内容';

  @override
  String get memoUntitled => '未命名笔记';

  @override
  String get memoNewNote => '添加笔记';

  @override
  String get memoNewCard => '添加账号密码';

  @override
  String get memoCredentialsTitle => '账号密码';

  @override
  String get memoAccount => '账号';

  @override
  String get memoPassword => '密码';

  @override
  String memoFieldIndex(int index) {
    return '字段 $index';
  }

  @override
  String get memoFieldName => '字段名称';

  @override
  String get memoFieldValue => '内容';

  @override
  String get memoAddField => '添加字段';

  @override
  String get memoRemoveField => '删除字段';

  @override
  String get memoNewField => '新字段';

  @override
  String get memoFieldNameRequired => '请先填写字段名称';

  @override
  String get memoCardEmpty => '请填写名称或至少一个字段';

  @override
  String get memoPhone => '手机号';

  @override
  String get memoEmail => '邮箱';

  @override
  String get memoLoadFailed => '加载失败，请重试';

  @override
  String get memoUnavailable => '本子或账号已变化，请返回重新打开';

  @override
  String get unavailableCloudBooksTitle => '已退出账号的云端本';

  @override
  String get unavailableCloudBooksSubtitle => '账号已退出，不可用';

  @override
  String get unavailableCloudBooksCleanup => '清理旧账号数据';

  @override
  String get unavailableCloudBooksCleanupTitle => '清理旧账号数据？';

  @override
  String get unavailableCloudBooksCleanupMessage =>
      '将清除这台设备上已退出账号的云端本缓存、未同步修改和资料缓存；账号云端数据不受影响，此操作不可撤销。';

  @override
  String get unavailableCloudBooksCleanupDone => '已清理旧账号数据';

  @override
  String get unavailableCloudBooksCleanupFailed => '清理旧账号数据失败，请稍后重试';

  @override
  String get memoDownloadRequired => '内容尚未完整下载，请联网补全';

  @override
  String get memoSaveFailed => '保存失败，输入已保留，请重试';

  @override
  String get memoEntryDeleteObject => '备忘';

  @override
  String get credentialDeleteObject => '账号记录';

  @override
  String get memoCopy => '复制';

  @override
  String get memoCopied => '已复制';

  @override
  String get memoExport => '导出';

  @override
  String get memoSelectFormat => '选择导出格式';

  @override
  String get memoExportFailed => '文档生成失败，可重试当前篇章和格式';

  @override
  String get memoExportCancelled => '已取消导出';

  @override
  String get memoExportReady => '文件已生成';

  @override
  String get memoLocal => '本地备忘录';

  @override
  String get memoCloud => '云端备忘录';

  @override
  String get memoReorder => '拖动排序';

  @override
  String get memoReorderHint => '长按右侧图标可拖动排序';

  @override
  String get memoReorderFailed => '顺序保存失败，请重试';

  @override
  String get memoOrderChanged => '卡片已发生变化，请刷新后再调整';

  @override
  String get memoOrderCapacity => '卡片顺序编号已达上限，暂时无法新建，当前草稿已保留';

  @override
  String get memoMore => '加载更多';

  @override
  String get memoConflictCopy => '冲突副本';

  @override
  String memoDeleteBookMessage(int count) {
    return '将删除本子及其 $count 条内容';
  }

  @override
  String memoEntryCount(int count) {
    return '$count 条内容';
  }

  @override
  String get dayExpired => '已过期';

  @override
  String get dayPresent => '至今';

  @override
  String get dayMilestone => '周年';

  @override
  String dayStatisticExample(String value) {
    return '示例：$value';
  }

  @override
  String get memoHomeSyncing => '正在刷新备忘录数据';

  @override
  String get memoHomeEmpty => '暂无备忘录';

  @override
  String get memoSelectBook => '选择备忘录';

  @override
  String get memoPullLocalSuccess => '已刷新本地备忘录本数据';

  @override
  String get memoPullCloudSuccess => '已同步云端备忘录本数据';

  @override
  String get memoPullCloudFailedButLocalOk => '云端同步失败，已刷新本地备忘录本数据';

  @override
  String get memoPullLocalFailed => '本地备忘录本刷新失败，请稍后重试';

  @override
  String get memoPullCloudFailed => '云端备忘录本刷新失败，请稍后重试';

  @override
  String get memoExportSection => '导出备忘录';

  @override
  String get fitnessTitle => '健身';

  @override
  String get fitnessContinue => '继续训练';

  @override
  String get fitnessStart => '开始训练';

  @override
  String get fitnessFinish => '结束训练';

  @override
  String get fitnessRestart => '重新开始';

  @override
  String get fitnessNoData => '暂无内容';

  @override
  String get fitnessPlans => '训练计划';

  @override
  String get fitnessNewPlan => '添加训练计划';

  @override
  String get fitnessTemplates => '训练模板';

  @override
  String get fitnessNewTemplate => '添加训练模板';

  @override
  String get fitnessPlanLibrary => '计划库';

  @override
  String get fitnessTemplateLibrary => '模板库';

  @override
  String get fitnessAddToMyTemplate => '添加到我的模板';

  @override
  String get fitnessAddAgain => '再次添加';

  @override
  String fitnessReuseForTemplate(String name) {
    return '复用「$name」';
  }

  @override
  String get fitnessCreateCopies => '添加副本';

  @override
  String get fitnessOfficialSource => '来源：官方训练内容库';

  @override
  String get fitnessLibraryAdded => '已添加到当前训练空间';

  @override
  String get fitnessExercises => '动作库';

  @override
  String get fitnessAddExercises => '添加动作';

  @override
  String get fitnessReplace => '替换动作';

  @override
  String get fitnessNoExercises => '搜索或调整筛选查找动作';

  @override
  String get fitnessName => '名称';

  @override
  String get fitnessSearch => '搜索名称与别名';

  @override
  String get fitnessPlanned => '未开始';

  @override
  String get fitnessActive => '进行中';

  @override
  String get fitnessFinished => '已完成';

  @override
  String get fitnessDate => '安排日期';

  @override
  String get fitnessTime => '时间';

  @override
  String get fitnessVolume => '训练量';

  @override
  String get fitnessSets => '组数';

  @override
  String get fitnessDuration => '时长（秒）';

  @override
  String get fitnessAddSet => '添加训练组';

  @override
  String get fitnessKeypadAddSet => '添加训练组';

  @override
  String get fitnessFillSets => '一键改';

  @override
  String get fitnessFillAbove => '向上';

  @override
  String get fitnessFillBelow => '向下';

  @override
  String get fitnessNextInput => '下一项';

  @override
  String get fitnessCopySet => '复制本组';

  @override
  String get fitnessDeleteSet => '删除本组';

  @override
  String get fitnessRest => '休息计时';

  @override
  String get fitnessRestSeconds => '休息时长（秒）';

  @override
  String get fitnessWarmupRest => '热身休息（秒）';

  @override
  String get fitnessPause => '暂停';

  @override
  String get fitnessResume => '继续';

  @override
  String get fitnessSkip => '跳过';

  @override
  String get fitnessRestRestart => '重新开始';

  @override
  String get fitnessRestEnd => '结束';

  @override
  String get fitnessRepeatRest => '重复休息';

  @override
  String get fitnessStartTimer => '开始计时';

  @override
  String get fitnessCopy => '复制';

  @override
  String get fitnessMoveUp => '上移';

  @override
  String get fitnessMoveDown => '下移';

  @override
  String get fitnessUpdateTemplate => '更新模板';

  @override
  String get fitnessUpdateTemplateConfirm =>
      '使用本次训练的动作与组配置更新来源模板？模板名称和已有训练记录保持不变。';

  @override
  String get fitnessSaveTemplate => '另存模板';

  @override
  String get fitnessCompletedChange => '此动作已有完成组，确认替换或移除？';

  @override
  String get fitnessInvalidSet => '请填写有效数据后确认此组。';

  @override
  String get fitnessIncompleteSet => '此组数据不完整，修改后请重新确认完成。';

  @override
  String get fitnessInvalidForm => '请检查名称、数值与必需的动作。';

  @override
  String get fitnessActiveExists => '已有进行中训练，请继续或先结束它。';

  @override
  String get fitnessPaused => '已暂停';

  @override
  String get fitnessStartDate => '开始日期';

  @override
  String get fitnessRestDay => '休息日';

  @override
  String get fitnessPin => '置顶动作';

  @override
  String get fitnessUnpin => '取消置顶';

  @override
  String get fitnessPinned => '置顶';

  @override
  String get fitnessRecent => '最近使用';

  @override
  String get fitnessAll => '全部';

  @override
  String get fitnessBodyPart => '部位';

  @override
  String get fitnessEquipment => '器械';

  @override
  String get fitnessInstructions => '教学步骤';

  @override
  String get fitnessPlay => '播放示范';

  @override
  String get fitnessPauseMedia => '暂停示范';

  @override
  String get fitnessDefaultRest => '默认休息时长';

  @override
  String get fitnessTrainingDays => '训练天数';

  @override
  String get fitnessShowMore => '加载更多';

  @override
  String get fitnessLoadFailed => '加载失败，请重试';

  @override
  String get fitnessSaveFailed => '保存失败，输入已保留，请重试。';

  @override
  String get fitnessDetails => '明细';

  @override
  String get fitnessIncomplete => '健身数据尚未完整下载，请同步完成后重试。';

  @override
  String get fitnessReminderPermissionDenied => '系统未允许提醒，不影响训练记录。';

  @override
  String get fitnessChest => '胸部';

  @override
  String get fitnessBack => '背部';

  @override
  String get fitnessShoulders => '肩部';

  @override
  String get fitnessBiceps => '肱二头肌';

  @override
  String get fitnessTriceps => '肱三头肌';

  @override
  String get fitnessAbs => '腹部';

  @override
  String get fitnessGlutes => '臀部';

  @override
  String get fitnessHamstrings => '腘绳肌';

  @override
  String get fitnessQuadriceps => '股四头肌';

  @override
  String get fitnessCalves => '小腿';

  @override
  String get fitnessUpperArms => '上臂';

  @override
  String get fitnessLowerArms => '前臂';

  @override
  String get fitnessUpperLegs => '大腿';

  @override
  String get fitnessLowerLegs => '小腿';

  @override
  String get fitnessWaist => '腰腹';

  @override
  String get fitnessCardio => '有氧';

  @override
  String get fitnessBarbell => '杠铃';

  @override
  String get fitnessDumbbell => '哑铃';

  @override
  String get fitnessKettlebell => '壶铃';

  @override
  String get fitnessCable => '绳索器械';

  @override
  String get fitnessMachine => '固定器械';

  @override
  String get fitnessSledMachine => '腿举器械';

  @override
  String get fitnessBodyWeightEquipment => '自重';

  @override
  String get fitnessWeightedEquipment => '负重器材';

  @override
  String get fitnessLats => '背阔肌';

  @override
  String get fitnessSpine => '竖脊肌';

  @override
  String get fitnessUpperBack => '上背部';

  @override
  String get fitnessLowerBack => '下背部';

  @override
  String get fitnessRearDeltoids => '三角肌后束';

  @override
  String get fitnessRhomboids => '菱形肌';

  @override
  String get fitnessTraps => '斜方肌';

  @override
  String get fitnessHipFlexors => '髋屈肌群';

  @override
  String get fitnessCore => '核心';

  @override
  String get fitnessFeet => '足部';

  @override
  String get fitnessAnkles => '踝部';

  @override
  String get fitnessConflicts => '同步冲突';

  @override
  String get fitnessRestCompletedTitle => '休息结束';

  @override
  String get fitnessRestCompletedBody => '本次休息已结束，可以继续训练或结束本次训练。';

  @override
  String get fitnessUnknownPart => '未知部位';

  @override
  String get fitnessBodyFront => '正面';

  @override
  String get fitnessBodyBack => '背面';

  @override
  String get fitnessNeck => '颈部';

  @override
  String get fitnessAdductors => '内收肌';

  @override
  String get fitnessAbductors => '外展肌';

  @override
  String get fitnessSerratus => '前锯肌';

  @override
  String get fitnessLevatorScapulae => '肩胛提肌';

  @override
  String get fitnessBand => '弹力带';

  @override
  String get fitnessResistanceBand => '阻力带';

  @override
  String get fitnessAssistedEquipment => '辅助器械';

  @override
  String get fitnessBosu => '半球平衡球';

  @override
  String get fitnessElliptical => '椭圆机';

  @override
  String get fitnessEzBar => '曲杆杠铃';

  @override
  String get fitnessHammer => '锤子';

  @override
  String get fitnessMedicineBall => '药球';

  @override
  String get fitnessOlympicBarbell => '奥林匹克杠铃';

  @override
  String get fitnessRoller => '泡沫轴';

  @override
  String get fitnessRope => '绳索';

  @override
  String get fitnessSkiErg => '滑雪训练机';

  @override
  String get fitnessSmithMachine => '史密斯机';

  @override
  String get fitnessStabilityBall => '健身球';

  @override
  String get fitnessStationaryBike => '健身单车';

  @override
  String get fitnessStepmill => '登阶机';

  @override
  String get fitnessTire => '轮胎';

  @override
  String get fitnessTrapBar => '六角杠铃';

  @override
  String get fitnessUpperBodyErgometer => '上肢功率车';

  @override
  String get fitnessAbWheel => '健腹轮';

  @override
  String get fitnessAnkleStabilizers => '踝关节稳定肌';

  @override
  String get fitnessBrachialis => '肱肌';

  @override
  String get fitnessGripMuscles => '握力肌群';

  @override
  String get fitnessGroin => '腹股沟';

  @override
  String get fitnessHands => '手部';

  @override
  String get fitnessLowerAbs => '下腹部';

  @override
  String get fitnessObliques => '腹斜肌';

  @override
  String get fitnessRotatorCuff => '肩袖肌群';

  @override
  String get fitnessShins => '胫前肌群';

  @override
  String get fitnessSoleus => '比目鱼肌';

  @override
  String get fitnessSternocleidomastoid => '胸锁乳突肌';

  @override
  String get fitnessUpperChest => '上胸部';

  @override
  String get fitnessWristExtensors => '伸腕肌群';

  @override
  String get fitnessWristFlexors => '屈腕肌群';

  @override
  String get fitnessWrists => '手腕';

  @override
  String fitnessExerciseCount(int count) {
    return '$count 个动作';
  }

  @override
  String get fitnessBodyChestRegions => '上胸\n中下胸';

  @override
  String get fitnessBodyFrontShoulderRegions => '前束\n中束';

  @override
  String get fitnessBodyBackShoulderRegions => '中束\n后束';

  @override
  String get fitnessTrainingTime => '训练时间';

  @override
  String get fitnessTrainingDuration => '训练时长';

  @override
  String get fitnessTrainingBodyParts => '训练部位';

  @override
  String fitnessDurationHours(String hours) {
    return '$hours小时';
  }

  @override
  String get fitnessClosed => '已关闭';

  @override
  String get fitnessPlanNoStartDate => '未选择';

  @override
  String get fitnessExerciseDetail => '动作详情';

  @override
  String get fitnessExerciseHistory => '训练历史';

  @override
  String get fitnessNoExerciseHistory => '暂无该动作已勾选完成的训练组';

  @override
  String get fitnessRestNotRecorded => '-';

  @override
  String get fitnessRestInProgress => '计时尚未结束';

  @override
  String get fitnessPlanSchedule => '周期安排';

  @override
  String get fitnessDeletePlan => '删除计划';

  @override
  String get fitnessWorkoutDeleteObject => '训练';

  @override
  String get fitnessTemplateDeleteObject => '模板';

  @override
  String get fitnessPlanDeleteObject => '计划';

  @override
  String get fitnessCustomExerciseDeleteObject => '自定义动作';

  @override
  String get fitnessWorkoutDeleteImpact => '已生成的训练与历史会保留。';

  @override
  String get fitnessPlanDeleteImpact => '已经生成的全部训练与休息记录将保留，包含已完成训练。';

  @override
  String get fitnessCustomExerciseDeleteImpact => '已有训练记录会保留。';

  @override
  String get syncCenterTitle => '同步处理';

  @override
  String get syncCenterLoadFailed => '无法读取同步状态，请重试';

  @override
  String get syncCenterActionFailed => '操作未完成，数据已保留，请重试';

  @override
  String get syncCenterUseRemote => '采用云端';

  @override
  String get syncCenterKeepLocal => '保留本地';

  @override
  String get syncCenterDecisionConfirm =>
      '确认使用所选版本？云端已删除的内容不会以原身份重新创建，本机内容可以保留为副本。';

  @override
  String get syncCenterConflict => '内容冲突，需要选择版本';

  @override
  String get syncCenterRejected => '上传被拒绝，需要处理';

  @override
  String get syncCenterStale => '同步绑定失效';

  @override
  String get syncCenterDeleting => '等待云端确认删除';

  @override
  String get syncCenterMoving => '转为本机尚未完成';

  @override
  String get syncCenterIncomplete => '尚未完整下载';

  @override
  String get syncCenterDeleted => '已删除';

  @override
  String get syncCenterCompare => '查看两个版本';

  @override
  String get syncCenterLocal => '本地版本';

  @override
  String get syncCenterRemote => '云端版本';

  @override
  String get syncCenterEmpty => '暂无待处理的同步问题';

  @override
  String get syncCenterEdit => '编辑原记录';

  @override
  String get syncCenterProtect => '保留为本机副本';

  @override
  String get syncCenterDownload => '保护内容并重新下载';

  @override
  String syncCenterPending(int count) {
    return '有 $count 项同步操作需要处理';
  }

  @override
  String get syncCenterUploading => '等待上传';

  @override
  String get fitnessPlanSetRest => '设为休息日';

  @override
  String syncCenterDeleteReview(String name, int count) {
    return '确认删除「$name」？云端当前有 $count 条记录，本机对此本尚未同步的修改也将一并删除。';
  }

  @override
  String syncCenterMoveReview(String name, int count) {
    return '继续将「$name」转为本机？云端当前有 $count 条记录，完整副本保存且云端删除确认后才会完成。';
  }

  @override
  String syncCenterDeleteGone(String name) {
    return '云端已没有「$name」，确认结束这次删除？已有保护副本会保留。';
  }

  @override
  String get syncCenterBudget => '内容超过同步大小限制，请缩小内容后重试。';

  @override
  String get dataTransferInfoTitle => '功能说明';

  @override
  String get daySelectBook => '选择纪念日本';

  @override
  String get fitnessExportSection => '导出健身';

  @override
  String fitnessRecordCount(Object count) {
    return '共 $count 项数据';
  }

  @override
  String get fitnessDefaultSpaceName => '默认健身空间';

  @override
  String get fitnessSelectSpace => '选择健身空间';

  @override
  String get fitnessNoSpaces => '暂无健身空间';

  @override
  String get fitnessSpacesManagement => '健身空间管理';

  @override
  String get fitnessCreateSpace => '添加健身空间';

  @override
  String get fitnessSpaceName => '空间名称';

  @override
  String get fitnessLocalSpaces => '本地健身空间';

  @override
  String get fitnessCloudSpaces => '云端健身空间';

  @override
  String fitnessDeleteSpaceMessage(Object count) {
    return '删除此健身空间及其中的 $count 项数据？';
  }

  @override
  String get privateBookDownloadRequired => '请先完成数据同步';

  @override
  String privateBookMoveToCloudMessage(String name) {
    return '「$name」的数据将上传到云端，并在各设备间同步。';
  }

  @override
  String privateBookMoveToLocalMessage(String name) {
    return '「$name」将从云端删除，仅保留在这台设备上，其他设备将不再能看到它。';
  }

  @override
  String privateBookCopyToLocalMessage(String name) {
    return '将「$name」复制一份到本地，云端原本保持不变。';
  }

  @override
  String get reminderGlobalTitle => '开启通知';

  @override
  String get reminderPlatformUnsupported => '当前平台暂不支持提醒通知。';

  @override
  String get reminderDaysTitle => '纪念日提醒';

  @override
  String get reminderDaySame => '当天';

  @override
  String get reminderDayBefore => '前一天';

  @override
  String get reminderThreeDaysBefore => '前三天';

  @override
  String get reminderWeekBefore => '前一周';

  @override
  String get reminderChooseOneDay => '请至少保留一个提醒日期';

  @override
  String get reminderDaysTimeTitle => '提醒时间';

  @override
  String get reminderRestTitle => '健身休息结束提醒';

  @override
  String get reminderSystemSettings => '提醒说明';

  @override
  String get transferCommitting => '正在提交，请稍候';

  @override
  String transferBookTypeMismatch(Object fileType, Object targetType) {
    return '该文件来自「$fileType」，当前目标是「$targetType」；请返回上一步选择同类型的备忘录本。';
  }

  @override
  String get transferDefaultValue => '默认值';

  @override
  String get transferDefaultValueHelp => '该字段不从文件读取时使用此值，留空表示空值。';

  @override
  String get transferIgnoreField => '不读取该字段';

  @override
  String get transferDuplicate => '已导入，将跳过';

  @override
  String transferExportProgress(Object count) {
    return '正在生成导出文件 · 已生成 $count 个';
  }

  @override
  String get transferFailed => '导入未完成，请检查数据或重试。已成功记录不会重复导入。';

  @override
  String get transferFitnessHint => '每项包含完整计划／训练及其动作和组；导入偏好会替换当前健身偏好。';

  @override
  String get transferMappingHelp =>
      '自动识别结果均可修改：选择「不读取该字段」时不会从文件取值，改用下方默认值。* 表示必填。';

  @override
  String get transferMatchingTitle => '动作匹配';

  @override
  String get transferPendingSync => '本地导入已完成，云同步由同步队列继续处理。';

  @override
  String transferRecord(Object lines, Object title) {
    return '第 $lines 条 · $title';
  }

  @override
  String get transferRequired => '请选择字段';

  @override
  String transferResult(Object failed, Object imported, Object skipped) {
    return '导入 $imported 条 · 跳过 $skipped 条 · 失败 $failed 条';
  }

  @override
  String get transferSelectAll => '全选有效记录';

  @override
  String get transferSelectCategory => '请选择已有分类';

  @override
  String get transferSelectExercise => '请选择动作';

  @override
  String transferSummary(
    Object duplicates,
    Object errors,
    Object selected,
    Object total,
    Object valid,
  ) {
    return '共 $total 条 · 有效 $valid · 重复 $duplicates · 错误 $errors · 已选 $selected';
  }

  @override
  String transferTarget(Object name) {
    return '目标：$name';
  }

  @override
  String get transferUnnamed => '未命名';

  @override
  String get transferValid => '可以导入';

  @override
  String transferFieldLabel(String field) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'faccount': '账号',
      'famount': '金额',
      'fbody': '正文',
      'fcalendar': '历法',
      'fcategory': '分类',
      'fcategory_icon': '分类图标',
      'fcompleted': '完成',
      'fcountdown_mode': '倒数方式',
      'fcreated_at': '创建时间',
      'fcurrency': '币种',
      'fcycle_days': '循环天数',
      'fdate': '日期',
      'fday': '训练日（从 1 开始）',
      'fdays': '训练日安排',
      'femail': '邮箱',
      'fend_calendar': '结束历法',
      'fend_date': '结束日期',
      'fend_is_leap_month': '结束闰月',
      'fentity_type': '数据类型',
      'fexercise': '动作',
      'fexercises': '动作与组',
      'fgeneration_state': '计划执行状态',
      'fid': '记录关联标识',
      'finterval_days': '间隔天数',
      'fis_leap_month': '闰月',
      'fkind': '组类型',
      'fname': '名称',
      'fnote': '备注',
      'foccurrence_key': '计划发生标识',
      'fpassword': '密码',
      'fpending_schedule': '待生效安排',
      'fphone': '电话',
      'fpreferences': '健身偏好',
      'fremark': '备注',
      'frepeat_type': '重复规则',
      'freps': '次数',
      'frest_seconds': '休息秒数',
      'frest_timer': '计时状态',
      'frun_segments': '执行时段',
      'fscheduled_date': '训练日期',
      'fset_count': '组数',
      'fsource_kind': '训练来源',
      'fsource_plan_id': '关联计划',
      'fsource_plan_name': '关联计划名称',
      'fsource_template_id': '关联模板',
      'fstart_calendar': '开始历法',
      'fstart_date': '开始日期',
      'fstart_is_leap_month': '开始闰月',
      'fstatistic_type': '统计方式',
      'fstatus': '状态',
      'fsub_category': '子分类',
      'fsub_category_icon': '子分类图标',
      'ftitle': '标题',
      'ftype': '类型',
      'fupdated_at': '修改时间',
      'fweight': '重量',
      'fsets': '组明细',
      'fslot': '训练安排',
      'fday_index': '训练日序号（从 0 开始）',
      'other': '欄位',
    });
    return '$_temp0';
  }

  @override
  String get transferCardFields => '卡片字段';

  @override
  String get transferCardFieldsHelp =>
      '每列都可作为卡片字段：关闭开关或清空名称即不导入该列，字段名可改成你习惯的叫法。';

  @override
  String get transferCardFieldName => '字段名';

  @override
  String get transferJsonRoot => '整个 JSON 对象';

  @override
  String get fitnessCustom => '自定义';

  @override
  String get fitnessCustomCreate => '添加自定义动作';

  @override
  String get fitnessCustomEdit => '编辑自定义动作';

  @override
  String get fitnessCustomName => '动作名称';

  @override
  String get fitnessCustomRequired => '请填写此必填项';

  @override
  String get fitnessCustomUpload => '上传图片';

  @override
  String get fitnessCustomImageTooLarge => '请选择小于 48 KB 的图片';

  @override
  String get fitnessCustomLimit => '自定义动作容量已满，请删除不用的动作，或将图片换为图标。';

  @override
  String commonNameInvalid(int max) {
    return '名称需包含可见文字，且不超过 $max 个字符';
  }

  @override
  String get appUpdateTitle => '检查更新';

  @override
  String get appUpdateNotConfigured => '此版本尚未配置更新源。';

  @override
  String get appUpdateUnsupported => '应用内更新仅支持 Android arm64 正式版。';

  @override
  String get appUpdatePermission => '请在系统设置中允许本应用安装更新，然后返回继续。';

  @override
  String get appUpdateFailed => '更新失败，请检查网络和剩余存储空间后重试。';

  @override
  String get appUpdateCurrentVersion => '当前版本';

  @override
  String get appUpdateWorking => '正在处理…';

  @override
  String get appUpdateDownloading => '正在下载';

  @override
  String get appUpdateLatest => '当前已是最新版本。';

  @override
  String get appUpdateClose => '关闭';

  @override
  String get appUpdateDownload => '更新';

  @override
  String get appUpdateInstall => '安装';

  @override
  String get syncCenterPullFailed => '下载的记录未能应用，请重试同步';

  @override
  String get localBookMigrationTitle => '迁移本地本到云端？';

  @override
  String localBookMigrationMessage(int count) {
    return '检测到记账、纪念日、备忘录和健身中共有 $count 个本地本。是否全部迁移到当前账号的云端，并在各设备间同步？选择“保留本地”则继续仅保存在这台设备上。';
  }

  @override
  String get localBookMigrationConfirm => '迁移到云端';

  @override
  String get localBookMigrationKeepLocal => '保留本地';

  @override
  String get localBookMigrationFailed => '迁移未完成，本地内容已保留，请重试。';

  @override
  String get localBookMigrationSuccess => '迁移成功';

  @override
  String get reminderExactPermissionTitle => '允许准时提醒';

  @override
  String get memoSelectCredentials => '选择账号记录';

  @override
  String memoSelectedEntries(int count) {
    return '已选择 $count 条';
  }

  @override
  String get memoPng => '图片（PNG）';

  @override
  String get memoPngTooLarge => '内容过长，无法生成单张图片，请选择 PDF、Word 或 Markdown。';

  @override
  String get shellMemos => '备忘';

  @override
  String get shellAddMoney => '记一笔';

  @override
  String get shellAddDay => '记日子';

  @override
  String get shellMoneyDetails => '明细';

  @override
  String get shellAddMemo => '写备忘';

  @override
  String get shellFitnessTraining => '训练';

  @override
  String get shellMemoNotes => '备忘录';

  @override
  String get shellFitnessPlans => '计划';

  @override
  String get shellMoney => '记账';

  @override
  String get shellDays => '日子';

  @override
  String get shellFitness => '健身';

  @override
  String get shellChooseBook => '切换本子';

  @override
  String get shellChooseSpace => '切换训练空间';

  @override
  String get welcomeDomainsTitle => '记录生活的每一面';

  @override
  String get appearanceThemeJournal => '温暖手账';

  @override
  String get appearanceThemeClassicDescription => '品牌蓝与柔和圆角';

  @override
  String get appearanceThemeMinimal => '极简清单';

  @override
  String get appearanceThemeClassic => '经典蓝';

  @override
  String get appearanceThemeTitle => '外观与主题';

  @override
  String get appearanceThemeMinimalDescription => '冷白蓝灰与清晰边界';

  @override
  String get appearanceThemeJournalDescription => '米纸森林绿与轻纸感';

  @override
  String get appearanceThemeSaveFailed => '外观已应用，但偏好保存失败，请重试';

  @override
  String get shellAddFitness => '新建';

  @override
  String get shellAddCalendar => '记录这一天';

  @override
  String get fitnessCalendarPlanned => '计划';

  @override
  String get fitnessCalendarRest => '休息';

  @override
  String get txEditorContextUnavailable => '账本或账号已变化，请返回后重新打开；本次输入仍保留';

  @override
  String get appearanceThemeIntro => '选择喜欢的视觉风格';

  @override
  String get appearanceThemeNote => '风格与显示模式独立设置，选择后立即生效。';

  @override
  String get dayHeroDaysBefore => '天前';

  @override
  String get dayHeroDaysAfter => '天后';

  @override
  String get homeSummaryLoadFailed => '支出汇总读取失败';

  @override
  String get homeSummaryCachedFailure => '读取失败，显示上次结果';

  @override
  String get txAmountInvalid => '请输入大于 0 且最多两位小数的金额';

  @override
  String get txDivisionByZero => '不能除以 0，请修改金额';

  @override
  String get txExpressionInvalid => '请输入完整有效的算式';

  @override
  String get categoryConflictCloud => '云端版本';

  @override
  String get categoryConflictChooseLocal => '采用已提交的本地版本？之后的本机编辑会单独保留，等待继续同步。';

  @override
  String get recurringTransactionTimeZone => '记账时区';

  @override
  String get categoryConflictSubmitted => '已提交的本地版本';

  @override
  String get recurringTransactionTimeZoneInvalid => '请选择有效的 IANA 时区';

  @override
  String get categoryConflictRefreshRequired => '版本信息尚未就绪，请先重新读取。';

  @override
  String get recurringTransactionAmountPrecision =>
      '金额需大于 0，最多 28 位整数和 10 位小数。';

  @override
  String get categoryConflictExplanation => '本地版本来自这次上传，不包含之后的编辑。请选择此分类要采用的版本。';

  @override
  String get categoryConflictRestoreTitle => '恢复云端已删除分类';

  @override
  String get recurringTransactionTimeZoneLocked =>
      '已生成过交易，不能更改时区；如需调整，请新建周期规则。';

  @override
  String get categoryConflictRetry => '重试确认';

  @override
  String get recurringTransactionDayOfWeek => '每周星期几';

  @override
  String get categoryConflictChooseCloud =>
      '采用所示云端版本？本次冲突的本地提交将不再应用，之后的本机编辑会单独保留。';

  @override
  String get categoryConflictDeleteTitle => '确认删除分类';

  @override
  String get categoryConflictType => '分类类型';

  @override
  String get categoryConflictUnavailable => '此版本内容暂不可读，请重新读取。';

  @override
  String get categoryConflictChanged => '分类版本已变化，请重新比较后确认。';

  @override
  String get categoryConflictUseLocal => '采用本地版本';

  @override
  String categoryConflictPosition(String value) {
    return '排序值：$value';
  }

  @override
  String get categoryConflictRestoreMessage =>
      '云端已删除此分类。是否按已提交的本地版本恢复同一分类？不会创建第二个分类。';

  @override
  String get categoryConflictRestore => '确认恢复';

  @override
  String get categoryConflictParentMissing => '父分类尚未下载';

  @override
  String get categoryConflictRefresh => '重新读取';

  @override
  String get recurringTransactionIntervalInvalid => '间隔须为 1 到 10000 的整数。';

  @override
  String get categoryConflictDeleteMessage => '本地提交是删除操作。采用后将删除云端此分类，请先核对两个版本。';

  @override
  String get recurringTransactionMonthOfYear => '每年第几个月';

  @override
  String get recurringTransactionTimeZoneHint => '按此时区的日历日期生成，各设备保持一致。';

  @override
  String get categoryConflictPending => '确认结果尚未收到。请重试原确认，暂时不能选择其他版本。';

  @override
  String get categoryConflictUseCloud => '采用云端版本';

  @override
  String get reminderDaysDailyTitle => '每日提醒';

  @override
  String get reminderDaysDailyHint => '使用共用提醒时间，固定提醒节点优先，不重复提醒。';

  @override
  String get reminderDaysDailySelect => '选择纪念日（可多选）';

  @override
  String get reminderDaysDailyChooseOne => '请至少选择一个生日、纪念日或倒数日。';

  @override
  String get reminderDaysDailyEmpty => '暂无可用于每日提醒的纪念日。';

  @override
  String get reminderDaysDailyLoadFailed => '纪念日加载失败，请重试。';

  @override
  String get reminderDaysDailyAccountChanged => '账号已切换，请关闭后重新选择。';

  @override
  String syncCenterTransactionTitle(String category) {
    return '记账记录 · $category';
  }

  @override
  String syncCenterCategoryTitle(String name) {
    return '分类 · $name';
  }

  @override
  String syncCenterBookContext(String name) {
    return '账本：$name';
  }

  @override
  String get syncCenterUnknownCategory => '无法读取分类名称';

  @override
  String syncCenterEntityTitle(String type, String name) {
    return '$type · $name';
  }

  @override
  String get syncCenterTypeLedger => '账本';

  @override
  String get syncCenterTypeDayBook => '纪念日本';

  @override
  String get syncCenterTypeDayEvent => '纪念日记录';

  @override
  String get syncCenterTypeMemoBook => '备忘录本';

  @override
  String get syncCenterTypeMemoEntry => '备忘录记录';

  @override
  String get syncCenterTypeFitnessSpace => '健身空间';

  @override
  String get syncCenterTypeFitnessWorkout => '健身记录';

  @override
  String get syncCenterTypeFitnessPlan => '训练计划';

  @override
  String get syncCenterTypeFitnessTemplate => '训练模板';

  @override
  String get syncCenterTypeMember => '账本成员';

  @override
  String get syncCenterTypeRecurring => '周期记账';

  @override
  String get syncCenterTypeExchangeRate => '汇率';

  @override
  String get syncCenterTypeRecord => '记录';

  @override
  String get syncCenterPendingRecordHint => '内容已保存在本机，等待上传到云端。';

  @override
  String get syncCenterAwaitingReceiptHint => '上传结果尚未确认，重试会使用原请求继续同步。本机内容仍保留。';

  @override
  String get syncCenterRecordUnavailable => '原内容已删除或暂时无法读取，请重新同步后检查。';

  @override
  String syncCenterLastFailure(String reason) {
    return '上次同步未完成：$reason';
  }

  @override
  String get categoryTemplateLibraryTitle => '分类模板库';

  @override
  String get categoryTemplateCreateMode => '新建分类';

  @override
  String get categoryTemplateAppendMode => '添加到已有分类';

  @override
  String get categoryTemplateCreateHint => '点击分类可选择，有子分类时自动展开。';

  @override
  String get categoryTemplateChooseTarget => '选择已有分类';

  @override
  String categoryTemplateAppendConfirm(int count, String name) {
    return '将 $count 个子分类添加到「$name」？';
  }

  @override
  String get categoryTemplateRetryHint => '添加尚未完成，请重试本次操作。';

  @override
  String get categoryTemplatePersonalScope => '添加到我的分类目录';

  @override
  String get categoryTemplateScopeChanged => '账号或账本已变化，请返回后重新打开模板库。';

  @override
  String get categoryTemplateTargetUnavailable => '所属分类已不可用，请重新选择。';

  @override
  String get categoryNameDining => '餐饮';

  @override
  String get categoryNameDiningBreakfast => '早餐';

  @override
  String get categoryNameDiningLunch => '午餐';

  @override
  String get categoryNameDiningDinner => '晚餐';

  @override
  String get categoryNameDiningMeituan => '美团外卖';

  @override
  String get categoryNameDiningEleme => '饿了么外卖';

  @override
  String get categoryNameDiningJd => '京东外卖';

  @override
  String get categoryNameDiningRestaurant => '餐厅';

  @override
  String get categoryNameDiningFood => '美食';

  @override
  String get categoryNameTransport => '交通';

  @override
  String get categoryNameTransportTransitcard => '交通卡充值';

  @override
  String get categoryNameTransportTaxi => '打车';

  @override
  String get categoryNameTransportParking => '停车费';

  @override
  String get categoryNameTransportFuel => '加油';

  @override
  String get categoryNameShopping => '购物';

  @override
  String get categoryNameShoppingSupermarket => '超市';

  @override
  String get categoryNameShoppingDaily => '日用百货';

  @override
  String get categoryNameShoppingClothing => '服装';

  @override
  String get categoryNameShoppingShoes => '鞋子';

  @override
  String get categoryNameShoppingBag => '包包';

  @override
  String get categoryNameEntertainment => '娱乐';

  @override
  String get categoryNameEntertainmentMovie => '电影';

  @override
  String get categoryNameEntertainmentKtv => 'KTV';

  @override
  String get categoryNameEntertainmentAmusement => '游乐场';

  @override
  String get categoryNameEntertainmentBar => '酒吧';

  @override
  String get categoryNameEntertainmentOther => '其他娱乐';

  @override
  String get categoryNameHome => '居家';

  @override
  String get categoryNameHomeFurniture => '家具';

  @override
  String get categoryNameHomeAppliance => '家电';

  @override
  String get categoryNameHomeDecor => '装饰品';

  @override
  String get categoryNameHomeBedding => '床上用品';

  @override
  String get categoryNameFamily => '家庭';

  @override
  String get categoryNameCommunication => '通讯';

  @override
  String get categoryNameUtilities => '水电';

  @override
  String get categoryNameHousing => '住房';

  @override
  String get categoryNameHousingUtilities => '水电煤';

  @override
  String get categoryNameHousingProperty => '物业费';

  @override
  String get categoryNameHousingRent => '房租';

  @override
  String get categoryNameHousingMortgage => '房贷';

  @override
  String get categoryNameHousingDecoration => '装修';

  @override
  String get categoryNameHousingBroadband => '宽带';

  @override
  String get categoryNameMedical => '医疗';

  @override
  String get categoryNameEducation => '教育';

  @override
  String get categoryNameEducationTuition => '学费';

  @override
  String get categoryNameEducationTraining => '培训费';

  @override
  String get categoryNameEducationBooks => '书籍';

  @override
  String get categoryNameEducationStationery => '文具';

  @override
  String get categoryNameEducationOffice => '办公用品';

  @override
  String get categoryNameEducationLearning => '学习';

  @override
  String get categoryNamePets => '宠物';

  @override
  String get categoryNamePetsFood => '宠物食品';

  @override
  String get categoryNamePetsSupplies => '宠物用品';

  @override
  String get categoryNamePetsMedical => '宠物医疗';

  @override
  String get categoryNamePetsGrooming => '宠物美容';

  @override
  String get categoryNameSports => '运动';

  @override
  String get categoryNameSportsGym => '健身房';

  @override
  String get categoryNameSportsEquipment => '运动装备';

  @override
  String get categoryNameSportsCourse => '运动课程';

  @override
  String get categoryNameSportsOutdoor => '户外活动';

  @override
  String get categoryNameDigital => '数码';

  @override
  String get categoryNameTravel => '旅行';

  @override
  String get categoryNameAlcoholTobacco => '烟酒';

  @override
  String get categoryNameBabyCare => '母婴';

  @override
  String get categoryNameBeauty => '美容';

  @override
  String get categoryNameBeautySkincare => '护肤品';

  @override
  String get categoryNameBeautyCosmetics => '化妆品';

  @override
  String get categoryNameBeautySalon => '剪发';

  @override
  String get categoryNameBeautyNail => '美甲';

  @override
  String get categoryNameRepair => '维修';

  @override
  String get categoryNameSocial => '社交';

  @override
  String get categoryNameLearning => '学习';

  @override
  String get categoryNameCar => '汽车';

  @override
  String get categoryNameCarMaintenance => '汽车保养';

  @override
  String get categoryNameCarRepair => '汽车维修';

  @override
  String get categoryNameCarInsurance => '汽车保险';

  @override
  String get categoryNameCarWash => '洗车';

  @override
  String get categoryNameCarFine => '违章罚款';

  @override
  String get categoryNameTaxi => '打车';

  @override
  String get categoryNameSubway => '地铁';

  @override
  String get categoryNameDelivery => '外卖';

  @override
  String get categoryNameProperty => '物业';

  @override
  String get categoryNameParking => '停车';

  @override
  String get categoryNameDonation => '捐赠';

  @override
  String get categoryNameGift => '送礼';

  @override
  String get categoryNameTax => '纳税';

  @override
  String get categoryNameBeverage => '饮料';

  @override
  String get categoryNameBeverageMilkTea => '奶茶';

  @override
  String get categoryNameBeverageCoffee => '咖啡';

  @override
  String get categoryNameBeverageJuice => '果汁';

  @override
  String get categoryNameBeverageSoda => '汽水';

  @override
  String get categoryNameBeverageWater => '矿泉水';

  @override
  String get categoryNameClothing => '服装';

  @override
  String get categoryNameClothingTop => '上衣';

  @override
  String get categoryNameClothingPants => '裤子';

  @override
  String get categoryNameClothingSkirt => '裙子';

  @override
  String get categoryNameClothingShoes => '鞋子';

  @override
  String get categoryNameClothingAccessory => '服饰配件';

  @override
  String get categoryNameSnacks => '零食';

  @override
  String get categoryNameSnacksBiscuit => '饼干';

  @override
  String get categoryNameSnacksChips => '薯片';

  @override
  String get categoryNameSnacksCandy => '糖果';

  @override
  String get categoryNameSnacksChocolate => '巧克力';

  @override
  String get categoryNameSnacksNuts => '坚果';

  @override
  String get categoryNameRedPacket => '发红包';

  @override
  String get categoryNameFruit => '水果';

  @override
  String get categoryNameFruitApple => '苹果';

  @override
  String get categoryNameFruitBanana => '香蕉';

  @override
  String get categoryNameFruitOrange => '橙子';

  @override
  String get categoryNameFruitGrape => '葡萄';

  @override
  String get categoryNameFruitWatermelon => '西瓜';

  @override
  String get categoryNameFruitOther => '其他水果';

  @override
  String get categoryNameGame => '游戏';

  @override
  String get categoryNameGameRecharge => '游戏充值';

  @override
  String get categoryNameGameEquipment => '游戏装备';

  @override
  String get categoryNameGameMembership => '游戏会员';

  @override
  String get categoryNameBook => '书籍';

  @override
  String get categoryNameLover => '爱人';

  @override
  String get categoryNameDecoration => '装修';

  @override
  String get categoryNameDailyGoods => '日用品';

  @override
  String get categoryNameDailyToiletries => '洗护用品';

  @override
  String get categoryNameDailyPaper => '纸品';

  @override
  String get categoryNameDailyCleaning => '清洁用品';

  @override
  String get categoryNameDailyKitchen => '厨房用品';

  @override
  String get categoryNameLottery => '彩票';

  @override
  String get categoryNameStock => '股票';

  @override
  String get categoryNameSocialSecurity => '社保';

  @override
  String get categoryNameExpress => '快递';

  @override
  String get categoryNameWork => '工作';

  @override
  String get categoryNameTransfer => '转账';

  @override
  String get categoryNameTransferLivingcost => '生活费';

  @override
  String get categoryNameTransferFamily => '家庭';

  @override
  String get categoryNameTransferParents => '父母';

  @override
  String get categoryNameTransferLover => '恋人';

  @override
  String get categoryNameTransferBorrowmoney => '借钱';

  @override
  String get categoryNameOther => '其他';

  @override
  String get categoryNamePastry => '糕点';

  @override
  String get categoryNamePastryCake => '蛋糕';

  @override
  String get categoryNamePastryBread => '面包';

  @override
  String get categoryNamePastryDessert => '甜点';

  @override
  String get categoryNamePastryBiscuit => '曲奇';

  @override
  String get categoryNameCooking => '做饭食材';

  @override
  String get categoryNameCookingVegetable => '蔬菜';

  @override
  String get categoryNameCookingMeat => '肉类';

  @override
  String get categoryNameCookingSeafood => '水产';

  @override
  String get categoryNameCookingSeasoning => '调料';

  @override
  String get categoryNameCookingGrain => '粮油';

  @override
  String get categoryNameInvestLoss => '投资亏损';

  @override
  String get categoryNameInvestLossStock => '股票亏损';

  @override
  String get categoryNameInvestLossFund => '基金亏损';

  @override
  String get categoryNameInvestLossOther => '其他投资亏损';

  @override
  String get categoryNameHealthProducts => '保健品';

  @override
  String get categoryNameHealthVitamin => '维生素';

  @override
  String get categoryNameHealthFood => '保健食品';

  @override
  String get categoryNameHealthNutrition => '营养品';

  @override
  String get categoryNameSubscription => '订阅服务';

  @override
  String get categoryNameSubscriptionVideo => '视频会员';

  @override
  String get categoryNameSubscriptionMusic => '音乐会员';

  @override
  String get categoryNameSubscriptionCloud => '云存储';

  @override
  String get categoryNameSubscriptionOther => '其他订阅';

  @override
  String get categoryTemplateTargetPrefix => '添加到';

  @override
  String get categoryTemplateChangeTarget => '更换';

  @override
  String categoryTemplateCompactSelectedCount(int count) {
    return '已选 $count 项';
  }

  @override
  String categoryTemplateAddCount(int count) {
    return '添加 $count 项';
  }

  @override
  String get backupCleanupTitle => '管理备份';

  @override
  String get backupCleanupCloudTitle => '管理云端备份';

  @override
  String get backupCleanupLocal => '本机';

  @override
  String get backupCleanupHint => '先检查当前备份位置的文件，再选择要删除的项目。当前记录不会改变，历史备份不会被恢复。';

  @override
  String get backupCleanupCloudScopeHint =>
      '仅列出此云配置中的应用备份目录。其他账号、其他目录及服务端辅助记录，请到对应存储管理器核对。云服务的版本历史或回收站需到服务后台单独管理。';

  @override
  String get backupCleanupRetention => '自动保留规则仍为本机最近30份、云端最近5份。';

  @override
  String get backupCleanupCheckHint =>
      '读取云端列表不会下载文件。点击检查后仅下载并核验该文件；未检查和无法识别的文件会保留。';

  @override
  String get backupCleanupNoCurrentHint =>
      '这里还没有已核验的当前备份。可先检查现有备份或保存一份新备份；核验前仅允许清理已确认的历史文件。';

  @override
  String get backupCleanupEmpty => '当前备份位置没有可管理的文件';

  @override
  String get backupCleanupCheck => '检查文件';

  @override
  String get backupCleanupCloudCheckTitle => '检查这个云端文件？';

  @override
  String backupCleanupCloudCheckConfirm(String fileName, String size) {
    return '仅下载“$fileName”（$size）并检查内容？云端原文件不会改变。';
  }

  @override
  String get backupCleanupSizeUnknown => '大小未知';

  @override
  String backupCleanupDeleteSelected(int count) {
    return '删除所选（$count）';
  }

  @override
  String get backupCleanupDeleteTitle => '删除所选备份文件？';

  @override
  String backupCleanupDeleteConfirm(int count) {
    return '确定删除所选的$count个文件？应用内无法撤销，当前记录及其他文件不会改变。';
  }

  @override
  String get backupCleanupNoCurrentTitle => '尚无已核验的当前备份';

  @override
  String get backupCleanupNoCurrentConfirm =>
      '此位置没有已核验的当前备份。仍要仅删除所选的已确认历史文件吗？未检查和无法识别的文件会保留。';

  @override
  String get backupCleanupDeleteHistorical => '删除历史文件';

  @override
  String backupCleanupDeleted(int count) {
    return '已删除$count个文件';
  }

  @override
  String backupCleanupPartial(int deleted, int failed) {
    return '已确认删除$deleted个，$failed个未完成或结果待确认，请刷新核对。';
  }

  @override
  String get backupCleanupUnavailable => '无法读取备份文件，请检查备份位置后重试。';

  @override
  String get backupCleanupBusy => '备份文件正在使用，请稍后重试。';

  @override
  String get backupCleanupChanged => '账号、备份位置或文件已变化，请刷新后重新选择。';

  @override
  String get backupCleanupKeepCurrent => '请保留已核验的当前备份，或仅选择已确认的历史文件。';

  @override
  String get backupCleanupCheckFirst => '请先检查文件，再选择删除。';

  @override
  String get backupCleanupProtected => '最新已核验的当前备份 · 保留';

  @override
  String get backupCleanupUnverified => '尚未检查';

  @override
  String get backupCleanupCurrent => '当前格式，内容校验通过';

  @override
  String get backupCleanupUnsupported => '历史结构备份 · 本版不支持恢复';

  @override
  String get backupCleanupAuxiliary => '历史辅助文件 · 当前恢复入口不支持';

  @override
  String get backupCleanupUnknown => '无法识别 · 保留';

  @override
  String get backupCleanupPending => '正在写入 · 保留';

  @override
  String get backupCleanupInUse => '正在使用 · 保留';

  @override
  String get backupCleanupReadOnlyHint =>
      '此来源或文件暂不支持安全删除。仍可在此检查备份，删除请使用对应云存储管理器。';

  @override
  String get recordHistoryUpdated => '已记录一次编辑';

  @override
  String get recordHistoryDeleted => '删除记录';

  @override
  String get recordHistoryCategoryMoved => '调整分类';

  @override
  String get recordHistoryCurrencyChanged => '调整账本本位币';

  @override
  String get recordHistoryNoteUpdated => '备注已更新';

  @override
  String get recordHistorySharingUpdated => '分摊已调整';

  @override
  String get recordHistoryContextChanged => '账号已变化，请重新打开记录。';

  @override
  String get fitnessPlanChooseTitle => '选一套训练安排';

  @override
  String get fitnessPlanDetailTitle => '计划详情';

  @override
  String get fitnessPlanAdjustAndUse => '调整后使用';

  @override
  String fitnessPlanCycleCount(int count) {
    return '$count 天一循环';
  }

  @override
  String fitnessPlanDayNumber(int day) {
    return '第 $day 天';
  }

  @override
  String fitnessPlanDaySummary(int exercises, int sets) {
    return '$exercises 个动作 · $sets 组';
  }

  @override
  String get fitnessPlanNoTraining => '不安排训练';

  @override
  String get fitnessPlanOpenExercises => '点开查看动作';

  @override
  String fitnessPlanSegment(int from, int to, int total) {
    return '第 $from–$to 天 / 共 $total 天';
  }

  @override
  String get fitnessPlanPreviousSegment => '上一段';

  @override
  String get fitnessPlanNextSegment => '下一段';

  @override
  String fitnessPlanSetCount(int count) {
    return '$count 组';
  }

  @override
  String fitnessPlanRepCount(int count) {
    return '$count 次';
  }

  @override
  String get fitnessPlanNewTitle => '新建计划';

  @override
  String get fitnessPlanEditTitle => '编辑计划';

  @override
  String get fitnessPlanBasicStep => '基本设置';

  @override
  String get fitnessPlanScheduleStep => '周期编排';

  @override
  String get fitnessPlanConfirmStep => '确认创建';

  @override
  String get fitnessPlanCycleLabel => '循环天数';

  @override
  String get fitnessPlanCycleHint => '包含训练日和休息日';

  @override
  String get fitnessPlanNameHint => '例如：我的三分化训练';

  @override
  String get fitnessPlanBasicHint => '接下来，逐天安排训练';

  @override
  String get fitnessPlanDayTemplateHint => '每一天选择一个训练模板';

  @override
  String get fitnessPlanDayRestHint => '为休息日选择休息';

  @override
  String get fitnessPlanStartHint => '最后确认开始日期和是否启用';

  @override
  String get fitnessPlanNextSchedule => '下一步：周期编排';

  @override
  String get fitnessPlanNextConfirm => '下一步：确认创建';

  @override
  String get fitnessPlanPreviousStep => '上一步';

  @override
  String get fitnessPlanExitTitle => '退出新建计划？';

  @override
  String get fitnessPlanExitEditTitle => '退出编辑计划？';

  @override
  String get fitnessPlanExitMessage => '退出后，本次填写的内容不会保存。';

  @override
  String get fitnessPlanContinueEditing => '继续编辑';

  @override
  String get fitnessPlanExitDiscard => '退出，不保存';

  @override
  String fitnessPlanAssigned(int filled, int total) {
    return '已安排 $filled/$total 天';
  }

  @override
  String fitnessPlanUnassigned(int count) {
    return '还有 $count 天待安排';
  }

  @override
  String fitnessPlanArrangeDay(int day) {
    return '安排第 $day 天';
  }

  @override
  String get fitnessPlanArrangeOrRest => '安排训练或休息';

  @override
  String get fitnessPlanClearDay => '清空当天';

  @override
  String fitnessPlanRestRemaining(int count) {
    return '将未安排的 $count 天设为休息';
  }

  @override
  String get fitnessPlanRestConfirmTitle => '将未安排日设为休息？';

  @override
  String fitnessPlanRestConfirmMessage(int count) {
    return '共 $count 天。已安排的训练和休息日保持不变。';
  }

  @override
  String fitnessPlanShrinkTitle(int count) {
    return '缩短为 $count 天？';
  }

  @override
  String fitnessPlanShrinkMessage(int from, int to, int count, int kept) {
    return '第 $from–$to 天将被移除，其中已有 $count 天安排。前 $kept 天保持原样。';
  }

  @override
  String get fitnessPlanNameInvalid => '请填写 1–100 个字的计划名称。';

  @override
  String get fitnessPlanNeedTraining => '至少安排 1 天训练，才能创建训练计划。';

  @override
  String fitnessPlanDateFrom(String date) {
    return '第 1 天从 $date 开始';
  }

  @override
  String get fitnessPlanStartChoice => '创建后如何开始';

  @override
  String get fitnessPlanEnableOnDate => '按开始日期启用计划';

  @override
  String get fitnessPlanSaveDisabled => '先保存，暂不启用';

  @override
  String get fitnessPlanCreateEnabled => '创建并启用';

  @override
  String get fitnessPlanCreated => '计划已创建';

  @override
  String fitnessPlanCreatedEnabled(String date) {
    return '将从 $date 起按周期安排训练';
  }

  @override
  String get fitnessPlanCreatedDisabled => '已保存到我的计划，尚未启用';

  @override
  String get fitnessPlanCompleteCycle => '完整周期安排';

  @override
  String get fitnessPlanDone => '完成，查看我的计划';

  @override
  String get fitnessPlanPendingChange => '周期编排将在下一周期生效，已生成的训练保持原样。';

  @override
  String get fitnessPlanStartLocked => '开始日期已锁定';

  @override
  String get fitnessPlanUnarranged => '待安排';

  @override
  String get fitnessPlanSelectTemplate => '选择';

  @override
  String get fitnessPlanCreatedTitle => '创建完成';

  @override
  String get fitnessPlanConfirmSave => '确认保存';

  @override
  String get fitnessPlanNextConfirmSave => '下一步：确认保存';

  @override
  String get fitnessPlanEditStartChoice => '计划启用状态';

  @override
  String get memoInsertImage => '插入图片';

  @override
  String get memoImageLabel => '图片';

  @override
  String get memoImageUnavailable => '图片不可用';

  @override
  String get memoImageTooLarge => '图片过大，请选择较小的图片';

  @override
  String get memoImageInsertFailed => '插入图片失败，请稍后重试';

  @override
  String get memoImageLimitReached => '单篇笔记最多插入 20 张图片';

  @override
  String get memoMarkdownNoImages => 'Markdown 导出不包含图片，正文以 [图片] 占位。';

  @override
  String get memoImageActionsTitle => '图片';

  @override
  String get memoImageSize => '显示尺寸';

  @override
  String get memoImageSave => '保存或分享图片';

  @override
  String get memoImageCut => '剪切图片';

  @override
  String get memoImageDelete => '删除图片';

  @override
  String get memoImagePaste => '粘贴图片';

  @override
  String get memoImageCutHint => '已剪切图片，移动光标后点击工具栏的粘贴图片。';

  @override
  String get memoImageSaveFailed => '保存图片失败，请稍后重试';

  @override
  String get memoFormatPanelTitle => '格式';

  @override
  String get memoFormatTitle => '标题';

  @override
  String get memoFormatSubtitle => '副标题';

  @override
  String get memoFormatSmallTitle => '小标题';

  @override
  String get memoFormatParagraph => '正文';

  @override
  String get memoOrderedList => '有序列表';

  @override
  String get memoBulletList => '无序列表';

  @override
  String get memoCheckList => '待办列表';

  @override
  String get memoFormatColorTitle => '颜色';

  @override
  String get memoFormatColor => '文字颜色';

  @override
  String get memoFormatHighlight => '高亮';

  @override
  String get memoFormatSize => '字号';

  @override
  String get memoFormatSizeDefault => '默认';

  @override
  String get memoFormatClear => '清除格式';

  @override
  String get memoIndentDecrease => '减少缩进';

  @override
  String get memoIndentIncrease => '增加缩进';

  @override
  String get memoFormatLink => '链接';

  @override
  String get memoLinkTitle => '链接地址';

  @override
  String get memoLinkHint => 'https://example.com';

  @override
  String get memoLinkInvalid => '仅支持以 http:// 或 https:// 开头、不超过 2048 个字符的链接';

  @override
  String get memoLinkRemove => '移除链接';

  @override
  String get memoBold => '加粗';

  @override
  String get memoItalic => '斜体';

  @override
  String get memoUnderline => '下划线';

  @override
  String get memoStrikethrough => '删除线';

  @override
  String get memoInlineCode => '行内代码';

  @override
  String get memoQuote => '引用';

  @override
  String get memoCodeBlock => '代码块';

  @override
  String get memoAlignLeft => '左对齐';

  @override
  String get memoAlignCenter => '居中';

  @override
  String get memoAlignRight => '右对齐';

  @override
  String get memoAlignJustify => '两端对齐';

  @override
  String get memoSearch => '查找';

  @override
  String get memoEdit => '编辑';

  @override
  String get memoDeleteNote => '删除备忘录';

  @override
  String get memoInsertChecklist => '待办事项';

  @override
  String get memoDefaultColor => '默认颜色';

  @override
  String get memoDefaultHighlight => '无高亮';

  @override
  String get memoSearchHint => '笔记内容';

  @override
  String get memoSearchPrevious => '上一条';

  @override
  String get memoSearchNext => '下一条';
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw() : super('zh_TW');

  @override
  String get startupPreparationTitle => '暫時無法完成啟動';

  @override
  String get startupPreparationMessage => '本機設定暫時無法讀取，請重試後繼續使用。';

  @override
  String get startupPreparing => '正在準備資料';

  @override
  String get appUpdateCancelDownload => '取消下載';

  @override
  String get appUpdateReady => '更新已下載，可繼續安裝。';

  @override
  String get appUpdatePaused => '等待網路恢復或系統重試。';

  @override
  String get appUpdateBackground => '正在背景下載，可關閉此視窗。';

  @override
  String get calendarAnniversary => '紀念日';

  @override
  String get calendarNote => '筆記';

  @override
  String get calendarCredential => '帳號密碼';

  @override
  String get calendarTraining => '訓練';

  @override
  String get calendarTemplate => '範本';

  @override
  String get calendarPlan => '計畫';

  @override
  String get syncCenterSubtitle => '查看同步狀態，處理衝突、失敗和待完成的操作';

  @override
  String get calendarEmptyDay => '當天暫無記錄';

  @override
  String get fitnessHomeSyncing => '正在重新整理健身資料';

  @override
  String get fitnessPullLocalSuccess => '已重新整理本機健身資料';

  @override
  String get fitnessPullCloudSuccess => '已同步雲端健身資料';

  @override
  String get fitnessPullCloudFailedButLocalOk => '本機健身資料已重新整理，雲端同步失敗';

  @override
  String get fitnessDetailEmptyExercises => '暫無動作';

  @override
  String get fitnessWorkoutMissing => '暫時找不到這次訓練';

  @override
  String get fitnessTemplateMissing => '暫時找不到這個範本';

  @override
  String get fitnessMissingDetailHint => '請返回上一頁重新選擇。';

  @override
  String get fitnessReorderHint => '長按標題拖曳排序';

  @override
  String get fitnessHomeExerciseLabel => '動作';

  @override
  String get fitnessSetRestTime => '設定休息時間';

  @override
  String get fitnessWarmupLabel => '熱身';

  @override
  String get fitnessRepUnit => '次';

  @override
  String get fitnessSideWeight => '單邊重量';

  @override
  String get fitnessTotalWeight => '總重量';

  @override
  String get fitnessLeftKg => '左kg';

  @override
  String get fitnessRightKg => '右kg';

  @override
  String fitnessSideWeightValue(String left, String right) {
    return '左 $left / 右 $right kg';
  }

  @override
  String fitnessPlanTrainingDays(int count) {
    return '訓練 $count 天';
  }

  @override
  String fitnessPlanRestDays(int count) {
    return '休息 $count 天';
  }

  @override
  String get fitnessExerciseTotal => '動作數';

  @override
  String fitnessSetCount(int count) {
    return '$count組';
  }

  @override
  String get fitnessFinishConfirm => '確定結束訓練並儲存目前用時與完成情況？之後可以重新開始。';

  @override
  String get fitnessStartUsingTemplate => '使用此範本開始訓練';

  @override
  String get fitnessEdit => '編輯';

  @override
  String get fitnessMyPlans => '我的計畫';

  @override
  String get fitnessMyTemplates => '我的範本';

  @override
  String get fitnessViewAll => '查看全部';

  @override
  String get fitnessCreateBlank => '添加訓練';

  @override
  String get fitnessSelectedTraining => '我的訓練';

  @override
  String get fitnessNoSelectedTraining => '當天暫無訓練';

  @override
  String get fitnessNoPlans => '暫無訓練計畫';

  @override
  String get fitnessNoTemplates => '暫無訓練範本';

  @override
  String get memoBackupLocalOnly => '本機備份已儲存，雲端上傳失敗，請稍後重試。';

  @override
  String get appTitle => '芝麻記';

  @override
  String get tabHome => '記帳';

  @override
  String get tabAnalytics => '統計';

  @override
  String get tabCalendar => '日曆';

  @override
  String get tabMine => '我';

  @override
  String get commonCancel => '取消';

  @override
  String get commonConfirm => '確定';

  @override
  String get commonSave => '儲存';

  @override
  String get commonDelete => '刪除';

  @override
  String get commonAdd => '添加';

  @override
  String get commonOk => '確定';

  @override
  String get commonDone => '完成';

  @override
  String commonSelectedCount(int count) {
    return '已選 $count 項';
  }

  @override
  String get commonSelectAll => '全選';

  @override
  String get commonDeselectAll => '取消全選';

  @override
  String get commonExitSelection => '退出選擇';

  @override
  String commonDeleteSelectedCount(int count) {
    return '刪除（$count）';
  }

  @override
  String commonDeletedCount(int count) {
    return '已刪除 $count 項';
  }

  @override
  String commonDeleteTitleSingle(String object) {
    return '刪除這條$object？';
  }

  @override
  String commonDeleteTitleBatch(String object, int count) {
    return '刪除選中的 $count 條$object？';
  }

  @override
  String commonDeleteDetail(String detail) {
    return '將刪除「$detail」。';
  }

  @override
  String get commonDeleteIrreversible => '此操作無法復原。';

  @override
  String get commonDeleteFailed => '刪除失敗，請重試';

  @override
  String get homeSelectBillMonth => '選擇帳單月份';

  @override
  String get homePickerHint => '上下滑動數字以選擇時間';

  @override
  String get homeBackToCurrentMonth => '回到當月';

  @override
  String get homeMonthExpense => '本月支出';

  @override
  String get homeDetailCategory => '分類';

  @override
  String get homeDetailDate => '記帳日期';

  @override
  String get homeDetailAmount => '記帳金額';

  @override
  String get homeDetailCurrency => '貨幣';

  @override
  String get homeDetailNativeAmount => '折合主貨幣';

  @override
  String get homeDetailMembers => '協作成員';

  @override
  String get homeDetailCreator => '建立者';

  @override
  String get homeDetailLastEditor => '最後編輯';

  @override
  String get homeDetailEditHistory => '編輯記錄';

  @override
  String get homeDetailEditButton => '編輯記帳';

  @override
  String get homeDetailNoHistory => '暫無編輯歷史';

  @override
  String get txDeleteObject => '帳單';

  @override
  String get commonEmpty => '暫無內容';

  @override
  String get commonError => '錯誤';

  @override
  String get commonFailed => '失敗';

  @override
  String get commonOperationFailed => '操作失敗，請稍後重試';

  @override
  String get commonRetry => '重試';

  @override
  String get commonBack => '返回';

  @override
  String get commonNext => '下一步';

  @override
  String get commonFinish => '完成';

  @override
  String get commonOther => '其他';

  @override
  String get commonSearch => '搜尋';

  @override
  String get commonNoteHint => '備註…';

  @override
  String get commonSettings => '設定';

  @override
  String get commonCurrent => '當前';

  @override
  String get commonConfigure => '配置';

  @override
  String get commonPressAgainToExit => '再按一次退出應用程式';

  @override
  String get commonWeekdayMonday => '星期一';

  @override
  String get commonWeekdayTuesday => '星期二';

  @override
  String get commonWeekdayWednesday => '星期三';

  @override
  String get commonWeekdayThursday => '星期四';

  @override
  String get commonWeekdayFriday => '星期五';

  @override
  String get commonWeekdaySaturday => '星期六';

  @override
  String get commonWeekdaySunday => '星期日';

  @override
  String get homeExpense => '支出';

  @override
  String get homeNoRecords => '暫無記帳記錄';

  @override
  String get homeSelectDate => '選擇日期';

  @override
  String homeYear(int year) {
    return '$year年';
  }

  @override
  String homeMonth(String month) {
    return '$month月';
  }

  @override
  String homeMonthExpenseOf(String month) {
    return '$month月支出';
  }

  @override
  String get homeBaseCurrencyNeedLedger => '請先建立帳本';

  @override
  String homeBaseCurrencySwitched(String code) {
    return '已切換帳本幣種為 $code';
  }

  @override
  String get homePullCloudSuccess => '已同步雲端帳本資料';

  @override
  String get homePullCloudFailed => '刷新失敗，請稍後重試';

  @override
  String get homePullLocalSuccess => '已刷新本地帳本資料與設定';

  @override
  String get homePullCloudFailedButLocalOk => '雲端同步失敗，已刷新本地資料（匯率/設定）';

  @override
  String get homeSyncing => '正在重新整理帳本資料';

  @override
  String get dayHomeSyncing => '正在重新整理紀念日本資料';

  @override
  String get dayPullLocalSuccess => '已刷新本地紀念日本資料';

  @override
  String get dayPullCloudSuccess => '已同步雲端紀念日本資料';

  @override
  String get dayPullCloudFailedButLocalOk => '雲端同步失敗，已刷新本地紀念日本資料';

  @override
  String get dayPullLocalFailed => '本地紀念日本刷新失敗，請稍後重試';

  @override
  String get dayPullCloudFailed => '雲端紀念日本刷新失敗，請稍後重試';

  @override
  String get analyticsMonth => '月';

  @override
  String get analyticsYear => '年';

  @override
  String get analyticsWeek => '週';

  @override
  String get analyticsTotalExpenseLabel => '總支出';

  @override
  String get analyticsCategoryLabel => '分類';

  @override
  String get analyticsExpenseRatio => '支出佔比';

  @override
  String get analyticsThisWeek => '本週';

  @override
  String get analyticsBackToThisWeek => '回到本週';

  @override
  String get analyticsBackToThisMonth => '回到本月';

  @override
  String get analyticsBackToThisYear => '回到今年';

  @override
  String analyticsWeekN(int week) {
    return '第$week週';
  }

  @override
  String get analyticsSelectWeek => '選擇週';

  @override
  String get ledgersTitle => '帳本管理';

  @override
  String get ledgersArchivedTitle => '封存帳本';

  @override
  String get ledgersArchivedLabel => '已封存';

  @override
  String get ledgersArchive => '封存帳本';

  @override
  String get ledgersRestore => '恢復使用';

  @override
  String get ledgersArchiveSuccess => '帳本已封存';

  @override
  String get ledgersRestoreSuccess => '帳本已恢復使用';

  @override
  String get ledgersArchivedRestoreRequired => '帳本已封存，請先恢復使用';

  @override
  String get ledgersNew => '添加帳本';

  @override
  String get ledgersClear => '清空當前帳本';

  @override
  String ledgersClearMessage(Object name) {
    return '確定要清空帳本「$name」的所有帳單嗎？此操作不可復原。帳本本身會保留，僅刪除帳單資料。';
  }

  @override
  String get ledgerDefaultName => '預設帳本';

  @override
  String get ledgersEdit => '編輯帳本';

  @override
  String get ledgersDelete => '刪除帳本';

  @override
  String get ledgersDeleteConfirm => '刪除帳本';

  @override
  String get ledgersDeleteMessage =>
      '確定要刪除該帳本及其全部記錄嗎？此操作不可復原。\\n若雲端存在備份，也會一併刪除。';

  @override
  String get ledgersDeleted => '已刪除';

  @override
  String get ledgersClearTitle => '清空帳本';

  @override
  String get ledgersClearSuccess => '帳本已清空';

  @override
  String get ledgersCreateSuccess => '帳本建立成功';

  @override
  String get ledgerNameLabel => '帳本名稱';

  @override
  String get ledgerNameHint => '請輸入帳本名稱';

  @override
  String get ledgersDefaultLedgerName => '預設帳本';

  @override
  String get ledgersCurrency => '幣種';

  @override
  String get ledgersMonthStartDay => '每月起始日';

  @override
  String get ledgersMonthStartDayHint =>
      '統計與預算以所選日期（1~31日）作為每月週期起點。當月沒有該日期時，自動取當月最後一天（30、29或28日）。';

  @override
  String get ledgersMonthStartDayNatural => '1日（自然月）';

  @override
  String ledgersMonthStartDayValue(int day) {
    return '每月$day日';
  }

  @override
  String get ledgersSearchCurrency => '搜尋：中文或代碼';

  @override
  String get ledgersCreate => '添加帳本';

  @override
  String ledgersRecords(String count) {
    return '筆數：$count';
  }

  @override
  String ledgersExpense(String expense) {
    return '支出：$expense';
  }

  @override
  String get ledgersEmpty => '暫無帳本';

  @override
  String get ledgersSectionLocal => '本地帳本';

  @override
  String get ledgersSectionCloud => '雲端帳本';

  @override
  String get joinSharedTitle => '加入共享帳本';

  @override
  String get joinSharedCodeHint => '輸入邀請碼';

  @override
  String get joinSharedQuery => '查詢';

  @override
  String get joinSharedQueryFailed => '邀請碼無效或已過期';

  @override
  String get joinSharedAlreadyOwner => '你已經是該帳本的 Owner，無需透過邀請碼加入';

  @override
  String get joinSharedAccept => '接受邀請';

  @override
  String get joinSharedSuccess => '已加入帳本';

  @override
  String get joinSharedNeedLogin => '加入共享帳本需先登入';

  @override
  String get joinSharedPreviewTitle => '邀請詳情';

  @override
  String get ledgersActionMoveToCloud => '移動到雲端';

  @override
  String get ledgersActionMoveToLocal => '移動到本地';

  @override
  String get ledgersActionCopyToLocal => '複製到本地';

  @override
  String ledgersMoveToCloudMessage(String name) {
    return '帳本\"$name\"的資料將上傳到雲端，並在各裝置間同步。';
  }

  @override
  String ledgersMoveToLocalMessage(String name) {
    return '帳本\"$name\"將從雲端刪除，僅保留在這台裝置上，其他裝置將不再看得到它。';
  }

  @override
  String ledgersCopyToLocalMessage(String name) {
    return '將帳本\"$name\"複製一份到本地，雲端原帳本保持不變。';
  }

  @override
  String get ledgersMoveToCloudSuccess => '已移動到雲端';

  @override
  String get ledgersMoveToLocalSuccess => '已移動到本地';

  @override
  String get ledgersCopyToLocalSuccess => '已複製到本地';

  @override
  String ledgersSwitched(String name) {
    return '已切換到帳本「$name」';
  }

  @override
  String get categoryTitle => '分類管理';

  @override
  String get categoryExpense => '支出分類';

  @override
  String get categoryEmpty => '暫無分類';

  @override
  String get importReading => '讀取檔案中…';

  @override
  String get importPreparing => '準備中…';

  @override
  String get importConfirmMapping => '確認對應';

  @override
  String get importCategoryMapping => '分類對應';

  @override
  String get importNoDataParsed => '未解析到任何資料，請返回上一頁檢查 CSV 內容或分隔符。';

  @override
  String get importFieldAmount => '金額';

  @override
  String get importFieldNote => '備註';

  @override
  String get importNextStep => '下一步';

  @override
  String get importPreviousStep => '上一步';

  @override
  String get importStartImport => '開始匯入';

  @override
  String get importInProgress => '正在匯入…';

  @override
  String get importFetchingRates => '正在取得匯率…';

  @override
  String get importXlsxFormulaError => '偵測到公式儲存格，請先在 Excel 中另存為值後重試';

  @override
  String get importPrecheckTitle => '匯入預檢查';

  @override
  String importProgressRunning(Object done, Object total) {
    return '已處理：$done/$total';
  }

  @override
  String get importCancelled => '（已取消）';

  @override
  String get mineTitle => '我的';

  @override
  String get mineLanguageSettings => '語言設定';

  @override
  String get mineDiagnosticsLogExport => '匯出診斷日誌';

  @override
  String get diagnosticsLogEmpty => '暫無可匯出的日誌';

  @override
  String get languageTitle => '語言設定';

  @override
  String get languageChinese => '简体中文';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSystemDefault => '跟隨系統';

  @override
  String get mineCloudService => '備份與雲端同步';

  @override
  String get cloudBackupUrlLabel => '服務地址';

  @override
  String get cloudBackupAnonKeyLabel => 'Anon Key';

  @override
  String get cloudBackupBucketLabel => '儲存桶';

  @override
  String get cloudBackupAccountLabel => '帳號';

  @override
  String get cloudBackupPasswordLabel => '密碼';

  @override
  String get cloudBackupUsernameLabel => '使用者名稱';

  @override
  String get cloudBackupRemotePathLabel => '遠端路徑';

  @override
  String get cloudBackupEndpointLabel => 'Endpoint';

  @override
  String get cloudBackupRegionLabel => 'Region';

  @override
  String get cloudBackupAccessKeyLabel => 'Access Key';

  @override
  String get cloudBackupSecretKeyLabel => 'Secret Key';

  @override
  String get cloudBackupSslLabel => '使用 SSL';

  @override
  String get cloudBackupPortLabel => '連接埠';

  @override
  String get cloudBackupNotConfigured => '未設定';

  @override
  String get cloudBackupConfiguredInactive => '已設定，目前未使用';

  @override
  String get cloudBackupActiveNoSuccess => '目前使用 · 尚無成功備份';

  @override
  String cloudBackupActiveLastSuccess(String time) {
    return '目前使用 · 上次成功 $time';
  }

  @override
  String get mineCategoryManagement => '分類管理';

  @override
  String get mineReminderSettings => '通知設定';

  @override
  String get categoryEditTitle => '編輯分類';

  @override
  String get categoryNewTitle => '添加分類';

  @override
  String get categoryDetailTooltip => '分類匯總';

  @override
  String get categoryDefaultTitle => '預設分類';

  @override
  String get categoryNameLabel => '分類名稱';

  @override
  String get categoryNameHint => '請輸入分類名稱';

  @override
  String get categoryIconLabel => '分類圖示';

  @override
  String get categoryCurrentIcon => '當前圖示';

  @override
  String get categorySaveError => '儲存失敗';

  @override
  String categoryUpdated(Object name) {
    return '分類\"$name\"已更新';
  }

  @override
  String categoryCreated(Object name) {
    return '分類\"$name\"已建立';
  }

  @override
  String get categoryCannotDelete => '無法刪除';

  @override
  String get categoryClearUnused => '清理未使用分類';

  @override
  String categoryClearUnusedMessage(Object count) {
    return '確定要刪除 $count 個未使用的分類嗎？此操作無法撤銷。';
  }

  @override
  String get categoryClearUnusedListTitle => '將被刪除的分類：';

  @override
  String get categoryClearUnusedEmpty => '暫無未使用的分類';

  @override
  String categoryClearUnusedSuccess(Object count) {
    return '已刪除 $count 個分類';
  }

  @override
  String get categoryClearUnusedFailed => '清空失敗';

  @override
  String get categoryDeleteError => '刪除失敗';

  @override
  String get categoryParentCategoryTitle => '所屬分類';

  @override
  String get categorySelectParentHint => '請選擇所屬分類';

  @override
  String get categorySelectParentTitle => '選擇所屬分類';

  @override
  String get categoryHasSubCategories => '此分類包含子分類，無法變更所屬分類';

  @override
  String get categorySearchCategory => '搜尋分類';

  @override
  String get categoryTopLevelLabel => '分類';

  @override
  String get categorySecondLevelLabel => '子分類';

  @override
  String get appearanceThemeMode => '顯示模式';

  @override
  String get appearanceThemeModeSystem => '跟隨系統';

  @override
  String get appearanceThemeModeLight => '亮色模式';

  @override
  String get appearanceThemeModeDark => '暗黑模式';

  @override
  String get reminderTitle => '記帳提醒';

  @override
  String get reminderBody => '別忘了記錄今天的支出哦 💰';

  @override
  String get reminderDailyTitle => '記帳提醒';

  @override
  String get reminderTimeTitle => '每日提醒時間';

  @override
  String get commonSelectTime => '選擇時間';

  @override
  String get reminderPermissionRequired => '請在系統設定中允許通知，並開啟對應提醒管道';

  @override
  String get reminderCheckBattery => '耗電管理';

  @override
  String get reminderStatusUnavailable => '暫時無法讀取狀態，請稍後重試';

  @override
  String get reminderStatusLoading => '正在讀取系統設定…';

  @override
  String get reminderChannelNotCreated => '尚未建立';

  @override
  String get reminderBatteryIgnored => '耗電管理：已豁免系統省電限制';

  @override
  String get reminderBatteryNotIgnored => '耗電管理：未豁免系統省電限制';

  @override
  String get reminderCheckChannel => '通知管理';

  @override
  String get reminderStatusNotificationLabel => '通知';

  @override
  String get reminderStatusImportanceLabel => '重要性';

  @override
  String get reminderStatusSoundLabel => '聲音';

  @override
  String get reminderStatusVibrationLabel => '震動';

  @override
  String get reminderStatusDndLabel => '勿擾';

  @override
  String get reminderStatusOn => '開啟';

  @override
  String get reminderStatusOff => '關閉';

  @override
  String get reminderStatusDndBypass => '允許打擾';

  @override
  String get reminderStatusDndFollow => '遵循系統';

  @override
  String get reminderImportanceHigh => '高';

  @override
  String get reminderImportanceDefault => '預設';

  @override
  String get reminderImportanceLow => '低';

  @override
  String get reminderImportanceMin => '最低';

  @override
  String get reminderImportanceNone => '關閉';

  @override
  String get reminderImportanceUnknown => '未知';

  @override
  String get reminderOpenAppSettings => '應用設定';

  @override
  String get reminderAutoStartSettings => '自動啟動設定';

  @override
  String get reminderAutoStartAdvice =>
      '目前裝置無法直接開啟自動啟動頁面，請在系統設定中手動開啟。\n\n一加、OPPO、realme：設定 → 應用程式 → 自動啟動 → 芝麻記。\n\n其他裝置：搜尋「自動啟動」或「應用程式啟動管理」，允許芝麻記自動啟動。選單名稱可能因系統版本不同。';

  @override
  String get reminderDescription =>
      '設定僅對目前裝置生效。關閉通知會暫停所有提醒，並保留各項設定。紀念日按天合併提醒，預先安排未來一年，在開啟應用程式、日期或記錄變更時更新。';

  @override
  String get reminderAndroidInstructions =>
      '• 在通知管理中分別開啟記帳、紀念日和健身休息提醒，聲音與震動也在此設定。\n• 允許「鬧鐘和提醒」權限，減少提醒延遲。系統可能顯示下一次鬧鐘標誌；記帳和紀念日使用一般通知，健身休息結束時依設定發出聲音或震動。\n• 背景執行和自動啟動需分別開啟。耗電管理狀態僅反映系統省電豁免，廠商限制需單獨檢查。\n• 強制停止應用程式可能清除提醒排程，重新開啟芝麻記可恢復未來提醒。靜音和勿擾模式可能影響提示聲音。';

  @override
  String get categoryDetailLoadFailed => '載入失敗，請重試';

  @override
  String get categoryDetailSummaryTitle => '分類匯總';

  @override
  String get categoryDetailTotalCount => '總筆數';

  @override
  String get categoryDetailTotalAmount => '總金額';

  @override
  String get categoryDetailAverageAmount => '平均金額';

  @override
  String get categoryDetailSortTitle => '排序';

  @override
  String get categoryDetailSortTimeDesc => '時間↓';

  @override
  String get categoryDetailSortTimeAsc => '時間↑';

  @override
  String get categoryDetailSortAmountDesc => '金額↓';

  @override
  String get categoryDetailSortAmountAsc => '金額↑';

  @override
  String get categoryDetailNoTransactions => '暫無交易記錄';

  @override
  String get categoryDetailNoTransactionsSubtext => '該分類下暫無交易記錄';

  @override
  String categoryMigrationTransactionLabel(int count) {
    return '$count筆';
  }

  @override
  String categoryTemplateSelectedCount(int count) {
    return '本次已勾選 $count 項';
  }

  @override
  String get categoryTemplateSelectAll => '全選';

  @override
  String get categoryTemplateDeselectAll => '取消全選';

  @override
  String get categoryTemplateConfirmTitle => '確認添加';

  @override
  String categoryTemplateConfirmMessage(int count) {
    return '確定將勾選的 $count 個分類加入分類表嗎？';
  }

  @override
  String categoryTemplateAddSuccess(int count) {
    return '已添加 $count 個分類';
  }

  @override
  String get categoryManageAdd => '添加分類';

  @override
  String get categoryManageDelete => '批次刪除分類';

  @override
  String get categoryManageConfirmDelete => '確認刪除';

  @override
  String get categoryManageReorderHint => '長按調整分類順序';

  @override
  String get categorySelectParentsTitle => '選擇父分類';

  @override
  String get categoryChildrenTitle => '子分類';

  @override
  String categoryManageSubcategoryCount(int count) {
    return '子分類：$count';
  }

  @override
  String categorySubcategoryCount(int count) {
    return '$count 個子分類';
  }

  @override
  String categoryTransactionBreakdown(int direct, int total) {
    return '直屬交易 $direct 筆 · 共 $total 筆';
  }

  @override
  String get categorySharedManageBannerOwner => '共享帳本：分類的添加、修改、刪除會同步給所有成員';

  @override
  String get categorySharedManageBannerEditor =>
      '共享帳本記帳使用擁有者的分類；此處的編輯僅影響你的個人分類';

  @override
  String get categorySortSaveFailed => '排序保存失敗，請重試';

  @override
  String get categoryDeleteOptionAll => '刪除分類及其全部子分類和資料';

  @override
  String get categoryDeleteOptionMigrate => '刪除分類及其子分類並遷移所有資料到其他分類';

  @override
  String get categoryDeleteOptionPromote => '刪除分類及其直接資料，子分類及其資料獨立保留';

  @override
  String get categoryDeleteSelectedTitle => '刪除選中的分類';

  @override
  String categoryDeleteSelectedSubtitleWithSub(int count) {
    return '確定要刪除 $count 個選中分類並且清空分類下的資料嗎？（包含子分類和資料）此操作無法撤銷。';
  }

  @override
  String categoryDeleteSelectedSubtitleWithoutSub(int count) {
    return '確定要刪除 $count 個選中分類並且清空分類下的資料嗎？（不含子分類和資料）此操作無法撤銷。';
  }

  @override
  String get categoryMigrateSelectTargetTitle => '選擇資料遷移到的分類';

  @override
  String get categoryMigrateConfirmButton => '確定（遷移分類資料並刪除分類）';

  @override
  String categoryMigrateChildLabel(Object parent) {
    return '所屬：$parent';
  }

  @override
  String get subcategoryAdd => '添加子分類';

  @override
  String get subcategoryDelete => '批次刪除';

  @override
  String get subcategoryDeleteOptionAll => '刪除分類和分類下的所有資料';

  @override
  String get subcategoryDeleteOptionMigrate => '刪除分類並將分類下的所有資料遷移到其他分類';

  @override
  String subcategoryDeleteSelectedSubtitle(int count) {
    return '確定要刪除 $count 個選中分類並且清空分類下的資料嗎？此操作無法撤銷。';
  }

  @override
  String get subcategoryEmpty => '暫無子分類';

  @override
  String get cloudFirstSaveSwitchTitle => '設定已儲存';

  @override
  String get cloudFirstSaveSwitchMessage => '是否立即切換到該雲端服務作為目前同步設定？';

  @override
  String get cloudSaveOnlyNoSwitch => '暫不切換';

  @override
  String get cloudSaveAndSwitch => '立即切換';

  @override
  String get cloudClearConfig => '清除設定';

  @override
  String get cloudClearConfigConfirmTitle => '清除雲端設定';

  @override
  String get cloudClearConfigConfirmMessage =>
      '確定要清除該雲端服務的設定嗎？\n雲端已備份的資料不會被刪除，你可以隨時重新設定並恢復。';

  @override
  String get cloudClearConfigDone => '設定已清除';

  @override
  String get authLogin => '登入';

  @override
  String get authPassword => '密碼';

  @override
  String get authErrorInvalidCredentials => '手機號碼或密碼錯誤';

  @override
  String get authErrorRateLimit => '操作過於頻繁，請稍後再試。';

  @override
  String get authErrorNetworkIssue => '網路異常，請檢查網路後重試。';

  @override
  String get authErrorServerNotConfigured =>
      '此版本尚未設定帳號伺服器，暫時無法登入或註冊。你可以返回並繼續使用本機功能。';

  @override
  String get exportCsvHeaderType => '類型';

  @override
  String get exportCsvHeaderCategory => '分類';

  @override
  String get exportCsvHeaderSubCategory => '子分類';

  @override
  String get exportCsvHeaderAmount => '金額';

  @override
  String get exportCsvHeaderNote => '備註';

  @override
  String get exportCsvHeaderTime => '時間';

  @override
  String get exportSuccessTitle => '匯出成功';

  @override
  String get exportFailedTitle => '匯出失敗';

  @override
  String get exportTypeExpense => '支出';

  @override
  String get currencyCNY => '人民幣';

  @override
  String get currencyUSD => '美元';

  @override
  String get currencyEUR => '歐元';

  @override
  String get currencyJPY => '日元';

  @override
  String get currencyHKD => '港幣';

  @override
  String get currencyTWD => '新台幣';

  @override
  String get currencyGBP => '英鎊';

  @override
  String get currencyAUD => '澳元';

  @override
  String get currencyCAD => '加元';

  @override
  String get currencyKRW => '韓元';

  @override
  String get currencySGD => '新加坡元';

  @override
  String get currencyMYR => '馬來西亞令吉';

  @override
  String get currencyTHB => '泰銖';

  @override
  String get currencyIDR => '印尼盾';

  @override
  String get currencyPHP => '菲律賓披索';

  @override
  String get currencyVND => '越南盾';

  @override
  String get currencyINR => '印度盧比';

  @override
  String get currencyRUB => '俄羅斯盧布';

  @override
  String get currencyBYN => '白俄羅斯盧布';

  @override
  String get currencyNZD => '紐西蘭元';

  @override
  String get currencyCHF => '瑞士法郎';

  @override
  String get currencySEK => '瑞典克朗';

  @override
  String get currencyNOK => '挪威克朗';

  @override
  String get currencyDKK => '丹麥克朗';

  @override
  String get currencyBRL => '巴西雷亞爾';

  @override
  String get currencyMXN => '墨西哥披索';

  @override
  String get currencyTRY => '土耳其里拉';

  @override
  String get currencyZAR => '南非蘭特';

  @override
  String get currencyAED => '阿聯酋迪拉姆';

  @override
  String get currencySAR => '沙烏地里亞爾';

  @override
  String get currencyPLN => '波蘭茲羅提';

  @override
  String get currencyCZK => '捷克克朗';

  @override
  String get currencyHUF => '匈牙利福林';

  @override
  String get currencyARS => '阿根廷披索';

  @override
  String get currencyCLP => '智利披索';

  @override
  String get currencyCOP => '哥倫比亞披索';

  @override
  String get currencyPEN => '秘魯索爾';

  @override
  String get currencyEGP => '埃及鎊';

  @override
  String get currencyNGN => '奈及利亞奈拉';

  @override
  String get currencyKZT => '哈薩克坦吉';

  @override
  String get currencyUAH => '烏克蘭格里夫納';

  @override
  String get currencyILS => '以色列新謝克爾';

  @override
  String get currencyPKR => '巴基斯坦盧比';

  @override
  String get currencyBDT => '孟加拉塔卡';

  @override
  String get currencyLKR => '斯里蘭卡盧比';

  @override
  String get currencyMMK => '緬甸元';

  @override
  String get recurringTransactionEnabled => '啟用';

  @override
  String get recurringTransactionDisabled => '關閉';

  @override
  String get recurringTransactionTitle => '週期帳單';

  @override
  String get recurringTransactionAdd => '添加週期帳單';

  @override
  String get recurringTransactionEdit => '編輯週期帳單';

  @override
  String get recurringTransactionFrequency => '週期頻率';

  @override
  String get recurringTransactionDaily => '每天';

  @override
  String get recurringTransactionWeekly => '每週';

  @override
  String get recurringTransactionMonthly => '每月';

  @override
  String get recurringTransactionYearly => '每年';

  @override
  String get recurringTransactionInterval => '間隔';

  @override
  String get recurringTransactionDayOfMonth => '每月第幾天';

  @override
  String get recurringTransactionStartDate => '開始日期';

  @override
  String get recurringTransactionEndDate => '結束日期';

  @override
  String get recurringTransactionNoEndDate => '永久週期';

  @override
  String get recurringTransactionDeleteConfirm => '確定要刪除這個週期帳單嗎？';

  @override
  String get recurringTransactionEndBeforeStart => '結束日期不能早於開始日期';

  @override
  String recurringTransactionEveryNDays(int n) {
    return '每 $n 天';
  }

  @override
  String recurringTransactionEveryNWeeks(int n) {
    return '每 $n 週';
  }

  @override
  String recurringTransactionEveryNMonths(int n) {
    return '每 $n 個月';
  }

  @override
  String recurringTransactionEveryNYears(int n) {
    return '每 $n 年';
  }

  @override
  String get ledgerSelectTitle => '選擇帳本';

  @override
  String get cloudTestConnection => '測試連線';

  @override
  String cloudLastTestTime(String time) {
    return '上次測試時間：$time';
  }

  @override
  String get cloudLocalStorageTitle => '本地儲存';

  @override
  String get cloudLocalStorageSubtitle => '資料僅儲存在本地裝置';

  @override
  String get localBackupPageTitle => '本地儲存';

  @override
  String get localBackupAutoTitle => '自動本地備份';

  @override
  String get localBackupAutoSubtitle => '每天首次開啟應用程式時自動備份資料庫快照';

  @override
  String get localBackupNowTooltip => '立即備份';

  @override
  String get localBackupSuccess => '備份成功';

  @override
  String get localBackupFailed => '備份失敗，請檢查可用儲存空間';

  @override
  String get localBackupListHint => '選擇一個資料進行恢復：';

  @override
  String get localBackupImportFromFile => '匯入檔案恢復';

  @override
  String get localBackupImportInvalidFile => '請選擇 .snbak 格式的備份檔案';

  @override
  String get localBackupListEmpty => '暫無備份';

  @override
  String get cloudCustomSupabaseTitle => '自訂 Supabase';

  @override
  String get cloudCustomSupabaseSubtitle => '點擊設定自建Supabase服務';

  @override
  String get cloudCustomWebdavTitle => '自訂 WebDAV';

  @override
  String get cloudCustomWebdavSubtitle => '點擊設定堅果雲/Nextcloud等';

  @override
  String get cloudCustomS3Title => 'S3 協議儲存';

  @override
  String get cloudCustomS3Subtitle => 'AWS S3 / Cloudflare R2 / MinIO';

  @override
  String get cloudTabOffline => '離線模式';

  @override
  String get cloudTabBackup => '備份同步';

  @override
  String get cloudBackupEntryLocalOnly => '僅本地備份';

  @override
  String get cloudBackupEntryFailed => '上次備份失敗，將自動重試';

  @override
  String get cloudBackupStatusTitle => '備份狀態';

  @override
  String get cloudBackupUploadNow => '立即上傳到雲端';

  @override
  String get cloudBackupUploading => '正在上傳…';

  @override
  String get cloudBackupUploadSuccess => '上傳成功';

  @override
  String get cloudBackupRestoreFromCloud => '從雲端恢復';

  @override
  String get cloudBackupDownloading => '正在下載…';

  @override
  String get cloudBackupDownloadSuccess => '已下載，即將開啟恢復頁';

  @override
  String get cloudBackupDownloadFailed => '下載失敗，請檢查雲端配置與網路';

  @override
  String get cloudBackupNoRemote => '雲端暫無備份';

  @override
  String get cloudBackupAutoSyncTitle => '自動備份到雲端';

  @override
  String get cloudBackupAutoSyncSubtitle => '每次自動備份時同步上傳到雲端';

  @override
  String get localBackupRestoreHint => '點擊備份進入恢復流程';

  @override
  String get cloudStatusNotTested => '未測試';

  @override
  String get cloudStatusNormal => '連線正常';

  @override
  String get cloudStatusFailed => '連線失敗';

  @override
  String get cloudTestSuccessMessage => '連線正常，設定有效';

  @override
  String get cloudTestFailedMessage => '連線失敗';

  @override
  String get cloudSwitchConfirmTitle => '切換雲端服務';

  @override
  String get cloudSwitchConfirmMessage => '切換雲端服務將登出目前帳號。確認切換？';

  @override
  String get cloudSwitchFailedTitle => '切換失敗';

  @override
  String get cloudSwitchFailedConfigMissing => '請先設定此雲端服務';

  @override
  String get cloudConfigInvalidMessage => '請填寫完整資訊';

  @override
  String get cloudSaveFailed => '儲存失敗';

  @override
  String cloudSwitchedTo(String type) {
    return '已切換至 $type';
  }

  @override
  String get cloudConfigureSupabaseTitle => '設定 Supabase';

  @override
  String get cloudConfigureWebdavTitle => '設定 WebDAV';

  @override
  String get cloudConfigureS3Title => '設定 S3';

  @override
  String get welcomeHomeBookkeeping => '記帳';

  @override
  String get welcomeHomeAnniversary => '紀念日';

  @override
  String get welcomeHomeFitness => '健身';

  @override
  String get welcomeHomeMemo => '備忘錄';

  @override
  String get calendarToday => '回到今天';

  @override
  String get commonUncategorized => '未分類';

  @override
  String get appLockTitle => '應用上鎖';

  @override
  String get appLockEnable => '啟用應用鎖';

  @override
  String get appLockEnableDesc => '啟動和切回應用時需要驗證身份';

  @override
  String get appLockSetPin => '設定密碼';

  @override
  String get appLockChangePin => '修改密碼';

  @override
  String get appLockVerifyPin => '驗證密碼';

  @override
  String get appLockVerifyCurrentPin => '請輸入當前密碼';

  @override
  String get appLockSetNewPin => '請設定新密碼';

  @override
  String get appLockConfirmPin => '請再次輸入密碼';

  @override
  String get appLockEnterPin => '請輸入密碼';

  @override
  String get appLockPinSetSuccess => '密碼設定成功';

  @override
  String get appLockDisabled => '應用鎖已關閉';

  @override
  String get appLockBiometric => '生物辨識解鎖';

  @override
  String get appLockBiometricDesc => '使用Face ID或指紋快速解鎖';

  @override
  String get appLockBiometricReason => '請驗證身份以解鎖芝麻記';

  @override
  String get appLockTimeout => '自動鎖定時間';

  @override
  String get appLockTimeoutImmediate => '立即';

  @override
  String get appLockTimeout1Min => '1分鐘後';

  @override
  String get appLockTimeout5Min => '5分鐘後';

  @override
  String get appLockTimeout15Min => '15分鐘後';

  @override
  String dayOfMonth(int day) {
    return '每月$day日';
  }

  @override
  String get sharedRoleOwner => '所有者';

  @override
  String get sharedRoleEditor => '編輯者';

  @override
  String get commonCopied => '已複製';

  @override
  String get sharedInviteFormRole => '角色';

  @override
  String get sharedInviteFormExpiry => '有效期';

  @override
  String sharedInviteExpiryDays(int n) {
    return '$n 天';
  }

  @override
  String get sharedInviteGenerate => '生成邀請碼';

  @override
  String get sharedInviteGenerateAnother => '重新生成邀请码';

  @override
  String get sharedInviteCopyCode => '複製邀請碼';

  @override
  String get sharedInviteShareCode => '分享邀請碼';

  @override
  String sharedInviteExpiresAt(String dt) {
    return '邀請將在 $dt 失效';
  }

  @override
  String get sharedInviteWarning => '邀请码仅可使用一次。重新生成将使本账本此前尚未使用的邀请码失效。';

  @override
  String get sharedInviteInstruction =>
      '请对方从记账首页进入账本列表，再选择加入共享账本。 新邀請碼產生成功後，此帳本之前未使用的邀請碼自動失效。';

  @override
  String sharedInviteShareText(String ledger, String code) {
    return '邀請你加入芝麻記共享帳本「$ledger」\n\n邀請碼:$code\n\n打開芝麻記 → 我的 → 加入共享帳本，輸入此碼即可。';
  }

  @override
  String get ledgerAaDescription => '記錄成員各自承擔的費用';

  @override
  String ledgerMemberCount(int count) {
    return '$count 人';
  }

  @override
  String get ledgerOwnerDescription => '管理帳本與成員';

  @override
  String get ledgerEditorDescription => '共同記帳與編輯';

  @override
  String ledgerInviteDescription(String ledger) {
    return '邀請朋友加入「$ledger」，一起記帳。';
  }

  @override
  String get ledgerInviteRoleDescription => '可檢視和編輯帳本中的記錄。';

  @override
  String get ledgerInviteMembers => '邀請成員';

  @override
  String get sharedMembersStatsAllTime => '全部時間';

  @override
  String sharedMembersStatsSummary(
    int memberCount,
    int txCount,
    String currency,
  ) {
    return '$memberCount 位支出人 · $txCount 筆支出 · $currency';
  }

  @override
  String get sharedMembersStatsDistribution => '支出分布';

  @override
  String get sharedMembersStatsSortHint => '按支出金額從高到低';

  @override
  String get sharedMembersStatsScopeHint =>
      '按支出人統計，金額折算為本位幣；未指定支出人的記錄不計入。此處為實際支出，不代表 AA 應攤金額。';

  @override
  String get ledgerBasicSettings => '基本設定';

  @override
  String get ledgerAaLabel => 'AA 分攤';

  @override
  String get ledgerMembersTitle => '帳本成員';

  @override
  String get ledgerVirtualMembersTitle => '虛擬成員';

  @override
  String get sharedMembersExpenseTotal => '成員支出合計';

  @override
  String get sharedMembersPageTitle => '成員管理';

  @override
  String get ledgersLeaveAndDelete => '退出並刪除';

  @override
  String get ledgersLeaveAndDeleteConfirm => '退出並刪除帳本';

  @override
  String ledgersLeaveAndDeleteMessage(String name) {
    return '確定要退出並刪除共享帳本「$name」嗎？\n退出後雲端將移除你的成員身分，本地資料全部清空，且無法再存取其中的交易。';
  }

  @override
  String get ledgersLeaveAndDeleteSuccess => '已退出並刪除帳本';

  @override
  String get ledgersDeleteShared => '刪除共享帳本';

  @override
  String get ledgersDeleteSharedConfirm => '刪除共享帳本';

  @override
  String ledgersDeleteSharedMessage(String name) {
    return '確定要刪除共享帳本「$name」嗎？\n此操作會一併移除所有協作者並清空他們的本地資料，不可恢復。';
  }

  @override
  String get ledgersDeleteSharedSuccess => '已刪除共享帳本';

  @override
  String get sharedMembersRemoveTitle => '移除成員';

  @override
  String get sharedMembersRemoveCta => '移除該成員';

  @override
  String sharedMembersRemoveConfirm(String name) {
    return '確定移除 $name?ta 將立即失去對該帳本的訪問。';
  }

  @override
  String get sharedMembersRemoved => '已移除成員';

  @override
  String get sharedMembersRemoveFailed => '移除成員失敗，請稍後再試';

  @override
  String get sharedMembersSaveFirst => '請先保存帳本';

  @override
  String get sharedMembersLoadFailed => '成員列表載入失敗';

  @override
  String get sharedMembersRetry => '重試';

  @override
  String sharedTxCreatedBy(String name) {
    return '$name 建立';
  }

  @override
  String sharedTxEditedBy(String name) {
    return '$name 最後編輯';
  }

  @override
  String sharedTxCreatedAndEditedBy(String name) {
    return '$name 建立並編輯';
  }

  @override
  String get sharedMembersStatsTitle => '成員支出';

  @override
  String get sharedMembersStatsEmpty => '暫無記帳';

  @override
  String sharedMembersStatsTxCount(int count) {
    return '$count筆';
  }

  @override
  String get exchangeRatePageTitle => '匯率管理';

  @override
  String get rateSourceAuto => '自動';

  @override
  String get rateSourceManual => '手動';

  @override
  String rateUpdatedAt(String date) {
    return '$date 更新';
  }

  @override
  String get rateNotFetched => '未取得';

  @override
  String get rateEditTitle => '編輯匯率';

  @override
  String rateInverseHint(String base, String rate, String quote) {
    return '反向參考:1 $base ≈ $rate $quote';
  }

  @override
  String get rateResetToAuto => '恢復自動';

  @override
  String get rateRefreshSuccess => '匯率已更新';

  @override
  String get rateRefreshFailed => '取得失敗,可手動設定匯率';

  @override
  String get rateDisclaimer => '資料來源:開源匯率資料,每日更新;折算僅供參考,可能與銀行實際牌價有差異。';

  @override
  String get txRateLabel => '匯率';

  @override
  String get txRateMissingHint => '請手動填寫本筆匯率後儲存';

  @override
  String get ledgerBaseCurrencyLabel => '帳本幣種';

  @override
  String statsConvertedFootnote(Object currency) {
    return '含外幣,已按各筆記帳時匯率折算為 $currency';
  }

  @override
  String get ledgerCurrencyChangeRecalcHint => '修改本位幣將按當前匯率重算全部歷史交易的折算值';

  @override
  String get ledgerCurrencyChangeRecalcWarning =>
      '歷史折算值將按最新匯率重算並覆蓋，往返切換（切走再切回）也無法還原原始折算值';

  @override
  String get recalcForeignTxBanner => '偵測到該帳本有未折算的外幣交易';

  @override
  String get recalcForeignTxAction => '按當前匯率重算折算';

  @override
  String recalcForeignTxDone(Object count) {
    return '已重算 $count 筆外幣交易的折算值';
  }

  @override
  String get txCurrencyPickerTitle => '選擇幣種';

  @override
  String get txAddEntryTitle => '記一筆';

  @override
  String get txDeleteLongPress => '長按清空';

  @override
  String get txSelectDateTimeTitle => '選擇交易時間';

  @override
  String get txSelectDateTimeHint => '上下滑動數字以選擇時間';

  @override
  String get txEditCategory => '編輯分類';

  @override
  String get txEditCategoryReadOnly => '編輯分類（共享帳本唯讀）';

  @override
  String get txLedgerBaseCurrency => '帳本幣種';

  @override
  String recalcSyncCountHint(Object count) {
    return '將重算並同步 $count 筆交易';
  }

  @override
  String get analyticsLoadFailed => '載入失敗，請重試';

  @override
  String get analyticsRetry => '重試';

  @override
  String get exportCsvHeaderCurrency => '幣種';

  @override
  String get importFieldCurrency => '幣種';

  @override
  String get currencyMOP => '澳門元';

  @override
  String get currencyMNT => '蒙古圖格里克';

  @override
  String get currencyKPW => '朝鲜元';

  @override
  String get currencyKHR => '柬埔寨瑞爾';

  @override
  String get currencyLAK => '老撾基普';

  @override
  String get currencyBND => '文萊元';

  @override
  String get currencyNPR => '尼泊爾盧比';

  @override
  String get currencyBTN => '不丹努爾特魯姆';

  @override
  String get currencyMVR => '马爾代夫拉菲亞';

  @override
  String get currencyAFN => '阿富汗尼';

  @override
  String get currencyUZS => '烏茲別克斯坦索姆';

  @override
  String get currencyTJS => '塔吉克斯坦索莫尼';

  @override
  String get currencyTMT => '土庫曼斯坦马納特';

  @override
  String get currencyKGS => '吉爾吉斯斯坦索姆';

  @override
  String get currencyQAR => '卡塔爾里亞爾';

  @override
  String get currencyKWD => '科威特第納爾';

  @override
  String get currencyBHD => '巴林第納爾';

  @override
  String get currencyOMR => '阿曼里亞爾';

  @override
  String get currencyJOD => '约旦第納爾';

  @override
  String get currencyLBP => '黎巴嫩鎊';

  @override
  String get currencyIQD => '伊拉克第納爾';

  @override
  String get currencyIRR => '伊朗里亞爾';

  @override
  String get currencyYER => '也門里亞爾';

  @override
  String get currencySYP => '敘利亞鎊';

  @override
  String get currencyGEL => '格魯吉亞拉里';

  @override
  String get currencyAMD => '亞美尼亞德拉姆';

  @override
  String get currencyAZN => '阿塞拜疆马納特';

  @override
  String get currencyRON => '羅马尼亞列伊';

  @override
  String get currencyBGN => '保加利亞列弗';

  @override
  String get currencyRSD => '塞爾維亞第納爾';

  @override
  String get currencyISK => '冰岛克朗';

  @override
  String get currencyMDL => '摩爾多瓦列伊';

  @override
  String get currencyALL => '阿爾巴尼亞列克';

  @override
  String get currencyMKD => '北马其顿第納爾';

  @override
  String get currencyBAM => '波黑可兑換马克';

  @override
  String get currencyGIP => '直布羅陀鎊';

  @override
  String get currencyGTQ => '危地马拉格查爾';

  @override
  String get currencyHNL => '洪都拉斯伦皮拉';

  @override
  String get currencyNIO => '尼加拉瓜科多巴';

  @override
  String get currencyCRC => '哥斯達黎加科朗';

  @override
  String get currencyPAB => '巴拿马巴波亞';

  @override
  String get currencyDOP => '多米尼加比索';

  @override
  String get currencyCUP => '古巴比索';

  @override
  String get currencyJMD => '牙買加元';

  @override
  String get currencyTTD => '特立尼達和多巴哥元';

  @override
  String get currencyBSD => '巴哈马元';

  @override
  String get currencyBBD => '巴巴多斯元';

  @override
  String get currencyBZD => '伯利茲元';

  @override
  String get currencyHTG => '海地古德';

  @override
  String get currencyKYD => '开曼群岛元';

  @override
  String get currencyAWG => '阿魯巴弗羅林';

  @override
  String get currencyBMD => '百慕大元';

  @override
  String get currencyUYU => '烏拉圭比索';

  @override
  String get currencyPYG => '巴拉圭瓜拉尼';

  @override
  String get currencyBOB => '玻利維亞诺';

  @override
  String get currencyVES => '委內瑞拉玻利瓦爾';

  @override
  String get currencyGYD => '圭亞那元';

  @override
  String get currencySRD => '蘇里南元';

  @override
  String get currencyFJD => '斐濟元';

  @override
  String get currencyPGK => '巴布亞新幾內亞基那';

  @override
  String get currencySBD => '所羅門群岛元';

  @override
  String get currencyTOP => '湯加潘加';

  @override
  String get currencyVUV => '瓦努阿圖瓦圖';

  @override
  String get currencyWST => '薩摩亞塔拉';

  @override
  String get currencyKES => '肯尼亞先令';

  @override
  String get currencyGHS => '加納塞地';

  @override
  String get currencyMAD => '摩洛哥迪拉姆';

  @override
  String get currencyDZD => '阿爾及利亞第納爾';

  @override
  String get currencyTND => '突尼斯第納爾';

  @override
  String get currencyLYD => '利比亞第納爾';

  @override
  String get currencyETB => '埃塞俄比亞比爾';

  @override
  String get currencyUGX => '烏干達先令';

  @override
  String get currencyTZS => '坦桑尼亞先令';

  @override
  String get currencyRWF => '盧旺達法郎';

  @override
  String get currencyMUR => '毛里求斯盧比';

  @override
  String get currencyBWP => '博茨瓦納普拉';

  @override
  String get currencyNAD => '納米比亞元';

  @override
  String get currencyZMW => '贊比亞克瓦查';

  @override
  String get currencyMWK => '马拉維克瓦查';

  @override
  String get currencyMZN => '莫桑比克梅蒂卡爾';

  @override
  String get currencyAOA => '安哥拉宽扎';

  @override
  String get currencyCDF => '剛果法郎';

  @override
  String get currencyGMD => '岡比亞達拉西';

  @override
  String get currencyGNF => '幾內亞法郎';

  @override
  String get currencyLRD => '利比里亞元';

  @override
  String get currencySLE => '塞拉利昂利昂';

  @override
  String get currencySDG => '蘇丹鎊';

  @override
  String get currencySSP => '南蘇丹鎊';

  @override
  String get currencySOS => '索马里先令';

  @override
  String get currencyDJF => '吉布提法郎';

  @override
  String get currencyERN => '厄立特里亞納克法';

  @override
  String get currencyBIF => '布隆迪法郎';

  @override
  String get currencyCVE => '佛得角埃斯庫多';

  @override
  String get currencySTN => '聖多美多布拉';

  @override
  String get currencySCR => '塞舌爾盧比';

  @override
  String get currencyKMF => '科摩羅法郎';

  @override
  String get currencyLSL => '萊索托洛蒂';

  @override
  String get currencySZL => '斯威士蘭里蘭吉尼';

  @override
  String get currencyMGA => '马達加斯加阿里亞里';

  @override
  String get currencyMRU => '毛里塔尼亞烏吉亞';

  @override
  String get detailImportExportTitle => '資料匯入匯出';

  @override
  String get detailImportExportImportTitle => '匯入資料';

  @override
  String get detailImportExportImportSubtitle => '選擇业务和目標，确認文件内容後導入';

  @override
  String get detailImportExportExportTitle => '匯出資料';

  @override
  String get detailImportExportExportSubtitle => '選擇业务和數據來源，導出全部内容';

  @override
  String get detailImportExportImportPoint1 => '先選擇業務和目標本或健身空間，再選擇檔案並確認匯入。';

  @override
  String get detailImportExportImportPoint2 =>
      '支持 CSV、TSV、TXT、XLSX、JSON。各类数据均可修改字段映射、选择记录并查看导入进度；无需文件版本、来源应用或内部标识。';

  @override
  String get detailImportExportImportPoint3 =>
      '重複匯入同一檔案會略過已匯入記錄；預覽後可勾選匯入內容。健身計畫支援表格匯入，匯入偏好會取代目標空間的偏好。';

  @override
  String get detailImportExportExportPoint1 =>
      '預設勾選記帳、紀念日、備忘錄和健身，各選擇一個本或健身空間，匯出其中的全部內容。';

  @override
  String get detailImportExportExportPoint2 =>
      '記帳匯出全部明細，紀念日匯出全部事項，備忘錄匯出全部內容；健身匯出空間內的訓練紀錄、計畫、範本和健身偏好（含計時狀態）。';

  @override
  String get detailImportExportExportPoint3 =>
      '记账和纪念日导出为 CSV，备忘录和完整健身数据导出为 JSON；各业务生成独立文件，通过系统面板保存或分享。';

  @override
  String get detailExportAction => '匯出';

  @override
  String exchangeRateCurrentLedger(Object name) {
    return '目前帳本：$name';
  }

  @override
  String get exchangeRateInfoTitle => '關於帳本幣種';

  @override
  String get exchangeRateInfoMessage =>
      '帳本幣種是目前帳本的本位幣：帳本內的外幣交易會按匯率折算成帳本幣種，在統計頁和資產總覽中統一彙總比較。每個帳本各有自己的帳本幣種，可隨時切換；切換後將按最新匯率重算本帳本全部交易的折算值。\n\n匯率預設從公開資料來源每日自動拉取，也支援你點擊下方列表中的「編輯」為任意幣種手動設定匯率——手動匯率會覆蓋自動資料並立即生效。';

  @override
  String get rateEditLabel => '編輯';

  @override
  String get rateInvalidInput => '請輸入有效的匯率值（大於 0 的數字）';

  @override
  String get currencyManageTitle => '管理展示幣種';

  @override
  String get currencyManageEntry => '幣種管理';

  @override
  String currencyManageCount(Object count) {
    return '已選 $count 個幣種';
  }

  @override
  String get currencyManageBaseLocked => '帳本本位幣，不可隱藏';

  @override
  String get currencyManageHint => '隱藏的幣種不影響已有交易記錄，可隨時在此重新啟用。';

  @override
  String get detailImportExportMigrateTitle => '遷移提示';

  @override
  String get detailImportExportMigrateTip =>
      '匯出後可匯入另一個本或健身空間；複製、轉為本地或轉為雲端可在對應的管理頁面操作。';

  @override
  String get ledgerMetaReadOnlyToast => '協作者無權修改帳本資訊';

  @override
  String get aaStatisticsTitle => '分攤統計';

  @override
  String get aaStatisticsTotalAmount => '分攤總額';

  @override
  String get aaStatisticsPerPerson => '分攤詳情';

  @override
  String get aaStatisticsPaid => '分攤實付';

  @override
  String get aaStatisticsPaidAll => '總付';

  @override
  String get aaStatisticsShare => '應攤';

  @override
  String get aaStatisticsNet => '差額';

  @override
  String get aaStatisticsNetReceive => '應收';

  @override
  String get aaStatisticsNetPay => '應付';

  @override
  String get aaStatisticsTransferPlan => '轉帳方案';

  @override
  String get aaStatisticsTransferSeparator => '付給';

  @override
  String get aaStatisticsNoTransfers => '已結清，無需轉帳';

  @override
  String get aaStatisticsExcluded => '不分攤';

  @override
  String aaStatisticsParticipantCount(int count) {
    return '分攤人數 $count 人';
  }

  @override
  String get aaStatisticsExcludedEmpty => '暫無不分攤的交易';

  @override
  String get aaStatisticsViewDetails => '查看詳情';

  @override
  String get aaStatisticsBillSummary => '帳單匯總';

  @override
  String get aaStatisticsNetReceiveAmount => '應收金額';

  @override
  String get aaStatisticsNetPayAmount => '應付金額';

  @override
  String get aaStatisticsSettled => '已結清';

  @override
  String get aaStatisticsModePerPerson => '人均分攤';

  @override
  String get aaStatisticsModeCustom => '指定金額';

  @override
  String get aaStatisticsSplitDetail => '分攤明細';

  @override
  String get aaStatisticsPayerPrefix => '付款';

  @override
  String get aaStatisticsMemberTxEmpty => '暫無該成員的帳單';

  @override
  String get aaEditTitle => '編輯分攤';

  @override
  String get aaEditSplitButton => '編輯分攤';

  @override
  String get aaPayer => '支出人';

  @override
  String get aaSplitMode => '分攤方式';

  @override
  String get aaParticipants => '參與人';

  @override
  String get aaModePerPerson => '人均分攤';

  @override
  String get aaModeCustom => '指定分攤';

  @override
  String get aaModeNoSplit => '不分攤';

  @override
  String get aaParticipantsAll => '全部成員';

  @override
  String get aaParticipantsUnit => '人';

  @override
  String get aaVirtualUserNameHint => '輸入暱稱';

  @override
  String aaVirtualUserDeleteConfirm(String name) {
    return '確定刪除虛擬用戶「$name」嗎？';
  }

  @override
  String get aaVirtualUserInUse => '該虛擬用戶名下有帳，不可刪除';

  @override
  String aaVirtualUserDefaultName(int index) {
    return '虛擬用戶$index';
  }

  @override
  String get aaUnknownUser => '未知';

  @override
  String get ledgerAaStatisticsEntry => '分攤統計';

  @override
  String get aaNoParticipants => '請先添加參與人';

  @override
  String get aaSplitAmountIncomplete => '請填寫全部參與人的金額';

  @override
  String get restoreStep2Title => '備份內容';

  @override
  String get restoreApply => '立即恢復';

  @override
  String get restoreApplying => '正在套用…';

  @override
  String get restoreDone => '還原完成';

  @override
  String get restoreOpenFailed => '無法開啟備份：檔案已損壞或不是備份檔案';

  @override
  String get restoreApplyFailed => '恢復失敗，未做任何更改（已整體回滾）';

  @override
  String get restoreCloudForkHint => '這是雲端帳本，但不是當前帳號，將恢復為本地副本';

  @override
  String get restoreFileNotFound => '備份檔案不存在';

  @override
  String get restoreSectionLocal => '本地帳本';

  @override
  String get restoreSectionCloud => '雲端帳本';

  @override
  String restoreMemberCount(int count) {
    return '$count 位成員';
  }

  @override
  String restoreConflictWarning(int count) {
    return '有 $count 個未解決衝突（依備份時狀態還原）';
  }

  @override
  String get restoreSchemaUnsupported => '備份結構版本不受支援，請選擇目前版本建立的備份';

  @override
  String get authWelcomeBack => '歡迎回來';

  @override
  String get authWelcomeSubtitle => '登入你的芝麻記帳號';

  @override
  String get authPhone => '手機號碼';

  @override
  String get authPhoneHint => '請輸入手機號碼';

  @override
  String get authPasswordHint => '請輸入密碼';

  @override
  String get authRegisterPasswordHint => '設定登入密碼';

  @override
  String get authConfirmPasswordHint => '再次輸入密碼';

  @override
  String get authPasswordShow => '顯示';

  @override
  String get authPasswordHide => '隱藏';

  @override
  String get authRegionSheetTitle => '選擇區號';

  @override
  String get authRegionCancel => '取消';

  @override
  String get authNoAccount => '還沒有帳號？立即註冊';

  @override
  String get authSessionExpiredToast => '登入已失效，請重新登入';

  @override
  String get authSessionExpiredTitle => '登入已失效';

  @override
  String get authSessionExpiredLeaveMessage => '不登入帳號將使用本機模式，之前雲端資料將無法檢視與使用';

  @override
  String get authSessionExpiredAcknowledge => '知道了';

  @override
  String get authSessionExpiredRelogin => '重新登入';

  @override
  String get authInvalidPhone => '請輸入有效的手機號碼';

  @override
  String get authInvalidPassword => '請輸入密碼';

  @override
  String get authPasswordMismatch => '兩次輸入的密碼不一致';

  @override
  String get authErrorPhoneAlreadyRegistered => '該手機號碼已註冊';

  @override
  String get authErrorServer => '服務暫時不可用，請稍後重試';

  @override
  String get authErrorOther => '操作失敗，請稍後重試';

  @override
  String get authConfirmPassword => '確認密碼';

  @override
  String get authAlreadyHaveAccount => '已有帳號？立即登入';

  @override
  String get authRegister => '註冊';

  @override
  String get mineLocalName => '單機芝麻仔';

  @override
  String get mineLocalSubtitle => '本地使用 · 未登入';

  @override
  String get mineLoginRegister => '登入 / 註冊';

  @override
  String get mineLoginValue => '登入後可使用雲端帳本與共享功能';

  @override
  String mineSesameNumber(String number) {
    return '芝麻號 $number';
  }

  @override
  String get profileTitle => '個人資料';

  @override
  String get profileNickname => '暱稱';

  @override
  String get profileSesameNumber => '芝麻號';

  @override
  String get profileGender => '性別';

  @override
  String get profilePhone => '手機號碼';

  @override
  String get profileGenderUnset => '未設定';

  @override
  String get profileGenderMale => '男';

  @override
  String get profileGenderFemale => '女';

  @override
  String get profileChangePassword => '修改密碼';

  @override
  String get profileLogout => '登出';

  @override
  String get profileLogoutHint => '登出帳號會保留這台裝置上的所有本機本子。雲端本子仍儲存在帳號中，重新登入後可同步復原。';

  @override
  String get profileLogoutConfirmTitle => '登出';

  @override
  String get profileLogoutConfirmMessage => '確定要登出目前帳號嗎？存在未儲存或未同步的內容，登出後將遺失。';

  @override
  String get profileBasicInfo => '基本資料';

  @override
  String get profileAccountInfo => '帳號資訊';

  @override
  String get editNameTitle => '編輯暱稱';

  @override
  String get editNameSave => '儲存';

  @override
  String get editNameEmpty => '暱稱不能為空';

  @override
  String get editNameHint => '暱稱無唯一要求，可與其他人重名。支援中文、英文、數字和 Emoji。';

  @override
  String get editNameClear => '清空暱稱';

  @override
  String get editNameSaved => '暱稱已儲存';

  @override
  String get editNameSaveFailed => '儲存失敗，請稍後重試';

  @override
  String get editGenderTitle => '性別';

  @override
  String get editGenderSaved => '性別已儲存';

  @override
  String get editGenderPrivacyHint => '性別僅本人可見，不對共享帳本其他成員顯示。';

  @override
  String get avatarPreviewTitle => '頭像';

  @override
  String get avatarClose => '關閉';

  @override
  String get avatarFromGallery => '從相簿選擇';

  @override
  String get avatarRestoreDefault => '恢復預設頭像';

  @override
  String get avatarUploadFailed => '頭像上傳失敗，請稍後重試';

  @override
  String get avatarRestored => '已恢復預設頭像';

  @override
  String get avatarTooLarge => '圖片過大，請選擇較小的圖片';

  @override
  String get avatarInvalid => '無法識別該圖片，請重新選擇';

  @override
  String get changePasswordTitle => '修改密碼';

  @override
  String get changePasswordCurrent => '目前密碼';

  @override
  String get changePasswordCurrentHint => '輸入目前密碼';

  @override
  String get changePasswordNew => '新密碼';

  @override
  String get changePasswordNewHint => '設定新密碼';

  @override
  String get changePasswordConfirm => '確認新密碼';

  @override
  String get changePasswordConfirmHint => '再次輸入新密碼';

  @override
  String get changePasswordHint => '密碼最多 128 個字元。修改後其他裝置會登出，目前裝置保持登入。';

  @override
  String get changePasswordNewRequired => '請輸入新密碼';

  @override
  String get changePasswordTooLong => '密碼最多 128 個字元';

  @override
  String get changePasswordMismatch => '兩次輸入的新密碼不一致';

  @override
  String get changePasswordCurrentInvalid => '目前密碼錯誤';

  @override
  String get changePasswordSuccess => '密碼已修改';

  @override
  String get changePasswordSubmit => '儲存';

  @override
  String get changePasswordFailed => '修改失敗，請稍後重試';

  @override
  String get daysTools => '工具';

  @override
  String get dayBooksTitle => '紀念日本管理';

  @override
  String get dayBookNew => '添加紀念日本';

  @override
  String get dayBookEdit => '編輯紀念日本';

  @override
  String get dayBookEmpty => '暫無紀念日本';

  @override
  String get dayEventsEmpty => '暫無紀念日';

  @override
  String get dayEventDeleteObject => '紀念日';

  @override
  String get dayNoNext => '支援範圍內暫無下一次日期';

  @override
  String get dayBirthday => '生日';

  @override
  String get dayAnniversary => '紀念日';

  @override
  String get dayCountdown => '倒數日';

  @override
  String get dayStage => '階段記錄';

  @override
  String get dayAdd => '添加紀念日';

  @override
  String get dayEdit => '編輯紀念日';

  @override
  String get dayName => '名稱';

  @override
  String get dayDate => '日期';

  @override
  String get dayBirthDate => '出生日期';

  @override
  String get dayStart => '開始時間';

  @override
  String get dayEnd => '結束時間';

  @override
  String get dayNextDate => '下次時間';

  @override
  String get daySolar => '公曆';

  @override
  String get dayLunar => '農曆';

  @override
  String get dayLeapMonth => '閏月';

  @override
  String get dayRepeat => '循環';

  @override
  String get dayNoRepeat => '不循環';

  @override
  String get dayYearly => '每年';

  @override
  String get dayFixedDate => '具體日期';

  @override
  String get dayIntervalDays => 'X 天倒數';

  @override
  String get dayStatistic => '統計';

  @override
  String get dayAge => '周歲';

  @override
  String get dayYears => '年 / 月 / 日';

  @override
  String get dayDays => '天數';

  @override
  String get dayToday => '今天';

  @override
  String get daySaveFailed => '儲存失敗，請重試';

  @override
  String get dayInvalid => '請檢查名稱、日期與循環設定';

  @override
  String get dayRecordInvalid => '日期資料異常，請重新確認日期';

  @override
  String dayDateOutOfRange(String first, String last) {
    return '計算結果超出支援範圍：$first 至 $last';
  }

  @override
  String get dayTargetUnavailable => '所屬紀念日本已無法使用，請保留輸入後重試';

  @override
  String get dayDifference => '日期間隔';

  @override
  String get dayOffset => '日期推算';

  @override
  String get dayHolidays => '節日';

  @override
  String get dayLocal => '本地紀念日本';

  @override
  String get dayCloud => '雲端紀念日本';

  @override
  String get dayBookPending => '待同步';

  @override
  String get dayBookStale => '同步身分失效';

  @override
  String get dayDay => '日';

  @override
  String get dayCalculate => '計算';

  @override
  String dayRemaining(int count) {
    return '還有$count天';
  }

  @override
  String dayElapsed(int count) {
    return '已過$count天';
  }

  @override
  String dayAgeValue(int count) {
    return '$count周歲';
  }

  @override
  String dayDeleteBook(String name, int count) {
    return '確定刪除紀念日本「$name」及其中的 $count 條紀念日嗎？';
  }

  @override
  String get dayCloudDeleteHint => '刪除將同步到其他裝置';

  @override
  String get dayNewYear => '元旦';

  @override
  String get dayLabour => '勞動節';

  @override
  String get dayNational => '國慶節';

  @override
  String get daySpring => '春節';

  @override
  String get dayLantern => '元宵';

  @override
  String get dayDragonBoat => '端午';

  @override
  String get dayQixi => '七夕';

  @override
  String get dayMidAutumn => '中秋';

  @override
  String get dayDoubleNinth => '重陽';

  @override
  String get dayNewYearsEve => '除夕';

  @override
  String get dayQingming => '清明';

  @override
  String get commonPrevious => '上一步';

  @override
  String get dayBackupSection => '紀念日';

  @override
  String get dayCsvImportSummary => '匯入預覽';

  @override
  String get dayDefaultBookName => '預設紀念日';

  @override
  String get dayExportSection => '匯出紀念日';

  @override
  String get exportSelectAtLeastOne => '請至少選擇一項';

  @override
  String get importContentDays => '紀念日';

  @override
  String get importContentLedger => '記帳';

  @override
  String get importContentTitle => '選擇匯入內容';

  @override
  String get ledgerExportSection => '匯出記帳';

  @override
  String daySyncPending(int count) {
    return '待同步 $count 項';
  }

  @override
  String daySyncRejected(int count) {
    return '需修正 $count 項';
  }

  @override
  String daySyncConflicts(int count) {
    return '$count 個同步衝突';
  }

  @override
  String get dayRestorePending => '本地恢復已完成，選中的雲端本正在恢復';

  @override
  String get shareHandedToSystem => '檔案已交給系統分享，請在目標應用程式確認儲存結果';

  @override
  String get startupDatabaseTitle => '無法開啟目前資料';

  @override
  String get startupDatabaseMessage =>
      '目前資料結構與此版本不一致，或資料庫暫時無法讀取。請保留原資料庫檔案，從與此版本相容的備份恢復後重新啟動。應用程式不會自動清空或修改原檔案。';

  @override
  String get dayCachedExportWarning =>
      '此雲端本同步尚未完成或曾發生錯誤，匯出內容可能不是最新。是否繼續匯出此裝置已有內容？';

  @override
  String get dayType => '類型';

  @override
  String get dayUpcomingTitle => '即將到來的紀念日';

  @override
  String dayAnniversaryValue(int count) {
    return '$count週年';
  }

  @override
  String dayDaysValue(int count) {
    return '$count天';
  }

  @override
  String dayRemainingDuration(String duration) {
    return '還有$duration';
  }

  @override
  String dayElapsedDuration(String duration) {
    return '已過$duration';
  }

  @override
  String dayTotalDuration(String duration) {
    return '共$duration';
  }

  @override
  String dayYearsValue(int count) {
    return '$count年';
  }

  @override
  String dayMonthsValue(int count) {
    return '$count個月';
  }

  @override
  String get dayRepeatQuestion => '是否循環';

  @override
  String get dayCalculationResult => '計算結果：';

  @override
  String dayOffsetBefore(int count) {
    return '$count 天前';
  }

  @override
  String dayOffsetAfter(int count) {
    return '$count 天後';
  }

  @override
  String get dayNameHint => '請輸入紀念日名稱';

  @override
  String get dayDaysHint => '請輸入天數';

  @override
  String dayDifferenceFullSpan(int years, int months, int days) {
    return '相差$years年$months個月$days天';
  }

  @override
  String dayDifferenceTotalDays(int days) {
    return '相差$days天';
  }

  @override
  String get memosTab => '備忘錄';

  @override
  String get memoNormal => '普通本';

  @override
  String get memoCredentials => '帳號密碼本';

  @override
  String get memoEditCard => '編輯帳號密碼';

  @override
  String get memoName => '名稱';

  @override
  String get memoEnterName => '請輸入名稱';

  @override
  String get memoDefaultBookName => '預設備忘錄';

  @override
  String get memoCredentialDefaultBookName => '預設帳號密碼本';

  @override
  String get memoBooks => '備忘錄本';

  @override
  String get memoBooksManagement => '備忘錄本管理';

  @override
  String get memoBookType => '備忘錄類型';

  @override
  String get memoCreateBookTitle => '添加本子';

  @override
  String get memoStorageLocal => '本機';

  @override
  String get memoStorageCloud => '雲端';

  @override
  String get memoBookName => '備忘錄名稱';

  @override
  String get memoRename => '重新命名';

  @override
  String get memoNoBooks => '暫無備忘錄本，請先添加一本';

  @override
  String get memoNoEntries => '暫無內容';

  @override
  String get memoUntitled => '未命名筆記';

  @override
  String get memoNewNote => '添加筆記';

  @override
  String get memoNewCard => '添加帳號密碼';

  @override
  String get memoCredentialsTitle => '帳號密碼';

  @override
  String get memoAccount => '帳號';

  @override
  String get memoPassword => '密碼';

  @override
  String memoFieldIndex(int index) {
    return '欄位 $index';
  }

  @override
  String get memoFieldName => '欄位名稱';

  @override
  String get memoFieldValue => '內容';

  @override
  String get memoAddField => '添加欄位';

  @override
  String get memoRemoveField => '刪除欄位';

  @override
  String get memoNewField => '新欄位';

  @override
  String get memoFieldNameRequired => '請先填寫欄位名稱';

  @override
  String get memoCardEmpty => '請填寫名稱或至少一個欄位';

  @override
  String get memoPhone => '手機號碼';

  @override
  String get memoEmail => '電子郵件';

  @override
  String get memoLoadFailed => '載入失敗，請重試';

  @override
  String get memoUnavailable => '本子或帳號已變更，請返回重新開啟';

  @override
  String get unavailableCloudBooksTitle => '已登出帳號的雲端本子';

  @override
  String get unavailableCloudBooksSubtitle => '帳號已登出，不可用';

  @override
  String get unavailableCloudBooksCleanup => '清理舊帳號資料';

  @override
  String get unavailableCloudBooksCleanupTitle => '清理舊帳號資料？';

  @override
  String get unavailableCloudBooksCleanupMessage =>
      '將清除這台裝置上已登出帳號的雲端本子快取、未同步修改與資料快取；帳號雲端資料不受影響，此操作無法復原。';

  @override
  String get unavailableCloudBooksCleanupDone => '已清理舊帳號資料';

  @override
  String get unavailableCloudBooksCleanupFailed => '清理舊帳號資料失敗，請稍後再試';

  @override
  String get memoDownloadRequired => '內容尚未完整下載，請連線補全';

  @override
  String get memoSaveFailed => '儲存失敗，輸入已保留，請重試';

  @override
  String get memoEntryDeleteObject => '備忘';

  @override
  String get credentialDeleteObject => '帳號記錄';

  @override
  String get memoCopy => '複製';

  @override
  String get memoCopied => '已複製';

  @override
  String get memoExport => '匯出';

  @override
  String get memoSelectFormat => '選擇匯出格式';

  @override
  String get memoExportFailed => '文件產生失敗，可重試目前篇章及格式';

  @override
  String get memoExportCancelled => '已取消匯出';

  @override
  String get memoExportReady => '檔案已產生';

  @override
  String get memoLocal => '本地備忘錄';

  @override
  String get memoCloud => '雲端備忘錄';

  @override
  String get memoReorder => '拖動排序';

  @override
  String get memoReorderHint => '長按右側圖示可拖動排序';

  @override
  String get memoReorderFailed => '順序儲存失敗，請重試';

  @override
  String get memoOrderChanged => '卡片已發生變化，請重新整理後再調整';

  @override
  String get memoOrderCapacity => '卡片順序編號已達上限，暫時無法新增，目前草稿已保留';

  @override
  String get memoMore => '載入更多';

  @override
  String get memoConflictCopy => '衝突副本';

  @override
  String memoDeleteBookMessage(int count) {
    return '將刪除本子及其 $count 筆內容';
  }

  @override
  String memoEntryCount(int count) {
    return '$count 筆內容';
  }

  @override
  String get dayExpired => '已過期';

  @override
  String get dayPresent => '至今';

  @override
  String get dayMilestone => '周年';

  @override
  String dayStatisticExample(String value) {
    return '示例：$value';
  }

  @override
  String get memoHomeSyncing => '正在重新整理備忘錄資料';

  @override
  String get memoHomeEmpty => '暫無備忘錄';

  @override
  String get memoSelectBook => '選擇備忘錄';

  @override
  String get memoPullLocalSuccess => '已重新整理本機備忘錄本資料';

  @override
  String get memoPullCloudSuccess => '已同步雲端備忘錄本資料';

  @override
  String get memoPullCloudFailedButLocalOk => '雲端同步失敗，已重新整理本機備忘錄本資料';

  @override
  String get memoPullLocalFailed => '本機備忘錄本重新整理失敗，請稍後重試';

  @override
  String get memoPullCloudFailed => '雲端備忘錄本重新整理失敗，請稍後重試';

  @override
  String get memoExportSection => '匯出備忘錄';

  @override
  String get fitnessTitle => '健身';

  @override
  String get fitnessContinue => '繼續訓練';

  @override
  String get fitnessStart => '開始訓練';

  @override
  String get fitnessFinish => '結束訓練';

  @override
  String get fitnessRestart => '重新開始';

  @override
  String get fitnessNoData => '暫無內容';

  @override
  String get fitnessPlans => '訓練計畫';

  @override
  String get fitnessNewPlan => '添加訓練計畫';

  @override
  String get fitnessTemplates => '訓練範本';

  @override
  String get fitnessNewTemplate => '添加訓練範本';

  @override
  String get fitnessPlanLibrary => '計畫庫';

  @override
  String get fitnessTemplateLibrary => '範本庫';

  @override
  String get fitnessAddToMyTemplate => '添加到我的範本';

  @override
  String get fitnessAddAgain => '再次添加';

  @override
  String fitnessReuseForTemplate(String name) {
    return '重用「$name」';
  }

  @override
  String get fitnessCreateCopies => '添加副本';

  @override
  String get fitnessOfficialSource => '來源：官方訓練內容庫';

  @override
  String get fitnessLibraryAdded => '已添加到目前訓練空間';

  @override
  String get fitnessExercises => '動作庫';

  @override
  String get fitnessAddExercises => '添加動作';

  @override
  String get fitnessReplace => '替換動作';

  @override
  String get fitnessNoExercises => '搜尋或調整篩選尋找動作';

  @override
  String get fitnessName => '名稱';

  @override
  String get fitnessSearch => '搜尋名稱與別名';

  @override
  String get fitnessPlanned => '未開始';

  @override
  String get fitnessActive => '進行中';

  @override
  String get fitnessFinished => '已完成';

  @override
  String get fitnessDate => '安排日期';

  @override
  String get fitnessTime => '時間';

  @override
  String get fitnessVolume => '訓練量';

  @override
  String get fitnessSets => '組數';

  @override
  String get fitnessDuration => '時長（秒）';

  @override
  String get fitnessAddSet => '添加訓練組';

  @override
  String get fitnessKeypadAddSet => '添加訓練組';

  @override
  String get fitnessFillSets => '一鍵改';

  @override
  String get fitnessFillAbove => '向上';

  @override
  String get fitnessFillBelow => '向下';

  @override
  String get fitnessNextInput => '下一項';

  @override
  String get fitnessCopySet => '複製本組';

  @override
  String get fitnessDeleteSet => '刪除本組';

  @override
  String get fitnessRest => '休息計時';

  @override
  String get fitnessRestSeconds => '休息時長（秒）';

  @override
  String get fitnessWarmupRest => '熱身休息（秒）';

  @override
  String get fitnessPause => '暫停';

  @override
  String get fitnessResume => '繼續';

  @override
  String get fitnessSkip => '略過';

  @override
  String get fitnessRestRestart => '重新開始';

  @override
  String get fitnessRestEnd => '結束';

  @override
  String get fitnessRepeatRest => '重複休息';

  @override
  String get fitnessStartTimer => '開始計時';

  @override
  String get fitnessCopy => '複製';

  @override
  String get fitnessMoveUp => '上移';

  @override
  String get fitnessMoveDown => '下移';

  @override
  String get fitnessUpdateTemplate => '更新範本';

  @override
  String get fitnessUpdateTemplateConfirm =>
      '使用本次訓練的動作與組設定更新來源範本？範本名稱和已有訓練紀錄保持不變。';

  @override
  String get fitnessSaveTemplate => '另存範本';

  @override
  String get fitnessCompletedChange => '此動作已有完成組，確認替換或移除？';

  @override
  String get fitnessInvalidSet => '請填寫有效資料後確認此組。';

  @override
  String get fitnessIncompleteSet => '此組資料不完整，修改後請重新確認完成。';

  @override
  String get fitnessInvalidForm => '請檢查名稱、數值與必要的動作。';

  @override
  String get fitnessActiveExists => '已有進行中訓練，請繼續或先結束它。';

  @override
  String get fitnessPaused => '已暫停';

  @override
  String get fitnessStartDate => '開始日期';

  @override
  String get fitnessRestDay => '休息日';

  @override
  String get fitnessPin => '置頂動作';

  @override
  String get fitnessUnpin => '取消置頂';

  @override
  String get fitnessPinned => '置頂';

  @override
  String get fitnessRecent => '最近使用';

  @override
  String get fitnessAll => '全部';

  @override
  String get fitnessBodyPart => '部位';

  @override
  String get fitnessEquipment => '器材';

  @override
  String get fitnessInstructions => '教學步驟';

  @override
  String get fitnessPlay => '播放示範';

  @override
  String get fitnessPauseMedia => '暫停示範';

  @override
  String get fitnessDefaultRest => '預設休息時長';

  @override
  String get fitnessTrainingDays => '訓練天數';

  @override
  String get fitnessShowMore => '載入更多';

  @override
  String get fitnessLoadFailed => '載入失敗，請重試';

  @override
  String get fitnessSaveFailed => '儲存失敗，輸入已保留，請重試。';

  @override
  String get fitnessDetails => '明細';

  @override
  String get fitnessIncomplete => '健身資料尚未完整下載，請同步完成後重試。';

  @override
  String get fitnessReminderPermissionDenied => '系統未允許提醒，不影響訓練記錄。';

  @override
  String get fitnessChest => '胸部';

  @override
  String get fitnessBack => '背部';

  @override
  String get fitnessShoulders => '肩部';

  @override
  String get fitnessBiceps => '肱二頭肌';

  @override
  String get fitnessTriceps => '肱三頭肌';

  @override
  String get fitnessAbs => '腹部';

  @override
  String get fitnessGlutes => '臀部';

  @override
  String get fitnessHamstrings => '腿後肌群';

  @override
  String get fitnessQuadriceps => '股四頭肌';

  @override
  String get fitnessCalves => '小腿';

  @override
  String get fitnessUpperArms => '上臂';

  @override
  String get fitnessLowerArms => '前臂';

  @override
  String get fitnessUpperLegs => '大腿';

  @override
  String get fitnessLowerLegs => '小腿';

  @override
  String get fitnessWaist => '腰腹';

  @override
  String get fitnessCardio => '有氧';

  @override
  String get fitnessBarbell => '槓鈴';

  @override
  String get fitnessDumbbell => '啞鈴';

  @override
  String get fitnessKettlebell => '壺鈴';

  @override
  String get fitnessCable => '滑輪器材';

  @override
  String get fitnessMachine => '固定器材';

  @override
  String get fitnessSledMachine => '腿推器材';

  @override
  String get fitnessBodyWeightEquipment => '自重';

  @override
  String get fitnessWeightedEquipment => '負重器材';

  @override
  String get fitnessLats => '背闊肌';

  @override
  String get fitnessSpine => '豎脊肌';

  @override
  String get fitnessUpperBack => '上背部';

  @override
  String get fitnessLowerBack => '下背部';

  @override
  String get fitnessRearDeltoids => '三角肌後束';

  @override
  String get fitnessRhomboids => '菱形肌';

  @override
  String get fitnessTraps => '斜方肌';

  @override
  String get fitnessHipFlexors => '髖屈肌群';

  @override
  String get fitnessCore => '核心';

  @override
  String get fitnessFeet => '足部';

  @override
  String get fitnessAnkles => '踝部';

  @override
  String get fitnessConflicts => '同步衝突';

  @override
  String get fitnessRestCompletedTitle => '休息結束';

  @override
  String get fitnessRestCompletedBody => '本次休息已結束，可以繼續訓練或結束本次訓練。';

  @override
  String get fitnessUnknownPart => '未知部位';

  @override
  String get fitnessBodyFront => '正面';

  @override
  String get fitnessBodyBack => '背面';

  @override
  String get fitnessNeck => '頸部';

  @override
  String get fitnessAdductors => '內收肌';

  @override
  String get fitnessAbductors => '外展肌';

  @override
  String get fitnessSerratus => '前鋸肌';

  @override
  String get fitnessLevatorScapulae => '肩胛提肌';

  @override
  String get fitnessBand => '彈力帶';

  @override
  String get fitnessResistanceBand => '阻力帶';

  @override
  String get fitnessAssistedEquipment => '輔助器械';

  @override
  String get fitnessBosu => '半球平衡球';

  @override
  String get fitnessElliptical => '橢圓機';

  @override
  String get fitnessEzBar => '曲桿杠鈴';

  @override
  String get fitnessHammer => '錘子';

  @override
  String get fitnessMedicineBall => '藥球';

  @override
  String get fitnessOlympicBarbell => '奧林匹克杠鈴';

  @override
  String get fitnessRoller => '泡沫軸';

  @override
  String get fitnessRope => '繩索';

  @override
  String get fitnessSkiErg => '滑雪訓練機';

  @override
  String get fitnessSmithMachine => '史密斯機';

  @override
  String get fitnessStabilityBall => '健身球';

  @override
  String get fitnessStationaryBike => '健身單車';

  @override
  String get fitnessStepmill => '登階機';

  @override
  String get fitnessTire => '輪胎';

  @override
  String get fitnessTrapBar => '六角杠鈴';

  @override
  String get fitnessUpperBodyErgometer => '上肢功率車';

  @override
  String get fitnessAbWheel => '健腹輪';

  @override
  String get fitnessAnkleStabilizers => '踝關節穩定肌';

  @override
  String get fitnessBrachialis => '肱肌';

  @override
  String get fitnessGripMuscles => '握力肌群';

  @override
  String get fitnessGroin => '腹股溝';

  @override
  String get fitnessHands => '手部';

  @override
  String get fitnessLowerAbs => '下腹部';

  @override
  String get fitnessObliques => '腹斜肌';

  @override
  String get fitnessRotatorCuff => '肩袖肌群';

  @override
  String get fitnessShins => '脛前肌群';

  @override
  String get fitnessSoleus => '比目魚肌';

  @override
  String get fitnessSternocleidomastoid => '胸鎖乳突肌';

  @override
  String get fitnessUpperChest => '上胸部';

  @override
  String get fitnessWristExtensors => '伸腕肌群';

  @override
  String get fitnessWristFlexors => '屈腕肌群';

  @override
  String get fitnessWrists => '手腕';

  @override
  String fitnessExerciseCount(int count) {
    return '$count 個動作';
  }

  @override
  String get fitnessBodyChestRegions => '上胸\n中下胸';

  @override
  String get fitnessBodyFrontShoulderRegions => '前束\n中束';

  @override
  String get fitnessBodyBackShoulderRegions => '中束\n後束';

  @override
  String get fitnessTrainingTime => '訓練時間';

  @override
  String get fitnessTrainingDuration => '訓練時長';

  @override
  String get fitnessTrainingBodyParts => '訓練部位';

  @override
  String fitnessDurationHours(String hours) {
    return '$hours小時';
  }

  @override
  String get fitnessClosed => '已關閉';

  @override
  String get fitnessPlanNoStartDate => '未選擇';

  @override
  String get fitnessExerciseDetail => '動作詳情';

  @override
  String get fitnessExerciseHistory => '訓練歷史';

  @override
  String get fitnessNoExerciseHistory => '暫無此動作已勾選完成的訓練組';

  @override
  String get fitnessRestNotRecorded => '-';

  @override
  String get fitnessRestInProgress => '計時尚未結束';

  @override
  String get fitnessPlanSchedule => '週期安排';

  @override
  String get fitnessDeletePlan => '刪除計劃';

  @override
  String get fitnessWorkoutDeleteObject => '訓練';

  @override
  String get fitnessTemplateDeleteObject => '模板';

  @override
  String get fitnessPlanDeleteObject => '計劃';

  @override
  String get fitnessCustomExerciseDeleteObject => '自訂動作';

  @override
  String get fitnessWorkoutDeleteImpact => '已產生的訓練與歷史會保留。';

  @override
  String get fitnessPlanDeleteImpact => '已經產生的全部訓練與休息記錄將保留，包含已完成訓練。';

  @override
  String get fitnessCustomExerciseDeleteImpact => '已有訓練紀錄會保留。';

  @override
  String get syncCenterTitle => '同步處理';

  @override
  String get syncCenterLoadFailed => '无法读取同步状态，请重试';

  @override
  String get syncCenterActionFailed => '操作未完成，数据已保留，请重试';

  @override
  String get syncCenterUseRemote => '采用云端';

  @override
  String get syncCenterKeepLocal => '保留本地';

  @override
  String get syncCenterDecisionConfirm =>
      '确认使用所选版本？云端已删除的内容不会以原身份重新创建，本机内容可以保留为副本。';

  @override
  String get syncCenterConflict => '内容冲突，需要选择版本';

  @override
  String get syncCenterRejected => '上传被拒绝，需要处理';

  @override
  String get syncCenterStale => '同步绑定失效';

  @override
  String get syncCenterDeleting => '等待云端确认删除';

  @override
  String get syncCenterMoving => '转为本机尚未完成';

  @override
  String get syncCenterIncomplete => '尚未完整下载';

  @override
  String get syncCenterDeleted => '已删除';

  @override
  String get syncCenterCompare => '查看两个版本';

  @override
  String get syncCenterLocal => '本地版本';

  @override
  String get syncCenterRemote => '云端版本';

  @override
  String get syncCenterEmpty => '暫無待處理的同步問題';

  @override
  String get syncCenterEdit => '编辑原记录';

  @override
  String get syncCenterProtect => '保留为本机副本';

  @override
  String get syncCenterDownload => '保护内容并重新下载';

  @override
  String syncCenterPending(int count) {
    return '有 $count 项同步操作需要处理';
  }

  @override
  String get syncCenterUploading => '等待上传';

  @override
  String get fitnessPlanSetRest => '設為休息日';

  @override
  String syncCenterDeleteReview(String name, int count) {
    return '确认删除「$name」？云端当前有 $count 条记录，本机对此本尚未同步的修改也将一并删除。';
  }

  @override
  String syncCenterMoveReview(String name, int count) {
    return '继续将「$name」转为本机？云端当前有 $count 条记录，完整副本保存且云端删除确认后才会完成。';
  }

  @override
  String syncCenterDeleteGone(String name) {
    return '云端已没有「$name」，确认结束这次删除？已有保护副本会保留。';
  }

  @override
  String get syncCenterBudget => '内容超过同步大小限制，请缩小内容后重试。';

  @override
  String get dataTransferInfoTitle => '功能说明';

  @override
  String get daySelectBook => '選擇紀念日本';

  @override
  String get fitnessExportSection => '匯出健身';

  @override
  String fitnessRecordCount(Object count) {
    return '共 $count 項數據';
  }

  @override
  String get fitnessDefaultSpaceName => '預設健身空間';

  @override
  String get fitnessSelectSpace => '選擇健身空間';

  @override
  String get fitnessNoSpaces => '暫無健身空間';

  @override
  String get fitnessSpacesManagement => '健身空間管理';

  @override
  String get fitnessCreateSpace => '添加健身空間';

  @override
  String get fitnessSpaceName => '空間名稱';

  @override
  String get fitnessLocalSpaces => '本地健身空間';

  @override
  String get fitnessCloudSpaces => '雲端健身空間';

  @override
  String fitnessDeleteSpaceMessage(Object count) {
    return '刪除此健身空間及其中的 $count 項資料？';
  }

  @override
  String get privateBookDownloadRequired => '請先完成資料同步';

  @override
  String privateBookMoveToCloudMessage(String name) {
    return '「$name」的資料將上傳到雲端，並在各裝置間同步。';
  }

  @override
  String privateBookMoveToLocalMessage(String name) {
    return '「$name」將從雲端刪除，僅保留在這台裝置上，其他裝置將無法再看到它。';
  }

  @override
  String privateBookCopyToLocalMessage(String name) {
    return '將「$name」複製一份到本機，雲端原本保持不變。';
  }

  @override
  String get reminderGlobalTitle => '開啟通知';

  @override
  String get reminderPlatformUnsupported => '目前平台暫不支援提醒通知。';

  @override
  String get reminderDaysTitle => '紀念日提醒';

  @override
  String get reminderDaySame => '當天';

  @override
  String get reminderDayBefore => '前一天';

  @override
  String get reminderThreeDaysBefore => '前三天';

  @override
  String get reminderWeekBefore => '前一週';

  @override
  String get reminderChooseOneDay => '請至少保留一個提醒日期';

  @override
  String get reminderDaysTimeTitle => '提醒時間';

  @override
  String get reminderRestTitle => '健身休息結束提醒';

  @override
  String get reminderSystemSettings => '提醒說明';

  @override
  String get transferCommitting => '正在提交，請稍候';

  @override
  String transferBookTypeMismatch(Object fileType, Object targetType) {
    return '此檔案來自「$fileType」，目前目標是「$targetType」；請返回上一步選擇同類型的備忘錄本。';
  }

  @override
  String get transferDefaultValue => '預設值';

  @override
  String get transferDefaultValueHelp => '此欄位不從檔案讀取時使用此值，留空表示空值。';

  @override
  String get transferIgnoreField => '不讀取此欄位';

  @override
  String get transferDuplicate => '已匯入，將略過';

  @override
  String transferExportProgress(Object count) {
    return '正在產生匯出檔案 · 已產生 $count 個';
  }

  @override
  String get transferFailed => '匯入未完成，請檢查資料或重試。已成功記錄不會重複匯入。';

  @override
  String get transferFitnessHint => '每項包含完整計畫／訓練及其動作和組；匯入偏好會取代目前健身偏好。';

  @override
  String get transferMappingHelp =>
      '自動識別結果均可修改：選擇「不讀取此欄位」時不會從檔案取值，改用下方預設值。* 表示必填。';

  @override
  String get transferMatchingTitle => '動作對應';

  @override
  String get transferPendingSync => '本機匯入已完成，雲端同步由同步佇列繼續處理。';

  @override
  String transferRecord(Object lines, Object title) {
    return '第 $lines 筆 · $title';
  }

  @override
  String get transferRequired => '請選擇欄位';

  @override
  String transferResult(Object failed, Object imported, Object skipped) {
    return '匯入 $imported 筆 · 略過 $skipped 筆 · 失敗 $failed 筆';
  }

  @override
  String get transferSelectAll => '全選有效記錄';

  @override
  String get transferSelectCategory => '請選擇已有分類';

  @override
  String get transferSelectExercise => '請選擇動作';

  @override
  String transferSummary(
    Object duplicates,
    Object errors,
    Object selected,
    Object total,
    Object valid,
  ) {
    return '共 $total 筆 · 有效 $valid · 重複 $duplicates · 錯誤 $errors · 已選 $selected';
  }

  @override
  String transferTarget(Object name) {
    return '目標：$name';
  }

  @override
  String get transferUnnamed => '未命名';

  @override
  String get transferValid => '可以匯入';

  @override
  String transferFieldLabel(String field) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'faccount': '帳號',
      'famount': '金額',
      'fbody': '正文',
      'fcalendar': '曆法',
      'fcategory': '分類',
      'fcategory_icon': '分類圖示',
      'fcompleted': '完成',
      'fcountdown_mode': '倒數方式',
      'fcreated_at': '建立時間',
      'fcurrency': '幣別',
      'fcycle_days': '循環天数',
      'fdate': '日期',
      'fday': '訓練日（從 1 開始）',
      'fdays': '訓練日安排',
      'femail': '信箱',
      'fend_calendar': '結束曆法',
      'fend_date': '結束日期',
      'fend_is_leap_month': '結束閏月',
      'fentity_type': '資料類型',
      'fexercise': '動作',
      'fexercises': '動作与組',
      'fgeneration_state': '計畫執行狀態',
      'fid': '記錄關聯標識',
      'finterval_days': '間隔天数',
      'fis_leap_month': '閏月',
      'fkind': '組類型',
      'fname': '名稱',
      'fnote': '備註',
      'foccurrence_key': '計畫發生標識',
      'fpassword': '密碼',
      'fpending_schedule': '待生效安排',
      'fphone': '電話',
      'fpreferences': '健身偏好',
      'fremark': '備註',
      'frepeat_type': '重複规则',
      'freps': '次數',
      'frest_seconds': '休息秒数',
      'frest_timer': '計時狀態',
      'frun_segments': '執行時段',
      'fscheduled_date': '訓練日期',
      'fset_count': '組数',
      'fsource_kind': '訓練來源',
      'fsource_plan_id': '關聯計畫',
      'fsource_plan_name': '關聯計畫名稱',
      'fsource_template_id': '關聯模板',
      'fstart_calendar': '開始曆法',
      'fstart_date': '開始日期',
      'fstart_is_leap_month': '開始閏月',
      'fstatistic_type': '統計方式',
      'fstatus': '狀態',
      'fsub_category': '子分類',
      'fsub_category_icon': '子分類圖示',
      'ftitle': '標題',
      'ftype': '類型',
      'fupdated_at': '修改時間',
      'fweight': '重量',
      'fsets': '組明細',
      'fslot': '訓練安排',
      'fday_index': '訓練日序號（從 0 開始）',
      'other': '欄位',
    });
    return '$_temp0';
  }

  @override
  String get transferCardFields => '卡片欄位';

  @override
  String get transferCardFieldsHelp =>
      '每列都可作為卡片欄位：關閉開關或清空名稱即不匯入該欄，欄位名稱可改成你習慣的叫法。';

  @override
  String get transferCardFieldName => '欄位名稱';

  @override
  String get transferJsonRoot => '整個 JSON 物件';

  @override
  String get fitnessCustom => '自訂';

  @override
  String get fitnessCustomCreate => '添加自訂動作';

  @override
  String get fitnessCustomEdit => '編輯自訂動作';

  @override
  String get fitnessCustomName => '動作名稱';

  @override
  String get fitnessCustomRequired => '請填寫此必填項';

  @override
  String get fitnessCustomUpload => '上傳圖片';

  @override
  String get fitnessCustomImageTooLarge => '請選擇小於 48 KB 的圖片';

  @override
  String get fitnessCustomLimit => '自訂動作容量已滿，請刪除不用的動作，或將圖片換為圖示。';

  @override
  String commonNameInvalid(int max) {
    return '名稱需包含可見文字，且不超過 $max 個字元';
  }

  @override
  String get appUpdateTitle => '檢查更新';

  @override
  String get appUpdateNotConfigured => '此版本尚未設定更新來源。';

  @override
  String get appUpdateUnsupported => '應用程式內更新僅支援 Android arm64 正式版。';

  @override
  String get appUpdatePermission => '請在系統設定中允許本應用程式安裝更新，然後返回繼續。';

  @override
  String get appUpdateFailed => '更新失敗，請檢查網路及剩餘儲存空間後重試。';

  @override
  String get appUpdateCurrentVersion => '目前版本';

  @override
  String get appUpdateWorking => '正在處理…';

  @override
  String get appUpdateDownloading => '正在下載';

  @override
  String get appUpdateLatest => '目前已是最新版本。';

  @override
  String get appUpdateClose => '關閉';

  @override
  String get appUpdateDownload => '更新';

  @override
  String get appUpdateInstall => '安裝';

  @override
  String get syncCenterPullFailed => '下載的記錄未能套用，請重試同步';

  @override
  String get localBookMigrationTitle => '將本機本子移轉到雲端？';

  @override
  String localBookMigrationMessage(int count) {
    return '記帳、紀念日、備忘錄和健身中共有 $count 個本機本子。是否全部移轉到目前帳號的雲端，並在各裝置間同步？選擇「保留本機」則繼續只儲存在這台裝置上。';
  }

  @override
  String get localBookMigrationConfirm => '移轉到雲端';

  @override
  String get localBookMigrationKeepLocal => '保留本機';

  @override
  String get localBookMigrationFailed => '移轉未完成，本機內容已保留，請重試。';

  @override
  String get localBookMigrationSuccess => '移轉成功';

  @override
  String get reminderExactPermissionTitle => '允許準時提醒';

  @override
  String get memoSelectCredentials => '選擇帳號記錄';

  @override
  String memoSelectedEntries(int count) {
    return '已選擇 $count 筆';
  }

  @override
  String get memoPng => '圖片（PNG）';

  @override
  String get memoPngTooLarge => '內容過長，無法產生單張圖片，請選擇 PDF、Word 或 Markdown。';

  @override
  String get shellMemos => '備忘';

  @override
  String get shellAddMoney => '記一筆';

  @override
  String get shellAddDay => '記日子';

  @override
  String get shellMoneyDetails => '明細';

  @override
  String get shellAddMemo => '寫備忘';

  @override
  String get shellFitnessTraining => '訓練';

  @override
  String get shellMemoNotes => '備忘錄';

  @override
  String get shellFitnessPlans => '計畫';

  @override
  String get shellMoney => '記帳';

  @override
  String get shellDays => '日子';

  @override
  String get shellFitness => '健身';

  @override
  String get shellChooseBook => '切換本子';

  @override
  String get shellChooseSpace => '切換訓練空間';

  @override
  String get welcomeDomainsTitle => '記錄生活的每一面';

  @override
  String get appearanceThemeJournal => '溫暖手帳';

  @override
  String get appearanceThemeClassicDescription => '品牌藍與柔和圓角';

  @override
  String get appearanceThemeMinimal => '極簡清單';

  @override
  String get appearanceThemeClassic => '經典藍';

  @override
  String get appearanceThemeTitle => '外觀與主題';

  @override
  String get appearanceThemeMinimalDescription => '冷白藍灰與清晰邊界';

  @override
  String get appearanceThemeJournalDescription => '米紙森林綠與輕紙感';

  @override
  String get appearanceThemeSaveFailed => '外觀已套用，但偏好儲存失敗，請重試';

  @override
  String get shellAddFitness => '新增';

  @override
  String get shellAddCalendar => '記錄這一天';

  @override
  String get fitnessCalendarPlanned => '計畫';

  @override
  String get fitnessCalendarRest => '休息';

  @override
  String get txEditorContextUnavailable => '帳本或帳號已變更，請返回後重新開啟；本次輸入仍保留';

  @override
  String get appearanceThemeIntro => '選擇喜歡的視覺風格';

  @override
  String get appearanceThemeNote => '風格與顯示模式獨立設定，選擇後立即生效。';

  @override
  String get dayHeroDaysBefore => '天前';

  @override
  String get dayHeroDaysAfter => '天後';

  @override
  String get homeSummaryLoadFailed => '支出彙總讀取失敗';

  @override
  String get homeSummaryCachedFailure => '讀取失敗，顯示上次結果';

  @override
  String get txAmountInvalid => '請輸入大於 0 且最多兩位小數的金額';

  @override
  String get txDivisionByZero => '不能除以 0，請修改金額';

  @override
  String get txExpressionInvalid => '請輸入完整有效的算式';

  @override
  String get categoryConflictCloud => '雲端版本';

  @override
  String get categoryConflictChooseLocal => '採用已提交的本機版本？之後的本機編輯會另外保留，等待繼續同步。';

  @override
  String get recurringTransactionTimeZone => '記帳時區';

  @override
  String get categoryConflictSubmitted => '已提交的本機版本';

  @override
  String get recurringTransactionTimeZoneInvalid => '請選擇有效的 IANA 時區';

  @override
  String get categoryConflictRefreshRequired => '版本資訊尚未就緒，請先重新讀取。';

  @override
  String get recurringTransactionAmountPrecision =>
      '金額須大於 0，最多 28 位整數和 10 位小數。';

  @override
  String get categoryConflictExplanation => '本機版本來自這次上傳，不包含之後的編輯。請選擇此分類要採用的版本。';

  @override
  String get categoryConflictRestoreTitle => '還原雲端已刪除分類';

  @override
  String get recurringTransactionTimeZoneLocked =>
      '已產生過交易，無法更改時區；如需調整，請新增週期規則。';

  @override
  String get categoryConflictRetry => '重試確認';

  @override
  String get recurringTransactionDayOfWeek => '每週星期幾';

  @override
  String get categoryConflictChooseCloud =>
      '採用所示雲端版本？本次衝突的本機提交將不再套用，之後的本機編輯會另外保留。';

  @override
  String get categoryConflictDeleteTitle => '確認刪除分類';

  @override
  String get categoryConflictType => '分類類型';

  @override
  String get categoryConflictUnavailable => '此版本內容暫時無法讀取，請重新讀取。';

  @override
  String get categoryConflictChanged => '分類版本已變更，請重新比較後確認。';

  @override
  String get categoryConflictUseLocal => '採用本機版本';

  @override
  String categoryConflictPosition(String value) {
    return '排序值：$value';
  }

  @override
  String get categoryConflictRestoreMessage =>
      '雲端已刪除此分類。是否按已提交的本機版本還原同一分類？不會建立第二個分類。';

  @override
  String get categoryConflictRestore => '確認還原';

  @override
  String get categoryConflictParentMissing => '父分類尚未下載';

  @override
  String get categoryConflictRefresh => '重新讀取';

  @override
  String get recurringTransactionIntervalInvalid => '間隔須為 1 到 10000 的整數。';

  @override
  String get categoryConflictDeleteMessage => '本機提交是刪除操作。採用後將刪除雲端此分類，請先核對兩個版本。';

  @override
  String get recurringTransactionMonthOfYear => '每年第幾個月';

  @override
  String get recurringTransactionTimeZoneHint => '依此時區的日曆日期產生，各裝置保持一致。';

  @override
  String get categoryConflictPending => '確認結果尚未收到。請重試原確認，暫時不能選擇其他版本。';

  @override
  String get categoryConflictUseCloud => '採用雲端版本';

  @override
  String get reminderDaysDailyTitle => '每日提醒';

  @override
  String get reminderDaysDailyHint => '使用共用提醒時間，固定提醒節點優先，不重複提醒。';

  @override
  String get reminderDaysDailySelect => '選擇紀念日（可多選）';

  @override
  String get reminderDaysDailyChooseOne => '請至少選擇一個生日、紀念日或倒數日。';

  @override
  String get reminderDaysDailyEmpty => '暫無可用於每日提醒的紀念日。';

  @override
  String get reminderDaysDailyLoadFailed => '紀念日載入失敗，請重試。';

  @override
  String get reminderDaysDailyAccountChanged => '帳號已切換，請關閉後重新選擇。';

  @override
  String syncCenterTransactionTitle(String category) {
    return '記帳記錄 · $category';
  }

  @override
  String syncCenterCategoryTitle(String name) {
    return '分類 · $name';
  }

  @override
  String syncCenterBookContext(String name) {
    return '帳本：$name';
  }

  @override
  String get syncCenterUnknownCategory => '無法讀取分類名稱';

  @override
  String syncCenterEntityTitle(String type, String name) {
    return '$type · $name';
  }

  @override
  String get syncCenterTypeLedger => '帳本';

  @override
  String get syncCenterTypeDayBook => '紀念日本';

  @override
  String get syncCenterTypeDayEvent => '紀念日記錄';

  @override
  String get syncCenterTypeMemoBook => '備忘錄本';

  @override
  String get syncCenterTypeMemoEntry => '備忘錄記錄';

  @override
  String get syncCenterTypeFitnessSpace => '健身空間';

  @override
  String get syncCenterTypeFitnessWorkout => '健身記錄';

  @override
  String get syncCenterTypeFitnessPlan => '訓練計畫';

  @override
  String get syncCenterTypeFitnessTemplate => '訓練範本';

  @override
  String get syncCenterTypeMember => '帳本成員';

  @override
  String get syncCenterTypeRecurring => '週期記帳';

  @override
  String get syncCenterTypeExchangeRate => '匯率';

  @override
  String get syncCenterTypeRecord => '記錄';

  @override
  String get syncCenterPendingRecordHint => '內容已儲存在本機，等待上傳到雲端。';

  @override
  String get syncCenterAwaitingReceiptHint => '上傳結果尚未確認，重試會使用原請求繼續同步。本機內容仍保留。';

  @override
  String get syncCenterRecordUnavailable => '原內容已刪除或暫時無法讀取，請重新同步後檢查。';

  @override
  String syncCenterLastFailure(String reason) {
    return '上次同步未完成：$reason';
  }

  @override
  String get categoryTemplateLibraryTitle => '分類範本庫';

  @override
  String get categoryTemplateCreateMode => '新增分類';

  @override
  String get categoryTemplateAppendMode => '加入現有分類';

  @override
  String get categoryTemplateCreateHint => '點擊分類即可選擇，有子分類時自動展開。';

  @override
  String get categoryTemplateChooseTarget => '選擇已有分類';

  @override
  String categoryTemplateAppendConfirm(int count, String name) {
    return '將 $count 個子分類加入「$name」？';
  }

  @override
  String get categoryTemplateRetryHint => '新增尚未完成，請重試本次操作。';

  @override
  String get categoryTemplatePersonalScope => '加入我的分類目錄';

  @override
  String get categoryTemplateScopeChanged => '帳號或帳本已變更，請返回後重新開啟範本庫。';

  @override
  String get categoryTemplateTargetUnavailable => '所屬分類已無法使用，請重新選擇。';

  @override
  String get categoryNameDining => '餐飲';

  @override
  String get categoryNameDiningBreakfast => '早餐';

  @override
  String get categoryNameDiningLunch => '午餐';

  @override
  String get categoryNameDiningDinner => '晚餐';

  @override
  String get categoryNameDiningMeituan => '美團外賣';

  @override
  String get categoryNameDiningEleme => '餓了麼外賣';

  @override
  String get categoryNameDiningJd => '京東外賣';

  @override
  String get categoryNameDiningRestaurant => '餐廳';

  @override
  String get categoryNameDiningFood => '美食';

  @override
  String get categoryNameTransport => '交通';

  @override
  String get categoryNameTransportTransitcard => '交通卡充值';

  @override
  String get categoryNameTransportTaxi => '打車';

  @override
  String get categoryNameTransportParking => '停車費';

  @override
  String get categoryNameTransportFuel => '加油';

  @override
  String get categoryNameShopping => '購物';

  @override
  String get categoryNameShoppingSupermarket => '超市';

  @override
  String get categoryNameShoppingDaily => '日用百貨';

  @override
  String get categoryNameShoppingClothing => '服裝';

  @override
  String get categoryNameShoppingShoes => '鞋子';

  @override
  String get categoryNameShoppingBag => '包包';

  @override
  String get categoryNameEntertainment => '娛樂';

  @override
  String get categoryNameEntertainmentMovie => '電影';

  @override
  String get categoryNameEntertainmentKtv => 'KTV';

  @override
  String get categoryNameEntertainmentAmusement => '遊樂場';

  @override
  String get categoryNameEntertainmentBar => '酒吧';

  @override
  String get categoryNameEntertainmentOther => '其他娛樂';

  @override
  String get categoryNameHome => '居家';

  @override
  String get categoryNameHomeFurniture => '傢俱';

  @override
  String get categoryNameHomeAppliance => '家電';

  @override
  String get categoryNameHomeDecor => '裝飾品';

  @override
  String get categoryNameHomeBedding => '床上用品';

  @override
  String get categoryNameFamily => '家庭';

  @override
  String get categoryNameCommunication => '通訊';

  @override
  String get categoryNameUtilities => '水電';

  @override
  String get categoryNameHousing => '住房';

  @override
  String get categoryNameHousingUtilities => '水電煤';

  @override
  String get categoryNameHousingProperty => '物業費';

  @override
  String get categoryNameHousingRent => '房租';

  @override
  String get categoryNameHousingMortgage => '房貸';

  @override
  String get categoryNameHousingDecoration => '裝修';

  @override
  String get categoryNameHousingBroadband => '寬頻';

  @override
  String get categoryNameMedical => '醫療';

  @override
  String get categoryNameEducation => '教育';

  @override
  String get categoryNameEducationTuition => '學費';

  @override
  String get categoryNameEducationTraining => '培訓費';

  @override
  String get categoryNameEducationBooks => '書籍';

  @override
  String get categoryNameEducationStationery => '文具';

  @override
  String get categoryNameEducationOffice => '辦公用品';

  @override
  String get categoryNameEducationLearning => '學習';

  @override
  String get categoryNamePets => '寵物';

  @override
  String get categoryNamePetsFood => '寵物食品';

  @override
  String get categoryNamePetsSupplies => '寵物用品';

  @override
  String get categoryNamePetsMedical => '寵物醫療';

  @override
  String get categoryNamePetsGrooming => '寵物美容';

  @override
  String get categoryNameSports => '運動';

  @override
  String get categoryNameSportsGym => '健身房';

  @override
  String get categoryNameSportsEquipment => '運動裝備';

  @override
  String get categoryNameSportsCourse => '運動課程';

  @override
  String get categoryNameSportsOutdoor => '戶外活動';

  @override
  String get categoryNameDigital => '數碼';

  @override
  String get categoryNameTravel => '旅行';

  @override
  String get categoryNameAlcoholTobacco => '煙酒';

  @override
  String get categoryNameBabyCare => '母嬰';

  @override
  String get categoryNameBeauty => '美容';

  @override
  String get categoryNameBeautySkincare => '護膚品';

  @override
  String get categoryNameBeautyCosmetics => '化妝品';

  @override
  String get categoryNameBeautySalon => '剪髮';

  @override
  String get categoryNameBeautyNail => '美甲';

  @override
  String get categoryNameRepair => '維修';

  @override
  String get categoryNameSocial => '社交';

  @override
  String get categoryNameLearning => '學習';

  @override
  String get categoryNameCar => '汽車';

  @override
  String get categoryNameCarMaintenance => '汽車保養';

  @override
  String get categoryNameCarRepair => '汽車維修';

  @override
  String get categoryNameCarInsurance => '汽車保險';

  @override
  String get categoryNameCarWash => '洗車';

  @override
  String get categoryNameCarFine => '違章罰款';

  @override
  String get categoryNameTaxi => '打車';

  @override
  String get categoryNameSubway => '地鐵';

  @override
  String get categoryNameDelivery => '外賣';

  @override
  String get categoryNameProperty => '物業';

  @override
  String get categoryNameParking => '停車';

  @override
  String get categoryNameDonation => '捐贈';

  @override
  String get categoryNameGift => '送禮';

  @override
  String get categoryNameTax => '納稅';

  @override
  String get categoryNameBeverage => '飲料';

  @override
  String get categoryNameBeverageMilkTea => '奶茶';

  @override
  String get categoryNameBeverageCoffee => '咖啡';

  @override
  String get categoryNameBeverageJuice => '果汁';

  @override
  String get categoryNameBeverageSoda => '汽水';

  @override
  String get categoryNameBeverageWater => '礦泉水';

  @override
  String get categoryNameClothing => '服裝';

  @override
  String get categoryNameClothingTop => '上衣';

  @override
  String get categoryNameClothingPants => '褲子';

  @override
  String get categoryNameClothingSkirt => '裙子';

  @override
  String get categoryNameClothingShoes => '鞋子';

  @override
  String get categoryNameClothingAccessory => '服飾配件';

  @override
  String get categoryNameSnacks => '零食';

  @override
  String get categoryNameSnacksBiscuit => '餅乾';

  @override
  String get categoryNameSnacksChips => '薯片';

  @override
  String get categoryNameSnacksCandy => '糖果';

  @override
  String get categoryNameSnacksChocolate => '巧克力';

  @override
  String get categoryNameSnacksNuts => '堅果';

  @override
  String get categoryNameRedPacket => '發紅包';

  @override
  String get categoryNameFruit => '水果';

  @override
  String get categoryNameFruitApple => '蘋果';

  @override
  String get categoryNameFruitBanana => '香蕉';

  @override
  String get categoryNameFruitOrange => '橙子';

  @override
  String get categoryNameFruitGrape => '葡萄';

  @override
  String get categoryNameFruitWatermelon => '西瓜';

  @override
  String get categoryNameFruitOther => '其他水果';

  @override
  String get categoryNameGame => '遊戲';

  @override
  String get categoryNameGameRecharge => '遊戲儲值';

  @override
  String get categoryNameGameEquipment => '遊戲裝備';

  @override
  String get categoryNameGameMembership => '遊戲會員';

  @override
  String get categoryNameBook => '書籍';

  @override
  String get categoryNameLover => '愛人';

  @override
  String get categoryNameDecoration => '裝修';

  @override
  String get categoryNameDailyGoods => '日用品';

  @override
  String get categoryNameDailyToiletries => '洗護用品';

  @override
  String get categoryNameDailyPaper => '紙品';

  @override
  String get categoryNameDailyCleaning => '清潔用品';

  @override
  String get categoryNameDailyKitchen => '廚房用品';

  @override
  String get categoryNameLottery => '彩票';

  @override
  String get categoryNameStock => '股票';

  @override
  String get categoryNameSocialSecurity => '社保';

  @override
  String get categoryNameExpress => '快遞';

  @override
  String get categoryNameWork => '工作';

  @override
  String get categoryNameTransfer => '轉帳';

  @override
  String get categoryNameTransferLivingcost => '生活費';

  @override
  String get categoryNameTransferFamily => '家庭';

  @override
  String get categoryNameTransferParents => '父母';

  @override
  String get categoryNameTransferLover => '戀人';

  @override
  String get categoryNameTransferBorrowmoney => '借錢';

  @override
  String get categoryNameOther => '其他';

  @override
  String get categoryNamePastry => '糕點';

  @override
  String get categoryNamePastryCake => '蛋糕';

  @override
  String get categoryNamePastryBread => '麵包';

  @override
  String get categoryNamePastryDessert => '甜點';

  @override
  String get categoryNamePastryBiscuit => '曲奇';

  @override
  String get categoryNameCooking => '做飯食材';

  @override
  String get categoryNameCookingVegetable => '蔬菜';

  @override
  String get categoryNameCookingMeat => '肉類';

  @override
  String get categoryNameCookingSeafood => '水產';

  @override
  String get categoryNameCookingSeasoning => '調料';

  @override
  String get categoryNameCookingGrain => '糧油';

  @override
  String get categoryNameInvestLoss => '投資虧損';

  @override
  String get categoryNameInvestLossStock => '股票虧損';

  @override
  String get categoryNameInvestLossFund => '基金虧損';

  @override
  String get categoryNameInvestLossOther => '其他投資虧損';

  @override
  String get categoryNameHealthProducts => '保健品';

  @override
  String get categoryNameHealthVitamin => '維生素';

  @override
  String get categoryNameHealthFood => '保健食品';

  @override
  String get categoryNameHealthNutrition => '營養品';

  @override
  String get categoryNameSubscription => '訂閱服務';

  @override
  String get categoryNameSubscriptionVideo => '視頻會員';

  @override
  String get categoryNameSubscriptionMusic => '音樂會員';

  @override
  String get categoryNameSubscriptionCloud => '雲端儲存';

  @override
  String get categoryNameSubscriptionOther => '其他訂閱';

  @override
  String get categoryTemplateTargetPrefix => '加入到';

  @override
  String get categoryTemplateChangeTarget => '更換';

  @override
  String categoryTemplateCompactSelectedCount(int count) {
    return '已選 $count 項';
  }

  @override
  String categoryTemplateAddCount(int count) {
    return '新增 $count 項';
  }

  @override
  String get backupCleanupTitle => '管理備份';

  @override
  String get backupCleanupCloudTitle => '管理雲端備份';

  @override
  String get backupCleanupLocal => '本機';

  @override
  String get backupCleanupHint => '先檢查目前備份位置的檔案，再選擇要刪除的項目。目前記錄不會改變，歷史備份不會被還原。';

  @override
  String get backupCleanupCloudScopeHint =>
      '僅列出此雲端設定中的應用程式備份目錄。其他帳號、其他目錄及伺服器輔助記錄，請至對應儲存管理器核對。雲端服務的版本歷史或回收桶需至服務後台另外管理。';

  @override
  String get backupCleanupRetention => '自動保留規則仍為本機最近30份、雲端最近5份。';

  @override
  String get backupCleanupCheckHint =>
      '讀取雲端清單不會下載檔案。點選檢查後僅下載並驗證該檔案；未檢查及無法識別的檔案會保留。';

  @override
  String get backupCleanupNoCurrentHint =>
      '這裡還沒有已驗證的目前備份。可先檢查現有備份或儲存一份新備份；驗證前僅允許清理已確認的歷史檔案。';

  @override
  String get backupCleanupEmpty => '目前備份位置沒有可管理的檔案';

  @override
  String get backupCleanupCheck => '檢查檔案';

  @override
  String get backupCleanupCloudCheckTitle => '檢查這個雲端檔案？';

  @override
  String backupCleanupCloudCheckConfirm(String fileName, String size) {
    return '僅下載「$fileName」（$size）並檢查內容？雲端原檔案不會改變。';
  }

  @override
  String get backupCleanupSizeUnknown => '大小未知';

  @override
  String backupCleanupDeleteSelected(int count) {
    return '刪除所選（$count）';
  }

  @override
  String get backupCleanupDeleteTitle => '刪除所選備份檔案？';

  @override
  String backupCleanupDeleteConfirm(int count) {
    return '確定刪除所選的$count個檔案？應用程式內無法復原，目前記錄及其他檔案不會改變。';
  }

  @override
  String get backupCleanupNoCurrentTitle => '尚無已驗證的目前備份';

  @override
  String get backupCleanupNoCurrentConfirm =>
      '此位置沒有已驗證的目前備份。仍要僅刪除所選的已確認歷史檔案嗎？未檢查及無法識別的檔案會保留。';

  @override
  String get backupCleanupDeleteHistorical => '刪除歷史檔案';

  @override
  String backupCleanupDeleted(int count) {
    return '已刪除$count個檔案';
  }

  @override
  String backupCleanupPartial(int deleted, int failed) {
    return '已確認刪除$deleted個，$failed個未完成或結果待確認，請重新整理核對。';
  }

  @override
  String get backupCleanupUnavailable => '無法讀取備份檔案，請檢查備份位置後再試。';

  @override
  String get backupCleanupBusy => '備份檔案正在使用，請稍後再試。';

  @override
  String get backupCleanupChanged => '帳號、備份位置或檔案已變更，請重新整理後再次選擇。';

  @override
  String get backupCleanupKeepCurrent => '請保留已驗證的目前備份，或僅選擇已確認的歷史檔案。';

  @override
  String get backupCleanupCheckFirst => '請先檢查檔案，再選擇刪除。';

  @override
  String get backupCleanupProtected => '最新已驗證的目前備份 · 保留';

  @override
  String get backupCleanupUnverified => '尚未檢查';

  @override
  String get backupCleanupCurrent => '目前格式，內容驗證通過';

  @override
  String get backupCleanupUnsupported => '歷史結構備份 · 此版本不支援還原';

  @override
  String get backupCleanupAuxiliary => '歷史輔助檔案 · 目前還原入口不支援';

  @override
  String get backupCleanupUnknown => '無法識別 · 保留';

  @override
  String get backupCleanupPending => '正在寫入 · 保留';

  @override
  String get backupCleanupInUse => '正在使用 · 保留';

  @override
  String get backupCleanupReadOnlyHint =>
      '此來源或檔案暫不支援安全刪除。仍可在此檢查備份，刪除請使用對應雲端儲存管理器。';

  @override
  String get recordHistoryUpdated => '已記錄一次編輯';

  @override
  String get recordHistoryDeleted => '刪除記錄';

  @override
  String get recordHistoryCategoryMoved => '調整分類';

  @override
  String get recordHistoryCurrencyChanged => '調整帳本本位幣';

  @override
  String get recordHistoryNoteUpdated => '備註已更新';

  @override
  String get recordHistorySharingUpdated => '分攤已調整';

  @override
  String get recordHistoryContextChanged => '帳號已變更，請重新開啟記錄。';

  @override
  String get fitnessPlanChooseTitle => '選一套訓練安排';

  @override
  String get fitnessPlanDetailTitle => '計畫詳情';

  @override
  String get fitnessPlanAdjustAndUse => '調整後使用';

  @override
  String fitnessPlanCycleCount(int count) {
    return '$count 天一循環';
  }

  @override
  String fitnessPlanDayNumber(int day) {
    return '第 $day 天';
  }

  @override
  String fitnessPlanDaySummary(int exercises, int sets) {
    return '$exercises 個動作 · $sets 組';
  }

  @override
  String get fitnessPlanNoTraining => '不安排訓練';

  @override
  String get fitnessPlanOpenExercises => '點開查看動作';

  @override
  String fitnessPlanSegment(int from, int to, int total) {
    return '第 $from–$to 天 / 共 $total 天';
  }

  @override
  String get fitnessPlanPreviousSegment => '上一段';

  @override
  String get fitnessPlanNextSegment => '下一段';

  @override
  String fitnessPlanSetCount(int count) {
    return '$count 組';
  }

  @override
  String fitnessPlanRepCount(int count) {
    return '$count 次';
  }

  @override
  String get fitnessPlanNewTitle => '新建計畫';

  @override
  String get fitnessPlanEditTitle => '編輯計畫';

  @override
  String get fitnessPlanBasicStep => '基本設定';

  @override
  String get fitnessPlanScheduleStep => '週期編排';

  @override
  String get fitnessPlanConfirmStep => '確認建立';

  @override
  String get fitnessPlanCycleLabel => '循環天數';

  @override
  String get fitnessPlanCycleHint => '包含訓練日和休息日';

  @override
  String get fitnessPlanNameHint => '例如：我的三分化訓練';

  @override
  String get fitnessPlanBasicHint => '接下來，逐天安排訓練';

  @override
  String get fitnessPlanDayTemplateHint => '每一天選擇一個訓練範本';

  @override
  String get fitnessPlanDayRestHint => '為休息日選擇休息';

  @override
  String get fitnessPlanStartHint => '最後確認開始日期和是否啟用';

  @override
  String get fitnessPlanNextSchedule => '下一步：週期編排';

  @override
  String get fitnessPlanNextConfirm => '下一步：確認建立';

  @override
  String get fitnessPlanPreviousStep => '上一步';

  @override
  String get fitnessPlanExitTitle => '退出新建計畫？';

  @override
  String get fitnessPlanExitEditTitle => '退出編輯計畫？';

  @override
  String get fitnessPlanExitMessage => '退出後，本次填寫的內容不會儲存。';

  @override
  String get fitnessPlanContinueEditing => '繼續編輯';

  @override
  String get fitnessPlanExitDiscard => '退出，不儲存';

  @override
  String fitnessPlanAssigned(int filled, int total) {
    return '已安排 $filled/$total 天';
  }

  @override
  String fitnessPlanUnassigned(int count) {
    return '還有 $count 天待安排';
  }

  @override
  String fitnessPlanArrangeDay(int day) {
    return '安排第 $day 天';
  }

  @override
  String get fitnessPlanArrangeOrRest => '安排訓練或休息';

  @override
  String get fitnessPlanClearDay => '清空當天';

  @override
  String fitnessPlanRestRemaining(int count) {
    return '將未安排的 $count 天設為休息';
  }

  @override
  String get fitnessPlanRestConfirmTitle => '將未安排日設為休息？';

  @override
  String fitnessPlanRestConfirmMessage(int count) {
    return '共 $count 天。已安排的訓練和休息日保持不變。';
  }

  @override
  String fitnessPlanShrinkTitle(int count) {
    return '縮短為 $count 天？';
  }

  @override
  String fitnessPlanShrinkMessage(int from, int to, int count, int kept) {
    return '第 $from–$to 天將被移除，其中已有 $count 天安排。前 $kept 天保持原樣。';
  }

  @override
  String get fitnessPlanNameInvalid => '請填寫 1–100 個字的計畫名稱。';

  @override
  String get fitnessPlanNeedTraining => '至少安排 1 天訓練，才能建立訓練計畫。';

  @override
  String fitnessPlanDateFrom(String date) {
    return '第 1 天從 $date 開始';
  }

  @override
  String get fitnessPlanStartChoice => '建立後如何開始';

  @override
  String get fitnessPlanEnableOnDate => '按開始日期啟用計畫';

  @override
  String get fitnessPlanSaveDisabled => '先儲存，暫不啟用';

  @override
  String get fitnessPlanCreateEnabled => '建立並啟用';

  @override
  String get fitnessPlanCreated => '計畫已建立';

  @override
  String fitnessPlanCreatedEnabled(String date) {
    return '將從 $date 起按週期安排訓練';
  }

  @override
  String get fitnessPlanCreatedDisabled => '已儲存到我的計畫，尚未啟用';

  @override
  String get fitnessPlanCompleteCycle => '完整週期安排';

  @override
  String get fitnessPlanDone => '完成，查看我的計畫';

  @override
  String get fitnessPlanPendingChange => '週期編排將在下一週期生效，已產生的訓練保持原樣。';

  @override
  String get fitnessPlanStartLocked => '開始日期已鎖定';

  @override
  String get fitnessPlanUnarranged => '待安排';

  @override
  String get fitnessPlanSelectTemplate => '選擇';

  @override
  String get fitnessPlanCreatedTitle => '建立完成';

  @override
  String get fitnessPlanConfirmSave => '確認儲存';

  @override
  String get fitnessPlanNextConfirmSave => '下一步：確認儲存';

  @override
  String get fitnessPlanEditStartChoice => '計畫啟用狀態';

  @override
  String get memoInsertImage => '插入圖片';

  @override
  String get memoImageLabel => '圖片';

  @override
  String get memoImageUnavailable => '圖片無法顯示';

  @override
  String get memoImageTooLarge => '圖片過大，請選擇較小的圖片';

  @override
  String get memoImageInsertFailed => '插入圖片失敗，請稍後再試';

  @override
  String get memoImageLimitReached => '單篇筆記最多插入 20 張圖片';

  @override
  String get memoMarkdownNoImages => 'Markdown 匯出不包含圖片，正文以 [圖片] 佔位。';

  @override
  String get memoImageActionsTitle => '圖片';

  @override
  String get memoImageSize => '顯示尺寸';

  @override
  String get memoImageSave => '儲存或分享圖片';

  @override
  String get memoImageCut => '剪下圖片';

  @override
  String get memoImageDelete => '刪除圖片';

  @override
  String get memoImagePaste => '貼上圖片';

  @override
  String get memoImageCutHint => '已剪下圖片，移動游標後點擊工具列的貼上圖片。';

  @override
  String get memoImageSaveFailed => '儲存圖片失敗，請稍後再試';

  @override
  String get memoFormatPanelTitle => '格式';

  @override
  String get memoFormatTitle => '標題';

  @override
  String get memoFormatSubtitle => '副標題';

  @override
  String get memoFormatSmallTitle => '小標題';

  @override
  String get memoFormatParagraph => '正文';

  @override
  String get memoOrderedList => '編號清單';

  @override
  String get memoBulletList => '項目符號清單';

  @override
  String get memoCheckList => '待辦清單';

  @override
  String get memoFormatColorTitle => '顏色';

  @override
  String get memoFormatColor => '文字顏色';

  @override
  String get memoFormatHighlight => '螢光標記';

  @override
  String get memoFormatSize => '字級';

  @override
  String get memoFormatSizeDefault => '預設';

  @override
  String get memoFormatClear => '清除格式';

  @override
  String get memoIndentDecrease => '減少縮排';

  @override
  String get memoIndentIncrease => '增加縮排';

  @override
  String get memoFormatLink => '連結';

  @override
  String get memoLinkTitle => '連結位址';

  @override
  String get memoLinkHint => 'https://example.com';

  @override
  String get memoLinkInvalid => '僅支援以 http:// 或 https:// 開頭、不超過 2048 個字元的連結';

  @override
  String get memoLinkRemove => '移除連結';

  @override
  String get memoBold => '粗體';

  @override
  String get memoItalic => '斜體';

  @override
  String get memoUnderline => '底線';

  @override
  String get memoStrikethrough => '刪除線';

  @override
  String get memoInlineCode => '行內程式碼';

  @override
  String get memoQuote => '引用';

  @override
  String get memoCodeBlock => '程式碼區塊';

  @override
  String get memoAlignLeft => '靠左對齊';

  @override
  String get memoAlignCenter => '置中';

  @override
  String get memoAlignRight => '靠右對齊';

  @override
  String get memoAlignJustify => '兩端對齊';

  @override
  String get memoSearch => '尋找';

  @override
  String get memoEdit => '編輯';

  @override
  String get memoDeleteNote => '刪除備忘錄';

  @override
  String get memoInsertChecklist => '待辦事項';

  @override
  String get memoDefaultColor => '預設顏色';

  @override
  String get memoDefaultHighlight => '無螢光標記';

  @override
  String get memoSearchHint => '筆記內容';

  @override
  String get memoSearchPrevious => '上一筆';

  @override
  String get memoSearchNext => '下一筆';
}
