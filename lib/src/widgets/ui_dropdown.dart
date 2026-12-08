import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_scope.dart';
import '../utils/ui_debouncer.dart';
import 'ui_text_field.dart';

typedef UIDropdownItemLabelBuilder<T> = String Function(T item);

typedef UIDropdownFilterBuilder<T> = List<T> Function(
  List<T> items,
  String query,
);

typedef UIDropdownSelectedBuilder<T> = Widget Function(
  BuildContext context,
  T? value,
  String label,
  bool isOpen,
);

typedef UIDropdownItemBuilder<T> = Widget Function(
  BuildContext context,
  T item,
  bool isSelected,
  bool isHighlighted,
  VoidCallback onSelect,
);

typedef UIDropdownMenuBuilder = Widget Function(
  BuildContext context,
  Widget menuContent,
);

class _DropdownArrowIcon extends StatelessWidget {
  const _DropdownArrowIcon({
    required this.isOpen,
    required this.color,
    this.size = 18.0,
  });

  final bool isOpen;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Center(
        child: CustomPaint(
          size: Size(size * 0.55, size * 0.2),
          painter: _DropdownArrowPainter(isOpen: isOpen, color: color),
        ),
      ),
    );
  }
}

class _DropdownArrowPainter extends CustomPainter {
  const _DropdownArrowPainter({required this.isOpen, required this.color});

  final bool isOpen;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    if (isOpen) {
      path
        ..moveTo(0, size.height)
        ..lineTo(size.width * 0.5, 0)
        ..lineTo(size.width, size.height);
    } else {
      path
        ..moveTo(0, 0)
        ..lineTo(size.width * 0.5, size.height)
        ..lineTo(size.width, 0);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _DropdownArrowPainter oldDelegate) {
    return oldDelegate.isOpen != isOpen || oldDelegate.color != color;
  }
}

/// Generic dropdown primitive using [OverlayPortal], [UIScope], and [UIKitTheme]
/// with search filtering, keyboard navigation, and custom row/selection builders.
class UIDropdown<T> extends StatefulWidget {
  const UIDropdown({
    super.key,
    required this.items,
    required this.itemLabel,
    this.value,
    this.onChanged,
    this.hint = 'Select an option',
    this.label,
    this.helperText,
    this.errorText,
    this.preset = const UITextFieldPreset.outlined(),
    this.enabled = true,
    this.searchable = false,
    this.searchHint = 'Search...',
    this.onSearchDebounced,
    this.searchDebounceDuration = const Duration(milliseconds: 250),
    this.emptyText = 'No matching options',
    this.filterItems,
    this.selectedBuilder,
    this.itemBuilder,
    this.menuBuilder,
    this.emptyBuilder,
    this.prefixBuilder,
    this.maxMenuHeight = 260,
    this.overlayGap = 6,
    this.itemExtent = 44,
    this.matchTriggerWidth = true,
    this.menuWidth,
    this.itemEquality,
  });

  final List<T> items;
  final UIDropdownItemLabelBuilder<T> itemLabel;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final String hint;
  final String? label;
  final String? helperText;
  final String? errorText;
  final UITextFieldPreset preset;
  final bool enabled;
  final bool searchable;
  final ValueChanged<String>? onSearchDebounced;
  final Duration searchDebounceDuration;
  final String searchHint;
  final String emptyText;
  final UIDropdownFilterBuilder<T>? filterItems;
  final UIDropdownSelectedBuilder<T>? selectedBuilder;
  final UIDropdownItemBuilder<T>? itemBuilder;
  final UIDropdownMenuBuilder? menuBuilder;
  final WidgetBuilder? emptyBuilder;
  final WidgetBuilder? prefixBuilder;
  final double maxMenuHeight;
  final double overlayGap;
  final double itemExtent;
  final bool matchTriggerWidth;
  final double? menuWidth;
  final bool Function(T a, T b)? itemEquality;

  @override
  State<UIDropdown<T>> createState() => _UIDropdownState<T>();
}

class _UIDropdownState<T> extends State<UIDropdown<T>> {
  final LayerLink _layerLink = LayerLink();
  final OverlayPortalController _overlayController = OverlayPortalController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _triggerFocusNode = FocusNode();
  final FocusNode _searchFocusNode = FocusNode();

  List<T> _filteredItems = const [];
  int _highlightedIndex = -1;
  bool _isOpen = false;
  double _triggerWidth = 0;
  double _triggerHeight = 0;
  Offset _triggerOffset = Offset.zero;

  late final UIDebouncer _searchDebouncer = UIDebouncer(
    duration: widget.searchDebounceDuration,
  );

  @override
  void initState() {
    super.initState();
    _recomputeFilteredItems();
  }

