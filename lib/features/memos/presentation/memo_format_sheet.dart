import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';

import '../../../core/logging/logger_service.dart';
import '../../../data/models/memo_delta.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/toast.dart';
import '../../../theme/colors.dart';
import '../../../theme/dimens.dart';
import '../../../theme/icons/app_icons.dart';
import '../../../theme/typography.dart';
import 'memo_editor_format.dart';
import 'memo_editor_styles.dart';
import 'widgets/memo_sheet_header.dart';

/// 格式面板占屏幕高度的比例；面板常驻页面底部，高度固定不随内容变化。
const double kMemoFormatPanelHeightFactor = 0.38;

/// 格式面板内容区留白，与页面内其它面板保持一致。
const EdgeInsets _contentPadding = EdgeInsets.fromLTRB(
  AppDimens.p16,
  AppDimens.p8,
  AppDimens.p16,
  AppDimens.p16,
);

/// 格式面板内部视图：主面板与字号、颜色两个二级选择。
enum _MemoFormatView { main, size, color }

/// 页内常驻格式面板：四行固定排版，所有操作直接写回当前选区。
///
/// 面板不推路由、不带遮罩，打开期间正文仍可点击定位；字号与颜色在面板内部
/// 切换子视图，选中态随选区实时刷新。格式能力复用 [memo_editor_format]。
class MemoFormatPanel extends StatefulWidget {
  /// 面板只操作当前编辑器的选区，退出动作交给页面维护的面板状态。
  const MemoFormatPanel({
    super.key,
    required this.controller,
    required this.onClose,
  });

  final QuillController controller;

  /// 关闭整个格式面板的入口（标题行关闭图标）。
  final VoidCallback onClose;

  @override
  State<MemoFormatPanel> createState() => _MemoFormatPanelState();
}

class _MemoFormatPanelState extends State<MemoFormatPanel> {
  /// 当前显示的主面板或二级选择视图。
  _MemoFormatView _view = _MemoFormatView.main;

  /// 回到主格式面板；子视图切换不新增路由、不产生遮罩。
  void _showMain() {
    if (!mounted) return;
    setState(() => _view = _MemoFormatView.main);
  }

  /// 打开字号选择子视图。
  void _showSize() => setState(() => _view = _MemoFormatView.size);

