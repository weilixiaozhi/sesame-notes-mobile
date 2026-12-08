import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sesame_notes/core/logging/logger_service.dart';
import 'package:sesame_notes/data/models/day_book.dart';
import 'package:sesame_notes/data/models/day_event.dart';
import 'package:sesame_notes/features/days/application/day_providers.dart';
import 'package:sesame_notes/features/days/domain/day_date_rules.dart';
import 'package:sesame_notes/features/days/presentation/widgets/day_widgets.dart';
import 'package:sesame_notes/features/days/presentation/widgets/day_hero_backdrop.dart';
import 'package:sesame_notes/features/days/presentation/widgets/day_hero_duration.dart';
import 'package:sesame_notes/l10n/app_localizations.dart';
import 'package:sesame_notes/shared/widgets/app_pull_to_refresh.dart';
import 'package:sesame_notes/shared/widgets/list_section_header.dart';
import 'package:sesame_notes/shared/widgets/skeleton.dart'
    show DetailListSkeleton;
import 'package:sesame_notes/shared/widgets/widgets.dart';
import 'package:sesame_notes/theme/colors.dart';
import 'package:sesame_notes/theme/dimens.dart';
import 'package:sesame_notes/theme/icons/app_icons.dart';
import 'package:sesame_notes/theme/typography.dart';

/// 当前日子本正文：最近事件与按分类排列的完整明细，长按列表行进入批量选择。
class DaysHomePage extends ConsumerStatefulWidget {
  const DaysHomePage({super.key});

  @override
  ConsumerState<DaysHomePage> createState() => _DaysHomePageState();
}

class _DaysHomePageState extends ConsumerState<DaysHomePage> {
  /// 列表多选状态：列表行、底部操作栏与批量删除共用同一控制器。
  final _selection = AppSelectionController();

  /// 页面是否处于业务壳可见状态；隐藏时退出批量选择。
  bool _visible = true;

  /// 当前列表可见记录（有效与异常），批量删除按选中 id 取实体。
  List<DayEvent> _visibleEvents = const [];

  @override
  void initState() {
    super.initState();
    _selection.addListener(_onSelectionChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible == _visible) return;
    _visible = visible;
    if (!visible) _selection.exit();
  }

  @override
  void dispose() {
    _selection
      ..removeListener(_onSelectionChanged)
      ..dispose();
    super.dispose();
  }

  /// 选择状态变化驱动页面重建，列表行与底部操作栏读取同一份状态。
  void _onSelectionChanged() {
    if (mounted) setState(() {});
  }

