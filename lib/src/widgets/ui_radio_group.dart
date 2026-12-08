import 'package:flutter/widgets.dart';

import '../theme/ui_scope.dart';
import '../utils/ui_field_label.dart';
import '../utils/ui_item_adapter.dart';
import 'ui_radio.dart';

enum UIRadioGroupLayout { vertical, horizontal, wrap }

class UIRadioGroupStylePreset {
  const UIRadioGroupStylePreset({
    this.itemSpacing = 10.0,
    this.runSpacing = 10.0,
    this.labelSpacing = 6.0,
    this.groupLabelStyle,
    this.radioPreset = const UIRadioStylePreset(),
  });

  final double itemSpacing;
  final double runSpacing;
  final double labelSpacing;
  final TextStyle? groupLabelStyle;
  final UIRadioStylePreset radioPreset;
}

/// Single-selection radio group using [UIFieldLabel], [UIScope], [UIKitTheme],
/// and optional [UIItemAdapter<T, V>] projection between API models, display
/// labels, and server values.
class UIRadioGroup<T> extends StatelessWidget {
  const UIRadioGroup({
    super.key,
    required this.items,
    required this.value,
    required this.itemLabel,
    required this.onChanged,
    this.groupLabel,
    this.groupLabelBuilder,
    this.itemValue,
    this.itemEnabled,
    this.itemSubtitleBuilder,
    this.layout = UIRadioGroupLayout.vertical,
    this.preset = const UIRadioGroupStylePreset(),
    this.required = false,
    this.enabled = true,
    this.errorText,
  });

  /// Convenience constructor using a [UIItemAdapter<T, V>] so callers can pass
  /// full API models [T] while binding/emitting server values [V].
  static Widget adapted<T, V>({
    Key? key,
    required List<T> items,
    required V? selectedValue,
    required UIItemAdapter<T, V> adapter,
    required ValueChanged<V?>? onValueChanged,
    String? groupLabel,
    WidgetBuilder? groupLabelBuilder,
    ValueChanged<T?>? onItemChanged,
    UIRadioGroupLayout layout = UIRadioGroupLayout.vertical,
    UIRadioGroupStylePreset preset = const UIRadioGroupStylePreset(),
    bool required = false,
    bool enabled = true,
    String? errorText,
  }) {
    final matchedItem = adapter.findItemByValue(items, selectedValue);
    return UIRadioGroup<T>(
      key: key,
      items: items,
      value: matchedItem,
      itemLabel: adapter.labelOf,
      groupLabel: groupLabel,
      groupLabelBuilder: groupLabelBuilder,
      itemValue: adapter.identityOf,
      itemEnabled: adapter.enabledOf,
      itemSubtitleBuilder: adapter.subtitleBuilder,
      layout: layout,
      preset: preset,
      required: required,
      enabled: enabled,
      errorText: errorText,
      onChanged: onValueChanged == null && onItemChanged == null
          ? null
          : (picked) {
              onItemChanged?.call(picked);
              if (onValueChanged != null) {
                onValueChanged(picked == null ? null : adapter.valueOf(picked));
              }
            },
    );
  }

  final List<T> items;
  final T? value;
  final String Function(T item) itemLabel;
  final ValueChanged<T?>? onChanged;
  final String? groupLabel;
  final WidgetBuilder? groupLabelBuilder;
  final Object? Function(T item)? itemValue;
  final bool Function(T item)? itemEnabled;
  final Widget Function(BuildContext context, T item)? itemSubtitleBuilder;
  final UIRadioGroupLayout layout;
  final UIRadioGroupStylePreset preset;
  final bool required;
  final bool enabled;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final uiTheme = UIScope.of(context);
    final hasError = errorText != null && errorText!.isNotEmpty;
    final hasGroupLabel =
        (groupLabel != null && groupLabel!.isNotEmpty) ||
        groupLabelBuilder != null;
    final isGroupInteractive = enabled && onChanged != null;

    final children = <Widget>[
      for (final item in items) ...[
        () {
          final isRowEnabled =
              isGroupInteractive && (itemEnabled?.call(item) ?? true);
          final subtitleBuilder = itemSubtitleBuilder?.call(context, item);

          final radio = UIRadio<T>(
            value: item,
            groupValue: value,
            identityOf: itemValue,
            enabled: isRowEnabled,
            label: itemLabel(item),
            preset: preset.radioPreset,
            onChanged: isRowEnabled
                ? (picked) => onChanged?.call(picked)
                : null,
          );

          if (subtitleBuilder == null) return radio;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              radio,
              Padding(
                padding: EdgeInsets.only(
                  left: preset.radioPreset.size + preset.radioPreset.spacing,
                  top: 2,
                ),
                child: subtitleBuilder,
              ),
            ],
          );
        }(),
      ],
    ];

    final Widget groupContainer;
    switch (layout) {
      case UIRadioGroupLayout.vertical:
        groupContainer = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) SizedBox(height: preset.itemSpacing),
              children[i],
            ],
          ],
        );
      case UIRadioGroupLayout.horizontal:
        groupContainer = SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(width: preset.itemSpacing),
                children[i],
              ],
            ],
          ),
        );
      case UIRadioGroupLayout.wrap:
        groupContainer = Wrap(
          spacing: preset.itemSpacing,
          runSpacing: preset.runSpacing,
          children: children,
        );
    }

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
          groupContainer,
          if (hasError) ...[
            const SizedBox(height: 6),
            Text(errorText!, style: uiTheme.resolveErrorStyle(context)),
          ],
        ],
      ),
    );
  }
}