  /// 打开颜色与高亮选择子视图。
  void _showColor() => setState(() => _view = _MemoFormatView.color);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final controller = widget.controller;
    return switch (_view) {
      _MemoFormatView.main => _mainPanel(context, l, controller),
      _MemoFormatView.size => _sizePanel(context, l, controller),
      _MemoFormatView.color => _colorPanel(context, l, controller),
    };
  }

  /// 主面板：标题行放清除格式与关闭，内容为四行格式操作。
  Widget _mainPanel(
    BuildContext context,
    AppLocalizations l,
    QuillController controller,
  ) => Column(
    children: [
      MemoSheetHeader(
        title: l.memoFormatPanelTitle,
        // 清除格式保留在标题行右侧，四行排版仍与参考截图一致。
        actions: [
          MemoSheetHeaderAction(
            icon: AppIcons.clearFormat,
            tooltip: l.memoFormatClear,
            onPressed: () => memoClearFormat(controller),
          ),
        ],
        onClose: widget.onClose,
      ),
      Expanded(
        child: Padding(
          padding: _contentPadding,
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) => LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                // 内容不足时按面板高度均分四行；极端字号或横屏下允许内部滚动。
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _styleRow(context, l, controller),
                      _inlineRow(context, l, controller),
                      _blockRow(context, l, controller),
                      _alignRow(context, l, controller),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );

  /// 二级选择视图的标题行：返回箭头回到主面板，关闭图标退出整个面板。
  Widget _subviewHeader(AppLocalizations l, String title) => MemoSheetHeader(
    title: title,
    actions: [
      MemoSheetHeaderAction(
        icon: AppIcons.back,
        tooltip: l.commonBack,
        onPressed: _showMain,
      ),
    ],
    onClose: widget.onClose,
  );

  /// 字号子视图：默认项加固定字号枚举，当前字号高亮，选择后停留在本视图。
  Widget _sizePanel(
    BuildContext context,
    AppLocalizations l,
    QuillController controller,
  ) => Column(
    children: [
      _subviewHeader(l, l.memoFormatSize),
      Expanded(
        child: Padding(
          padding: _contentPadding,
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final current = memoSelectionStyle(
                controller,
              ).attributes[Attribute.size.key]?.value;
              return SingleChildScrollView(
                child: Wrap(
                  spacing: AppDimens.p8,
                  runSpacing: AppDimens.p8,
                  children: [
                    _FormatChoice(
                      label: l.memoFormatSizeDefault,
                      selected: current == null,
                      onTap: () => controller.formatSelection(
                        Attribute.clone(Attribute.size, null),
                      ),
                    ),
                    for (final size in memoTextSizes)
                      _FormatChoice(
                        label: size,
                        selected: current == size,
                        onTap: () => controller.formatSelection(
                          Attribute.clone(Attribute.size, size),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    ],
  );

  /// 颜色子视图：文字颜色与高亮分组，各自提供默认项与固定色板。
  Widget _colorPanel(
    BuildContext context,
    AppLocalizations l,
    QuillController controller,
  ) => Column(
    children: [
      _subviewHeader(l, l.memoFormatColorTitle),
      Expanded(
        child: Padding(
          padding: _contentPadding,
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) => SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _colorGroup(
                    context,
                    l,
                    controller: controller,
                    attribute: Attribute.color,
                    palette: memoTextColorPalette,
                    label: l.memoFormatColor,
                    defaultLabel: l.memoDefaultColor,
                  ),
                  const SizedBox(height: AppDimens.p16),
                  _colorGroup(
                    context,
                    l,
                    controller: controller,
                    attribute: Attribute.background,
                    palette: memoHighlightPalette,
                    label: l.memoFormatHighlight,
                    defaultLabel: l.memoDefaultHighlight,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );

  /// 单个颜色分组：分组标题、默认项与色板圆点。
  Widget _colorGroup(
    BuildContext context,
    AppLocalizations l, {
    required QuillController controller,
    required Attribute attribute,
    required List<String> palette,
    required String label,
    required String defaultLabel,
  }) {
    final current = memoSelectionStyle(
      controller,
    ).attributes[attribute.key]?.value;
    final selected = current is String ? current.toUpperCase() : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: AppDimens.p32,
          child: Row(
            children: [
              Expanded(child: Text(label, style: AppTextTokens.label(context))),
              TextButton(
                onPressed: () => controller.formatSelection(
                  Attribute.clone(attribute, null),
                ),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, AppDimens.p32),
                  padding: const EdgeInsets.symmetric(horizontal: AppDimens.p8),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: current == null
                      ? AppTokens.buttonPrimary(context)
                      : AppTokens.textSecondary(context),
                ),
                child: Text(defaultLabel),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimens.p8),
        Wrap(
          spacing: AppDimens.p8,
          runSpacing: AppDimens.p8,
          children: [
            for (final hex in palette)
              _PaletteSwatch(
                hex: hex,
                selected: selected == hex.toUpperCase(),
                onTap: () =>
                    controller.formatSelection(Attribute.clone(attribute, hex)),
              ),
          ],
        ),
      ],
    );
  }

  /// 第一行：文字样式四选一，选中项浅色底并与其余段落属性互斥。
  Widget _styleRow(
    BuildContext context,
    AppLocalizations l,
    QuillController controller,
  ) {
    final attributes = memoSelectionStyle(controller).attributes;
    final header = attributes[Attribute.header.key]?.value;
    final body =
        !attributes.containsKey(Attribute.header.key) &&
        !attributes.containsKey(Attribute.list.key) &&
        !attributes.containsKey(Attribute.blockQuote.key) &&
        !attributes.containsKey(Attribute.codeBlock.key);
    final styles = [
      (label: l.memoFormatTitle, level: 1),
      (label: l.memoFormatSubtitle, level: 2),
      (label: l.memoFormatSmallTitle, level: 3),
    ];
    return _row([
      for (final style in styles)
        _FormatChoice(
          label: style.label,
          selected: header == style.level,
          onTap: () => memoSetHeader(controller, style.level),
        ),
      _FormatChoice(
        label: l.memoFormatParagraph,
        selected: body,
        onTap: () => memoApplyParagraphType(controller, null),
      ),
    ]);
  }

  /// 第二行：行内格式开关与链接入口，激活项使用主色。
  Widget _inlineRow(
    BuildContext context,
    AppLocalizations l,
    QuillController controller,
  ) => _row([
    _FormatIconButton(
      icon: AppIcons.bold,
      tooltip: l.memoBold,
      active: memoInlineActive(controller, Attribute.bold),
      onPressed: () => memoToggleInline(controller, Attribute.bold),
    ),
    _FormatIconButton(
      icon: AppIcons.italic,
      tooltip: l.memoItalic,
      active: memoInlineActive(controller, Attribute.italic),
      onPressed: () => memoToggleInline(controller, Attribute.italic),
    ),
    _FormatIconButton(
      icon: AppIcons.underline,
      tooltip: l.memoUnderline,
      active: memoInlineActive(controller, Attribute.underline),
      onPressed: () => memoToggleInline(controller, Attribute.underline),
    ),
    _FormatIconButton(
      icon: AppIcons.strikethrough,
      tooltip: l.memoStrikethrough,
      active: memoInlineActive(controller, Attribute.strikeThrough),
      onPressed: () => memoToggleInline(controller, Attribute.strikeThrough),
    ),
    _FormatIconButton(
      icon: AppIcons.inlineCode,
      tooltip: l.memoInlineCode,
      active: memoInlineActive(controller, Attribute.inlineCode),
      onPressed: () => memoToggleInline(controller, Attribute.inlineCode),
    ),
    _FormatIconButton(
      icon: AppIcons.link,
      tooltip: l.memoFormatLink,
      active: memoInlineActive(controller, Attribute.link),
      // 折叠选区没有可加链接的文本，链接入口不可用。
      onPressed: controller.selection.isCollapsed
          ? null
          : () => _editLink(context, controller),
    ),
  ]);

  /// 第三行：列表、引用与缩进入口；列表与引用同文字样式互斥。
  Widget _blockRow(
    BuildContext context,
    AppLocalizations l,
    QuillController controller,
  ) {
    final attributes = memoSelectionStyle(controller).attributes;
    final list = attributes[Attribute.list.key]?.value;
    final quote = attributes.containsKey(Attribute.blockQuote.key);
    return _row([
      _FormatIconButton(
        icon: AppIcons.bulletList,
        tooltip: l.memoBulletList,
        active: list == 'bullet',
        onPressed: () => memoSetList(controller, 'bullet'),
      ),
      _FormatIconButton(
        icon: AppIcons.orderedList,
        tooltip: l.memoOrderedList,
        active: list == 'ordered',
        onPressed: () => memoSetList(controller, 'ordered'),
      ),
      _FormatIconButton(
        icon: AppIcons.checklist,
        tooltip: l.memoCheckList,
        active: list == 'checked' || list == 'unchecked',
        onPressed: () => memoSetList(controller, 'unchecked'),
      ),
      _FormatIconButton(
        icon: AppIcons.quote,
        tooltip: l.memoQuote,
        active: quote,
        onPressed: () =>
            memoToggleParagraphBlock(controller, Attribute.blockQuote),
      ),
      _FormatIconButton(
        icon: AppIcons.indentDecrease,
        tooltip: l.memoIndentDecrease,
        onPressed: () => memoIndent(controller, -1),
      ),
      _FormatIconButton(
        icon: AppIcons.indentIncrease,
        tooltip: l.memoIndentIncrease,
        onPressed: () => memoIndent(controller, 1),
      ),
    ]);
  }

  /// 第四行：四种对齐、字号与颜色/高亮入口，均分排列。
  Widget _alignRow(
    BuildContext context,
    AppLocalizations l,
    QuillController controller,
  ) {
    final align = memoCurrentAlign(controller);
    return _row([
      _FormatIconButton(
        icon: AppIcons.alignLeft,
        tooltip: l.memoAlignLeft,
        active: align == 'left',
        onPressed: () => memoSetAlign(controller, 'left'),
      ),
      _FormatIconButton(
        icon: AppIcons.alignCenter,
        tooltip: l.memoAlignCenter,
        active: align == 'center',
        onPressed: () => memoSetAlign(controller, 'center'),
      ),
      _FormatIconButton(
        icon: AppIcons.alignRight,
        tooltip: l.memoAlignRight,
        active: align == 'right',
        onPressed: () => memoSetAlign(controller, 'right'),
      ),
      _FormatIconButton(
        icon: AppIcons.alignJustify,
        tooltip: l.memoAlignJustify,
        active: align == 'justify',
        onPressed: () => memoSetAlign(controller, 'justify'),
      ),
      _FormatSizeEntry(
        controller: controller,
        tooltip: l.memoFormatSize,
        onTap: _showSize,
      ),
      _FormatColorEntry(
        controller: controller,
        tooltip: l.memoFormatColor,
        onTap: _showColor,
      ),
    ]);
  }

  /// 一行四到六个等分格，格内内容居中，行高固定为格式控件尺寸。
  Widget _row(List<Widget> children) => SizedBox(
    height: AppDimens.memoFormatControlSize,
    child: Row(
      children: [
        for (final child in children) Expanded(child: Center(child: child)),
      ],
    ),
  );
}

/// 格式面板的方形操作底：固定 44 热区、次级底色，激活时换浅色底。
class _FormatSurface extends StatelessWidget {
  const _FormatSurface({
    required this.child,
    required this.tooltip,
    this.active = false,
    this.filled = true,
    this.onPressed,
  });

  final Widget child;
  final String tooltip;
  final bool active;

  /// 圆形入口不铺方形底色，可直接放在行内。
  final bool filled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final background = !filled
        ? Colors.transparent
        : !enabled
        ? Colors.transparent
        : active
        ? AppTokens.surfaceSelected(context)
        : AppTokens.surfaceSecondary(context);
    return Semantics(
      button: true,
      selected: active,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: SizedBox.square(
          dimension: AppDimens.memoFormatControlSize,
          child: Material(
            color: background,
            borderRadius: BorderRadius.circular(AppDimens.radius12),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// 行内/块级格式图标入口，禁用时图标变浅。
class _FormatIconButton extends StatelessWidget {
  const _FormatIconButton({
    required this.icon,
    required this.tooltip,
    this.active = false,
    this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final bool active;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return _FormatSurface(
      tooltip: tooltip,
      active: active && enabled,
      onPressed: onPressed,
      child: Icon(
        icon,
        size: AppDimens.icon20,
        color: !enabled
            ? AppTokens.textDisabled(context)
            : active
            ? AppTokens.buttonPrimary(context)
            : AppTokens.iconPrimary(context),
      ),
    );
  }
}

/// 文字样式/字号选项：文字标签配选中浅色底，超宽时等比缩小而不溢出。
class _FormatChoice extends StatelessWidget {
  const _FormatChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Material(
      color: selected ? AppTokens.surfaceSelected(context) : Colors.transparent,
      borderRadius: BorderRadius.circular(AppDimens.radius8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Semantics(
          button: true,
          selected: selected,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.p8,
              vertical: AppDimens.p8,
            ),
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              style: AppTextTokens.title(context).copyWith(
                color: AppTokens.textPrimary(context),
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// 字号入口：显示当前字号，未单独设置时显示字号图标。
class _FormatSizeEntry extends StatelessWidget {
  const _FormatSizeEntry({
    required this.controller,
    required this.tooltip,
    required this.onTap,
  });

  final QuillController controller;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = memoSelectionStyle(
      controller,
    ).attributes[Attribute.size.key]?.value;
    return _FormatSurface(
      tooltip: tooltip,
      onPressed: onTap,
      child: size is String
          ? Text(
              size,
              maxLines: 1,
              style: AppTextTokens.title(
                context,
              ).copyWith(color: AppTokens.textPrimary(context)),
            )
          : Icon(
              AppIcons.format,
              size: AppDimens.icon20,
              color: AppTokens.iconPrimary(context),
            ),
    );
  }
}

/// 颜色入口：圆形色块左半为文字颜色、右半为高亮色，未设置时取中性色。
class _FormatColorEntry extends StatelessWidget {
  const _FormatColorEntry({
    required this.controller,
    required this.tooltip,
    required this.onTap,
  });

  final QuillController controller;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final attributes = memoSelectionStyle(controller).attributes;
    final textColor =
        _paletteColor(attributes[Attribute.color.key]?.value) ??
        AppTokens.textPrimary(context);
    final highlightColor =
        _paletteColor(attributes[Attribute.background.key]?.value) ??
        AppTokens.surfaceSecondary(context);
    return _FormatSurface(
      tooltip: tooltip,
      filled: false,
      onPressed: onTap,
      child: Container(
        width: AppDimens.p32,
        height: AppDimens.p32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppTokens.border(context)),
          // 左右各占一半：左侧为文字颜色，右侧为高亮色。
          gradient: LinearGradient(
            colors: [textColor, highlightColor],
            stops: const [0.5, 0.5],
          ),
        ),
      ),
    );
  }
}

/// 色板圆点：选中时主色描边并显示勾选，颜色深浅决定勾选图标明暗。
class _PaletteSwatch extends StatelessWidget {
  const _PaletteSwatch({
    required this.hex,
    required this.selected,
    required this.onTap,
  });

  final String hex;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = _paletteColor(hex)!;
    return Semantics(
      label: hex.toUpperCase(),
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: AppDimens.p32,
          height: AppDimens.p32,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected
                  ? AppTokens.buttonPrimary(context)
                  : AppTokens.border(context),
              width: selected ? 2 : 1,
            ),
          ),
          child: selected
              ? Icon(
                  AppIcons.check,
                  size: AppDimens.icon16,
                  color: color.computeLuminance() > 0.5
                      ? Colors.black
                      : Colors.white,
                )
              : null,
        ),
      ),
    );
  }
}

/// 解析色板里的六位十六进制值；非色板值返回 null，按未设置处理。
Color? _paletteColor(Object? value) {
  if (value is! String || !RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(value)) {
    return null;
  }
  return Color(0xff000000 | int.parse(value.substring(1), radix: 16));
}

/// 链接只接受 http/https 地址，空地址表示移除已有链接。
Future<void> _editLink(BuildContext context, QuillController controller) async {
  final l = AppLocalizations.of(context);
  final existing = memoSelectionStyle(
    controller,
  ).attributes[Attribute.link.key]?.value;
  final input = TextEditingController(text: existing is String ? existing : '');
  String? error;
  try {
    final value = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) {
          void submit() {
            final text = input.text.trim();
            if (text.isEmpty) {
              Navigator.pop(context, '');
              return;
            }
            if (!isMemoLink(text)) {
              update(() => error = l.memoLinkInvalid);
              return;
            }
            Navigator.pop(context, text);
          }

          return AlertDialog(
            title: Text(l.memoLinkTitle),
            content: SizedBox(
              width: 420,
              child: TextField(
                controller: input,
                autofocus: true,
                keyboardType: TextInputType.url,
                maxLength: memoLinkMaxLength,
                decoration: InputDecoration(
                  hintText: l.memoLinkHint,
                  errorText: error,
                ),
                onSubmitted: (_) => submit(),
              ),
            ),
            actions: [
              if (existing is String && existing.isNotEmpty)
                TextButton(
                  onPressed: () => Navigator.pop(context, ''),
                  child: Text(l.memoLinkRemove),
                ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l.commonCancel),
              ),
              TextButton(onPressed: submit, child: Text(l.commonConfirm)),
            ],
          );
        },
      ),
    );
    if (!context.mounted || value == null) return;
    memoSetLink(controller, value.isEmpty ? null : value);
  } catch (error, stackTrace) {
    logger.error('MemoEditor', '编辑链接失败', safeErrorSummary(error), stackTrace);
    if (context.mounted) showToast(context, l.commonOperationFailed);
  } finally {
    input.dispose();
  }
}
