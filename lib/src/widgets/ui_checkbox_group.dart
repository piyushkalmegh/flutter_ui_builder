import 'package:flutter/widgets.dart';

import '../theme/ui_scope.dart';
import '../utils/ui_field_label.dart';
import '../utils/ui_item_adapter.dart';
import 'ui_checkbox.dart';

/// Enum to set layout orientation
enum UICheckboxGroupLayout { vertical, horizontal, wrap }

/// Class to set the style preset
class UICheckboxGroupStylePreset {
  /// Constructor to initialize the values
  const UICheckboxGroupStylePreset({
    this.itemSpacing = 10.0,
    this.runSpacing = 10.0,
    this.labelSpacing = 6.0,
    this.headerSpacing = 10.0,
    this.actionSpacing = 14.0,
    this.groupLabelStyle,
    this.actionTextStyle,
    this.checkboxPreset = const UICheckboxStylePreset(),
  });

  /// Variable initialization
  final double itemSpacing;
  final double runSpacing;
  final double labelSpacing;
  final double headerSpacing;
  final double actionSpacing;
  final TextStyle? groupLabelStyle;
  final TextStyle? actionTextStyle;
  final UICheckboxStylePreset checkboxPreset;
}

/// Multi-option checkbox group using [UIFieldLabel], [UIScope], [UIKitTheme],
/// [UICheckbox], and optional [UIItemAdapter<T, V>] projection between API
/// models, display labels, and server values.
class UICheckboxGroup<T> extends StatelessWidget {
  /// Constructor to initialize the values
  const UICheckboxGroup({
    super.key,
    required this.items,
    required this.values,
    required this.itemLabel,
    required this.onChanged,
    this.groupLabel,
    this.groupLabelBuilder,
    this.itemValue,
    this.itemEnabled,
    this.itemSubtitleBuilder,
    this.layout = UICheckboxGroupLayout.vertical,
    this.preset = const UICheckboxGroupStylePreset(),
    this.showHeader = true,
    this.showMasterCheckbox = true,
    this.masterLabel = 'Select All',
    this.showCountInMasterLabel = true,
    this.showSelectAllAction = true,
    this.showClearAllAction = true,
    this.selectAllText = 'Select All',
    this.clearAllText = 'Clear All',
    this.required = false,
    this.enabled = true,
    this.errorText,
  });

  /// Convenience constructor using a [UIItemAdapter<T, V>] so callers can bind
  /// and emit server values [V] while displaying API models [T].
  static Widget adapted<T, V>({
    Key? key,
    required List<T> items,
    required List<V> selectedValues,
    required UIItemAdapter<T, V> adapter,
    required ValueChanged<List<V>>? onValuesChanged,
    ValueChanged<List<T>>? onItemsChanged,
    String? groupLabel,
    WidgetBuilder? groupLabelBuilder,
    UICheckboxGroupLayout layout = UICheckboxGroupLayout.vertical,
    UICheckboxGroupStylePreset preset = const UICheckboxGroupStylePreset(),
    bool showHeader = true,
    bool showMasterCheckbox = true,
    String masterLabel = 'Select All',
    bool showCountInMasterLabel = true,
    bool showSelectAllAction = true,
    bool showClearAllAction = true,
    String selectAllText = 'Select All',
    String clearAllText = 'Clear All',
    bool required = false,
    bool enabled = true,
    String? errorText,
  }) {
    final selectedValueSet = selectedValues.toSet();
    final matchedItems = <T>[
      for (final item in items)
        if (selectedValueSet.contains(adapter.valueOf(item))) item,
    ];

    return UICheckboxGroup<T>(
      key: key,
      items: items,
      values: matchedItems,
      itemLabel: adapter.labelOf,
      groupLabel: groupLabel,
      groupLabelBuilder: groupLabelBuilder,
      itemValue: adapter.identityOf,
      itemEnabled: adapter.enabledOf,
      itemSubtitleBuilder: adapter.subtitleBuilder,
      layout: layout,
      preset: preset,
      showHeader: showHeader,
      showMasterCheckbox: showMasterCheckbox,
      masterLabel: masterLabel,
      showCountInMasterLabel: showCountInMasterLabel,
      showSelectAllAction: showSelectAllAction,
      showClearAllAction: showClearAllAction,
      selectAllText: selectAllText,
      clearAllText: clearAllText,
      required: required,
      enabled: enabled,
      errorText: errorText,
      onChanged: onValuesChanged == null && onItemsChanged == null
          ? null
          : (pickedItems) {
              onItemsChanged?.call(pickedItems);
              if (onValuesChanged != null) {
                onValuesChanged(adapter.mapSelectedValues(pickedItems));
              }
            },
    );
  }