  @override
  void didUpdateWidget(covariant UIDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && _isOpen) {
      _closeMenu();
    }
    if (oldWidget.items != widget.items ||
        oldWidget.filterItems != widget.filterItems) {
      _recomputeFilteredItems();
    }
  }

  @override
  void dispose() {
    if (_overlayController.isShowing) {
      _overlayController.hide();
    }
    _searchDebouncer.dispose();
    _searchController.dispose();
    _triggerFocusNode.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  bool _isSameItem(T? a, T? b) {
    if (a == null || b == null) return a == b;
    if (widget.itemEquality != null) {
      return widget.itemEquality!(a, b);
    }
    return a == b;
  }

  void _recomputeFilteredItems() {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      _filteredItems = List<T>.from(widget.items);
    } else if (widget.filterItems != null) {
      _filteredItems = widget.filterItems!(widget.items, query);
    } else {
      final lower = query.toLowerCase();
      _filteredItems = widget.items
          .where((item) => widget.itemLabel(item).toLowerCase().contains(lower))
          .toList();
    }

    if (_filteredItems.isEmpty) {
      _highlightedIndex = -1;
    } else {
      final selectedIdx = _filteredItems.indexWhere(
        (item) => _isSameItem(item, widget.value),
      );
      _highlightedIndex = selectedIdx >= 0 ? selectedIdx : 0;
    }
  }

  void _syncTriggerMetrics() {
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox != null && renderBox.hasSize) {
      _triggerWidth = renderBox.size.width;
      _triggerHeight = renderBox.size.height;
      _triggerOffset = renderBox.localToGlobal(Offset.zero);
    }
  }

  void _openMenu() {
    if (!widget.enabled || _isOpen) return;
    _syncTriggerMetrics();
    _searchController.clear();
    _recomputeFilteredItems();
    setState(() {
      _isOpen = true;
    });
    _overlayController.show();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isOpen) return;
      if (widget.searchable) {
        _searchFocusNode.requestFocus();
      } else {
        _triggerFocusNode.requestFocus();
      }
    });
  }

  void _closeMenu() {
    if (!_isOpen && !_overlayController.isShowing) return;
    if (_overlayController.isShowing) {
      _overlayController.hide();
    }
    if (mounted) {
      setState(() {
        _isOpen = false;
        _highlightedIndex = -1;
      });
    }
  }

  void _toggleMenu() {
    if (_isOpen) {
      _closeMenu();
    } else {
      _openMenu();
    }
  }

  void _selectItem(T item) {
    widget.onChanged?.call(item);
    _closeMenu();
  }

  void _moveHighlight(int delta) {
    if (_filteredItems.isEmpty) return;
    setState(() {
      if (_highlightedIndex < 0) {
        _highlightedIndex = 0;
      } else {
        _highlightedIndex = (_highlightedIndex + delta) % _filteredItems.length;
        if (_highlightedIndex < 0) {
          _highlightedIndex += _filteredItems.length;
        }
      }
    });
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }

    if (!_isOpen) {
      if (event.logicalKey == LogicalKeyboardKey.enter ||
          event.logicalKey == LogicalKeyboardKey.space ||
          event.logicalKey == LogicalKeyboardKey.arrowDown) {
        _openMenu();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    if (event.logicalKey == LogicalKeyboardKey.escape) {
      _closeMenu();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      _moveHighlight(1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      _moveHighlight(-1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter) {
      if (_highlightedIndex >= 0 && _highlightedIndex < _filteredItems.length) {
        _selectItem(_filteredItems[_highlightedIndex]);
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  Color _disabledBaseColor(UIKitTheme uiTheme) {
    return uiTheme.config.disabledColor ?? const Color(0xFF94A3B8);
  }

  Color _resolveBorderColor(UIKitTheme uiTheme, bool hasError) {
    if (!widget.enabled) {
      return widget.preset.disabledColor ?? _disabledBaseColor(uiTheme);
    }
    if (hasError) {
      return widget.preset.errorColor ?? uiTheme.resolveError(context);
    }
    if (_isOpen) {
      return widget.preset.focusedBorderColor ?? uiTheme.resolveFocus(context);
    }
    return widget.preset.borderColor ?? uiTheme.resolveBorder(context);
  }

  Color _resolveBackgroundColor(UIKitTheme uiTheme) {
    if (!widget.enabled) {
      return widget.preset.disabledColor ??
          _disabledBaseColor(uiTheme).withValues(alpha: 0.14);
    }
    if (widget.preset.fillColor != null) {
      return widget.preset.fillColor!;
    }
    switch (widget.preset.variant) {
      case UITextFieldVariant.filled:
        return uiTheme.resolveBorder(context).withValues(alpha: 0.18);
      case UITextFieldVariant.outlined:
      case UITextFieldVariant.underlined:
      case UITextFieldVariant.minimal:
      case UITextFieldVariant.flowing:
        return uiTheme.resolveSurface(context);
    }
  }

  Decoration _buildTriggerDecoration(UIKitTheme uiTheme, bool hasError) {
    final bgColor = _resolveBackgroundColor(uiTheme);
    final borderColor = _resolveBorderColor(uiTheme, hasError);
    final radiusValue = widget.preset.radius ?? uiTheme.resolveRadius(context);
    final width = _isOpen
        ? widget.preset.focusedBorderWidth
        : widget.preset.borderWidth;

    switch (widget.preset.variant) {
      case UITextFieldVariant.outlined:
        return BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(radiusValue),
          border: width > 0
              ? Border.all(color: borderColor, width: width)
              : null,
        );
      case UITextFieldVariant.filled:
        return BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(radiusValue),
          border: width > 0
              ? Border.all(
                  color: _isOpen
                      ? borderColor
                      : borderColor.withValues(alpha: 0.45),
                  width: width,
                )
              : null,
        );
      case UITextFieldVariant.underlined:
        return BoxDecoration(
          color: bgColor,
          border: width > 0
              ? Border(
                  bottom: BorderSide(color: borderColor, width: width),
                )
              : null,
        );
      case UITextFieldVariant.minimal:
      case UITextFieldVariant.flowing:
        return BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(radiusValue),
        );
    }
  }

  Widget _buildDefaultSelectedContent(
    BuildContext context,
    UIKitTheme uiTheme,
    String displayText,
    bool isPlaceholder,
  ) {
    final textStyle = TextStyle(
      fontSize: uiTheme.isCupertino(context) ? 15 : 14,
      color: !widget.enabled
          ? _disabledBaseColor(uiTheme)
          : isPlaceholder
          ? const Color(0xFF94A3B8)
          : const Color(0xFF0F172A),
    ).merge(isPlaceholder ? widget.preset.hintStyle : widget.preset.textStyle);

    return Text(
      displayText,
      style: textStyle,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildDefaultRow(
    BuildContext context,
    UIKitTheme uiTheme,
    T item,
    bool isSelected,
    bool isHighlighted,
    VoidCallback onSelect,
  ) {
    final primary = uiTheme.resolvePrimary(context);
    final rowBg = isHighlighted
        ? primary.withValues(alpha: 0.10)
        : isSelected
        ? primary.withValues(alpha: 0.06)
        : const Color(0x00000000);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onSelect,
      child: Container(
        height: widget.itemExtent,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(color: rowBg),
        child: Row(
          children: [
            Expanded(
              child: Text(
                widget.itemLabel(item),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected ? primary : const Color(0xFF0F172A),
                ),
              ),
            ),
            if (isSelected)
              Text(
                '✓',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: primary,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverlayMenu(BuildContext overlayContext) {
    final uiTheme = UIScope.of(overlayContext);
    final mediaQuery = MediaQuery.maybeOf(overlayContext);
    final screenHeight = mediaQuery?.size.height ?? 800;

    final effectiveWidth = widget.matchTriggerWidth
        ? (_triggerWidth > 0 ? _triggerWidth : 240.0)
        : (widget.menuWidth ?? (_triggerWidth > 0 ? _triggerWidth : 240.0));

    final searchBarHeight = widget.searchable ? 46.0 : 0.0;
    final listBodyHeight = _filteredItems.isEmpty
        ? 64.0
        : (_filteredItems.length * widget.itemExtent).clamp(
            widget.itemExtent,
            widget.maxMenuHeight,
          );
    final totalMenuHeight = searchBarHeight + listBodyHeight + 8.0;

    final spaceBelow =
        screenHeight - (_triggerOffset.dy + _triggerHeight + widget.overlayGap);
    final spaceAbove = _triggerOffset.dy - widget.overlayGap;
    final flipUpward = spaceBelow < totalMenuHeight && spaceAbove > spaceBelow;

    final followerAnchor = flipUpward
        ? Alignment.bottomLeft
        : Alignment.topLeft;
    final targetAnchor = flipUpward ? Alignment.topLeft : Alignment.bottomLeft;
    final offsetY = flipUpward ? -widget.overlayGap : widget.overlayGap;

    final radiusValue =
        widget.preset.radius ?? uiTheme.resolveRadius(overlayContext);
    final surfaceColor = uiTheme.resolveSurface(overlayContext);
    final borderColor = uiTheme.resolveBorder(overlayContext);

    final listContent = _filteredItems.isEmpty
        ? (widget.emptyBuilder?.call(overlayContext) ??
              SizedBox(
                height: 64,
                child: Center(
                  child: Text(
                    widget.emptyText,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
              ))
        : ConstrainedBox(
            constraints: BoxConstraints(maxHeight: widget.maxMenuHeight),
            child: ListView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              itemCount: _filteredItems.length,
              itemBuilder: (context, index) {
                final item = _filteredItems[index];
                final isSelected = _isSameItem(item, widget.value);
                final isHighlighted = index == _highlightedIndex;
                void onSelect() => _selectItem(item);

                if (widget.itemBuilder != null) {
                  return widget.itemBuilder!(
                    context,
                    item,
                    isSelected,
                    isHighlighted,
                    onSelect,
                  );
                }
                return _buildDefaultRow(
                  context,
                  uiTheme,
                  item,
                  isSelected,
                  isHighlighted,
                  onSelect,
                );
              },
            ),
          );

    final menuShell = Container(
      width: effectiveWidth,
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(radiusValue),
        border: Border.all(color: borderColor, width: 1),
      ),
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.searchable) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: borderColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(
                    radiusValue > 4 ? radiusValue - 2 : 4,
                  ),
                ),
                alignment: Alignment.centerLeft,
                child: EditableText(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF0F172A),
                  ),
                  cursorColor: uiTheme.resolveFocus(overlayContext),
                  backgroundCursorColor: borderColor,
                  selectionColor: uiTheme
                      .resolveFocus(overlayContext)
                      .withValues(alpha: 0.22),
                  onChanged: (query) {
                    setState(() {
                      _recomputeFilteredItems();
                    });
                    if (widget.onSearchDebounced != null) {
                      _searchDebouncer.run(() {
                        if (mounted && _isOpen) {
                          widget.onSearchDebounced?.call(query);
                        }
                      }, overrideDuration: widget.searchDebounceDuration);
                    }
                  },
                ),
              ),
            ),
          ],
          listContent,
        ],
      ),
    );

    final wrappedMenu = widget.menuBuilder != null
        ? widget.menuBuilder!(overlayContext, menuShell)
        : menuShell;

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _closeMenu,
          ),
        ),
        CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          targetAnchor: targetAnchor,
          followerAnchor: followerAnchor,
          offset: Offset(0, offsetY),
          child: Focus(onKeyEvent: _handleKeyEvent, child: wrappedMenu),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final uiTheme = UIScope.of(context);
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;

    final hPad =
        widget.preset.horizontalPadding ?? uiTheme.config.horizontalPadding;
    final vPad =
        widget.preset.verticalPadding ?? uiTheme.config.verticalPadding;

    final hasValue = widget.value != null;
    final displayText = hasValue
        ? widget.itemLabel(widget.value as T)
        : widget.hint;

    final selectedWidget = widget.selectedBuilder != null
        ? widget.selectedBuilder!(context, widget.value, displayText, _isOpen)
        : _buildDefaultSelectedContent(
            context,
            uiTheme,
            displayText,
            !hasValue,
          );

    final prefixWidget = widget.prefixBuilder?.call(context);

    final chevronColor = !widget.enabled
        ? _disabledBaseColor(uiTheme)
        : hasError
        ? uiTheme.resolveError(context)
        : _isOpen
        ? uiTheme.resolveFocus(context)
        : const Color(0xFF475569);

    final triggerBox = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.enabled ? _toggleMenu : null,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
        decoration: _buildTriggerDecoration(uiTheme, hasError),
        child: Row(
          children: [
            if (prefixWidget != null) ...[
              prefixWidget,
              const SizedBox(width: 8),
            ],
            Expanded(child: selectedWidget),
            const SizedBox(width: 8),
            _DropdownArrowIcon(
              isOpen: _isOpen,
              color: chevronColor,
              size: 18.0,
            ),
            const SizedBox(width: 5),
          ],
        ),
      ),
    );

    final anchoredTrigger = CompositedTransformTarget(
      link: _layerLink,
      child: OverlayPortal(
        controller: _overlayController,
        overlayChildBuilder: _buildOverlayMenu,
        child: Focus(
          focusNode: _triggerFocusNode,
          canRequestFocus: widget.enabled,
          onKeyEvent: _handleKeyEvent,
          child: triggerBox,
        ),
      ),
    );

    final supportingWidget = hasError
        ? Text(
            widget.errorText!,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)
                .copyWith(
                  color:
                      widget.preset.errorColor ?? uiTheme.resolveError(context),
                )
                .merge(widget.preset.errorStyle),
          )
        : (widget.helperText != null
              ? Text(
                  widget.helperText!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                )
              : null);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: hasError
                  ? (widget.preset.errorColor ?? uiTheme.resolveError(context))
                  : _isOpen
                  ? uiTheme.resolveFocus(context)
                  : const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 6),
        ],
        anchoredTrigger,
        if (supportingWidget != null) ...[
          const SizedBox(height: 5),
          supportingWidget,
        ],
      ],
    );
  }
}