  /// 底部删除按钮：确认一次后批量删除选中记录，成功退出选择并提示数量。
  Future<void> _confirmDeleteSelected() async {
    final ids = _selection.selectedIds;
    final events = _visibleEvents
        .where((event) => ids.contains(event.id))
        .toList(growable: false);
    if (events.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    try {
      // 删除失败由确认弹窗内联展示，这里只处理确认成功后的页面状态。
      final deleted = await showAppDeleteConfirmation(
        context,
        objectLabel: l10n.dayEventDeleteObject,
        count: events.length,
        onConfirm: () => deleteDayEvents(context, ref, events),
      );
      if (!mounted || !deleted) return;
      _selection.exit();
      showToast(context, l10n.commonDeletedCount(events.length));
    } catch (error, stackTrace) {
      logger.error('DaysHome', '批量删除日子失败', error, stackTrace);
    }
  }

  Widget _empty(BuildContext context) => ScrollableEmpty(
    child: AppEmpty(text: AppLocalizations.of(context).dayEventsEmpty),
  );

  /// 加载、空本及错误状态始终保留本入口，列表单独承担滚动。
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // 切换本子后旧选中项不属于新列表，直接退出选择模式。
    ref.listen(currentDayBookIdProvider, (previous, next) {
      if (previous == next) return;
      _selection.exit();
    });
    final book = ref.watch(currentDayBookProvider);
    final events = book.value == null
        ? const AsyncData<List<DayEvent>>([])
        : ref.watch(dayEventsProvider(book.value!.id));
    final today = ref.watch(dayTodayProvider);
    final display = dayDisplayEntries(
      events.value ?? const <DayEvent>[],
      (definition) => const DayDateRules().nextOccurrence(definition, today),
    );
    DayEvent? recent;
    List<DayEvent> sorted = [];
    var calculationFailed = false;
    try {
      const rules = DayDateRules();
      if (book.value != null) {
        recent = rules.recentEvent(
          display.valid,
          today,
          dayBookId: book.value!.id,
          calculatedNext: display.values,
        );
        sorted = rules.sortEvents(
          display.valid,
          today,
          dayBookId: book.value!.id,
          calculatedNext: display.values,
        );
      }
    } catch (error, stackTrace) {
      logger.error('DaysHome', '计算日子列表失败', error, stackTrace);
      recent = null;
      calculationFailed = true;
    }
    return Scaffold(
      backgroundColor: AppTokens.scaffoldBackground(context),
      body: Column(
        children: [
          Expanded(
            child: AppPullToRefresh(
              key: ValueKey(ref.watch(currentDayBookIdProvider).value),
              refreshingText: l10n.dayHomeSyncing,
              onRefresh: () => refreshDays(
                context,
                ref,
                book: book.value,
                showErrorToast: false,
              ),
              child: calculationFailed
                  ? AppLoadError(
                      scrollable: true,
                      onRetry: () => refreshDays(context, ref),
                    )
                  : book.when(
                      skipLoadingOnReload: true,
                      loading: () => const DetailListSkeleton(),
                      error: (_, _) => AppLoadError(
                        scrollable: true,
                        onRetry: () => refreshDays(context, ref),
                      ),
                      data: (book) => book == null
                          ? _empty(context)
                          : events.when(
                              skipLoadingOnReload: true,
                              loading: () => const DetailListSkeleton(),
                              error: (_, _) => AppLoadError(
                                scrollable: true,
                                onRetry: () =>
                                    ref.invalidate(dayEventsProvider(book.id)),
                              ),
                              data: (_) => _events(
                                context,
                                book,
                                sorted,
                                display.invalid,
                                today,
                                recent,
                              ),
                            ),
                    ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _selection.active
          ? AppSelectionActionBar(
              controller: _selection,
              onDelete: _confirmDeleteSelected,
            )
          : null,
    );
  }

  /// 最近事件沿用领域选取结果与时间口径，卡片只做展示不提供详情跳转。
  Widget _eventHero(BuildContext context, DayEvent? recent, DateOnly today) {
    final l10n = AppLocalizations.of(context);
    final definition = recent?.definition;
    final target = definition == null
        ? null
        : dayDisplayTarget(definition, today);
    final duration = definition == null
        ? l10n.dayEventsEmpty
        : dayDurationLabel(l10n, definition, today, target);
    return CardTheme(
      data: CardTheme.of(
        context,
      ).copyWith(color: AppTokens.dayHeroBackground(context)),
      child: SectionCard(
        key: const Key('days-event-hero'),
        hero: true,
        margin: const EdgeInsets.only(bottom: AppDimens.p20),
        padding: const EdgeInsets.all(AppDimens.p20),
        child: DayHeroBackdrop(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    definition == null
                        ? AppIcons.dayAnniversary
                        : dayCategoryIcon(definition.category),
                    size: AppDimens.icon16,
                  ),
                  const SizedBox(width: AppDimens.p8),
                  Expanded(
                    child: Text(
                      l10n.dayUpcomingTitle,
                      style: AppTextTokens.label(
                        context,
                      ).copyWith(color: AppTokens.dayHeroMuted(context)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.p20),
              Text(
                definition?.name ?? '—',
                style: AppTextTokens.display1(
                  context,
                ).copyWith(color: AppTokens.dayHeroText(context)),
              ),
              const SizedBox(height: AppDimens.p12),
              DayHeroDuration(
                label: duration,
                relativeDays:
                    target != null &&
                        definition?.category != DayCategory.stage &&
                        duration ==
                            dayRelativeDuration(
                              l10n,
                              DayStatisticType.day,
                              today,
                              target,
                            )
                    ? today.daysUntil(target)
                    : null,
              ),
              if (target != null) ...[
                const SizedBox(height: AppDimens.p16),
                Text(
                  target.iso8601,
                  style: AppTextTokens.dateSecondary(
                    context,
                  ).copyWith(color: AppTokens.dayHeroMuted(context)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// 分类头和明细行复用记账布局；列表可见记录同步给选择控制器。
  Widget _events(
    BuildContext context,
    DayBook book,
    List<DayEvent> sorted,
    List<DayEvent> invalid,
    DateOnly today,
    DayEvent? recent,
  ) {
    final l10n = AppLocalizations.of(context);
    // 批量删除、全选与选择栏计数都以当前可见记录为准。
    _visibleEvents = [...sorted, ...invalid];
    _selection.syncAvailable(_visibleEvents.map((event) => event.id));
    if (_visibleEvents.isEmpty) return _empty(context);
    final rows = <WidgetBuilder>[
      (_) => _eventHero(context, recent, today),
      for (final category in dayCategoryOrder) ...[
        if (sorted.any((event) => event.definition.category == category))
          (_) => ListSectionHeader(
            title: dayCategoryLabel(l10n, category),
            horizontalPadding: 0,
          ),
        for (final event in sorted.where(
          (event) => event.definition.category == category,
        ))
          (_) => SectionCard(
            margin: const EdgeInsets.only(bottom: AppDimens.p12),
            padding: EdgeInsets.zero,
            child: DayEventListItem(
              event: event,
              today: today,
              selectionMode: _selection.active,
              selected: _selection.contains(event.id),
              onSelectionChanged: () => _selection.toggle(event.id),
              onTap: () => openDayEvent(context, ref, event),
              // 浏览态长按进入选择模式并选中当前行。
              onLongPress: () => _selection.enter(event.id),
            ),
          ),
      ],
      for (final event in invalid)
        (_) => DayInvalidEventTile(
          event: event,
          selectionMode: _selection.active,
          selected: _selection.contains(event.id),
          onSelectionChanged: () => _selection.toggle(event.id),
          onTap: () => openDayEvent(context, ref, event),
          onLongPress: () => _selection.enter(event.id),
        ),
    ];
    return ListView.builder(
      key: PageStorageKey('days-home-${book.id}'),
      physics: AppPullToRefresh.physics,
      padding: const EdgeInsets.fromLTRB(
        AppDimens.p16,
        AppDimens.p16,
        AppDimens.p16,
        AppDimens.domainBottomClearance,
      ),
      itemCount: rows.length,
      itemBuilder: (context, index) => rows[index](context),
    );
  }
}