  /// Variable initialization
  final List<T> items;
  final List<T> values;
  final String Function(T item) itemLabel;
  final ValueChanged<List<T>>? onChanged;
  final String? groupLabel;
  final WidgetBuilder? groupLabelBuilder;
  final Object? Function(T item)? itemValue;
  final bool Function(T item)? itemEnabled;
  final Widget Function(BuildContext context, T item)? itemSubtitleBuilder;
  final UICheckboxGroupLayout layout;
  final UICheckboxGroupStylePreset preset;
  final bool showHeader;
  final bool showMasterCheckbox;
  final String masterLabel;
  final bool showCountInMasterLabel;
  final bool showSelectAllAction;
  final bool showClearAllAction;
  final String selectAllText;
  final String clearAllText;
  final bool required;
  final bool enabled;
  final String? errorText;

  Object? _identityOf(T item) => itemValue != null ? itemValue!(item) : item;

  bool _isSelected(T item, Set<Object?> selectedIds) {
    return selectedIds.contains(_identityOf(item));
  }

  List<T> _selectableItems() {
    if (!enabled || onChanged == null) return const [];
    if (itemEnabled == null) return items;
    return [
      for (final item in items)
        if (itemEnabled!(item)) item,
    ];
  }

  void _emitOrderedSelection(Set<Object?> nextIds) {
    if (!enabled || onChanged == null) return;
    final ordered = <T>[
      for (final item in items)
        if (nextIds.contains(_identityOf(item))) item,
    ];
    onChanged!(ordered);
  }

  void _selectAll(Set<Object?> currentIds) {
    final selectable = _selectableItems();
    if (selectable.isEmpty) return;
    final nextIds = Set<Object?>.from(currentIds);
    for (final item in selectable) {
      nextIds.add(_identityOf(item));
    }
    _emitOrderedSelection(nextIds);
  }

  void _clearAll(Set<Object?> currentIds) {
    final selectable = _selectableItems();
    if (selectable.isEmpty) return;
    final nextIds = Set<Object?>.from(currentIds);
    for (final item in selectable) {
      nextIds.remove(_identityOf(item));
    }
    _emitOrderedSelection(nextIds);
  }

  void _handleMasterChanged(bool? next, Set<Object?> currentIds) {
    if (next == true) {
      _selectAll(currentIds);
    } else {
      _clearAll(currentIds);
    }
  }

  void _handleItemChanged(T item, bool? checked, Set<Object?> currentIds) {
    if (!enabled || onChanged == null) return;
    if (itemEnabled != null && !itemEnabled!(item)) return;

    final nextIds = Set<Object?>.from(currentIds);
    final id = _identityOf(item);
    if (checked == true) {
      nextIds.add(id);
    } else {
      nextIds.remove(id);
    }
    _emitOrderedSelection(nextIds);
  }

  @override
  Widget build(BuildContext context) {
    final uiTheme = UIScope.of(context);
    final primary = uiTheme.resolvePrimary(context);
    final disabledColor =
        uiTheme.config.disabledColor ?? const Color(0xFF94A3B8);
    final hasError = errorText != null && errorText!.isNotEmpty;
    final hasGroupLabel =
        (groupLabel != null && groupLabel!.isNotEmpty) ||
        groupLabelBuilder != null;
    final isGroupInteractive = enabled && onChanged != null;

    final selectedIds = <Object?>{for (final v in values) _identityOf(v)};
    final matchedCount = items
        .where((item) => _isSelected(item, selectedIds))
        .length;

    final bool? masterValue;
    if (items.isEmpty || matchedCount == 0) {
      masterValue = false;
    } else if (matchedCount == items.length) {
      masterValue = true;
    } else {
      masterValue = null;
    }

    final selectable = _selectableItems();
    final canSelectAll = selectable.any(
      (item) => !_isSelected(item, selectedIds),
    );
    final canClearAll = selectable.any(
      (item) => _isSelected(item, selectedIds),
    );

    final effectiveMasterText = showCountInMasterLabel
        ? '$masterLabel ($matchedCount/${items.length})'
        : masterLabel;

    final actionStyle = TextStyle(
      fontFamily: uiTheme.fontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w600,
    ).merge(preset.actionTextStyle);

    final itemWidgets = <Widget>[
      for (final item in items) ...[
        () {
          final isChecked = _isSelected(item, selectedIds);
          final isRowEnabled =
              isGroupInteractive && (itemEnabled?.call(item) ?? true);
          final subtitleBuilder = itemSubtitleBuilder?.call(context, item);

          final checkbox = UICheckbox(
            value: isChecked,
            enabled: isRowEnabled,
            label: itemLabel(item),
            preset: preset.checkboxPreset,
            onChanged: (next) => _handleItemChanged(item, next, selectedIds),
          );

          if (subtitleBuilder == null) return checkbox;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              checkbox,
              Padding(
                padding: EdgeInsets.only(
                  left:
                      preset.checkboxPreset.size +
                      preset.checkboxPreset.spacing,
                  top: 2,
                ),
                child: subtitleBuilder,
              ),
            ],
          );
        }(),
      ],
    ];

    final Widget itemsContainer;
    switch (layout) {
      case UICheckboxGroupLayout.vertical:
        itemsContainer = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < itemWidgets.length; i++) ...[
              if (i > 0) SizedBox(height: preset.itemSpacing),
              itemWidgets[i],
            ],
          ],
        );
      case UICheckboxGroupLayout.horizontal:
        itemsContainer = SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < itemWidgets.length; i++) ...[
                if (i > 0) SizedBox(width: preset.itemSpacing),
                itemWidgets[i],
              ],
            ],
          ),
        );
      case UICheckboxGroupLayout.wrap:
        itemsContainer = Wrap(
          spacing: preset.itemSpacing,
          runSpacing: preset.runSpacing,
          children: itemWidgets,
        );
    }

    final hasActions = showSelectAllAction || showClearAllAction;

    return Semantics(
      container: true,
      enabled: isGroupInteractive,
      label: groupLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasGroupLabel) ...[
            UIFieldLabel(
              text: groupLabel,
              builder: groupLabelBuilder,
              required: required,
              enabled: enabled,
              hasError: hasError,
              style: preset.groupLabelStyle,
            ),
            SizedBox(height: preset.labelSpacing),
          ],
          if (showHeader && (showMasterCheckbox || hasActions)) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (showMasterCheckbox)
                  Flexible(
                    child: UICheckbox(
                      value: masterValue,
                      tristate: true,
                      enabled: isGroupInteractive && selectable.isNotEmpty,
                      label: effectiveMasterText,
                      preset: preset.checkboxPreset,
                      onChanged: (next) =>
                          _handleMasterChanged(next, selectedIds),
                    ),
                  )
                else
                  const SizedBox.shrink(),
                if (hasActions)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (showSelectAllAction)
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: canSelectAll
                              ? () => _selectAll(selectedIds)
                              : null,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text(
                              selectAllText,
                              style: actionStyle.copyWith(
                                color: canSelectAll
                                    ? (actionStyle.color ?? primary)
                                    : disabledColor,
                              ),
                            ),
                          ),
                        ),
                      if (showSelectAllAction && showClearAllAction)
                        SizedBox(width: preset.actionSpacing),
                      if (showClearAllAction)
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: canClearAll
                              ? () => _clearAll(selectedIds)
                              : null,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text(
                              clearAllText,
                              style: actionStyle.copyWith(
                                color: canClearAll
                                    ? (actionStyle.color ?? primary)
                                    : disabledColor,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
            SizedBox(height: preset.headerSpacing),
          ],
          itemsContainer,
          if (hasError) ...[
            const SizedBox(height: 6),
            Text(errorText!, style: uiTheme.resolveErrorStyle(context)),
          ],
        ],
      ),
    );
  }
}
