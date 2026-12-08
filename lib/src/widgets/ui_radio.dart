import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_scope.dart';
import '../utils/ui_field_label.dart';

enum UIRadioLabelPosition { leading, trailing }

class UIRadioStylePreset {
  const UIRadioStylePreset({
    this.activeColor,
    this.fillColor,
    this.borderColor,
    this.disabledColor,
    this.errorColor,
    this.size = 20.0,
    this.borderWidth = 1.75,
    this.spacing = 10.0,
    this.labelSpacing = 6.0,
    this.labelStyle,
    this.sectionLabelStyle,
  });

  final Color? activeColor;
  final Color? fillColor;
  final Color? borderColor;
  final Color? disabledColor;
  final Color? errorColor;
  final double size;
  final double borderWidth;
  final double spacing;
  final double labelSpacing;
  final TextStyle? labelStyle;
  final TextStyle? sectionLabelStyle;
}

class _UIRadioGlyph extends StatelessWidget {
  const _UIRadioGlyph({
    required this.selected,
    required this.size,
    required this.borderWidth,
    required this.fillColor,
    required this.borderColor,
    required this.dotColor,
  });

  final bool selected;
  final double size;
  final double borderWidth;
  final Color fillColor;
  final Color borderColor;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _UIRadioGlyphPainter(
          selected: selected,
          borderWidth: borderWidth,
          fillColor: fillColor,
          borderColor: borderColor,
          dotColor: dotColor,
        ),
      ),
    );
  }
}

class _UIRadioGlyphPainter extends CustomPainter {
  const _UIRadioGlyphPainter({
    required this.selected,
    required this.borderWidth,
    required this.fillColor,
    required this.borderColor,
    required this.dotColor,
  });

  final bool selected;
  final double borderWidth;
  final Color fillColor;
  final Color borderColor;
  final Color dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = ((size.shortestSide - borderWidth) / 2).clamp(
      0.0,
      size.shortestSide / 2,
    );

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, outerRadius, fillPaint);

    final ringPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;
    canvas.drawCircle(center, outerRadius, ringPaint);

    if (selected) {
      final dotRadius = (outerRadius * 0.52).clamp(2.0, outerRadius);
      final dotPaint = Paint()
        ..color = dotColor
        ..style = PaintingStyle.fill;
      canvas.drawCircle(center, dotRadius, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _UIRadioGlyphPainter oldDelegate) {
    return oldDelegate.selected != selected ||
        oldDelegate.borderWidth != borderWidth ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.dotColor != dotColor;
  }
}

/// Single-option radio primitive using [UIScope], [UIKitTheme], and [UIFieldLabel]
/// without Material or Cupertino dependencies.
class UIRadio<T> extends StatefulWidget {
  const UIRadio({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.identityOf,
    this.sectionLabel,
    this.sectionLabelBuilder,
    this.label,
    this.labelBuilder,
    this.labelPosition = UIRadioLabelPosition.trailing,
    this.preset = const UIRadioStylePreset(),
    this.required = false,
    this.enabled = true,
    this.errorText,
    this.focusNode,
    this.autofocus = false,
  });

  final T value;
  final T? groupValue;
  final ValueChanged<T?>? onChanged;
  final Object? Function(T item)? identityOf;
  final String? sectionLabel;
  final WidgetBuilder? sectionLabelBuilder;
  final String? label;
  final WidgetBuilder? labelBuilder;
  final UIRadioLabelPosition labelPosition;
  final UIRadioStylePreset preset;
  final bool required;
  final bool enabled;
  final String? errorText;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<UIRadio<T>> createState() => _UIRadioState<T>();
}

class _UIRadioState<T> extends State<UIRadio<T>> {
  FocusNode? _internalFocusNode;
  bool _isFocused = false;
  bool _isPressed = false;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  bool get _isInteractive => widget.enabled && widget.onChanged != null;

  bool get _isSelected {
    final group = widget.groupValue;
    if (group == null) return false;
    if (widget.identityOf != null) {
      return widget.identityOf!(widget.value) == widget.identityOf!(group);
    }
    return widget.value == group;
  }

  @override
  void dispose() {
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _select() {
    if (!_isInteractive) return;
    widget.onChanged?.call(widget.value);
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (!_isInteractive) return KeyEventResult.ignored;

    final isActivateKey =
        event.logicalKey == LogicalKeyboardKey.space ||
        event.logicalKey == LogicalKeyboardKey.enter;
    if (!isActivateKey) return KeyEventResult.ignored;

    if (event is KeyDownEvent) {
      setState(() => _isPressed = true);
      return KeyEventResult.handled;
    }
    if (event is KeyUpEvent) {
      if (_isPressed) {
        setState(() => _isPressed = false);
        _select();
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final uiTheme = UIScope.of(context);
    final selected = _isSelected;
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;

    final primary = uiTheme.resolvePrimary(context);
    final surface = uiTheme.resolveSurface(context);
    final defaultBorder = uiTheme.resolveBorder(context);
    final focusColor = uiTheme.resolveFocus(context);
    final errorColor =
        widget.preset.errorColor ?? uiTheme.resolveError(context);
    final disabledColor =
        widget.preset.disabledColor ??
        uiTheme.config.disabledColor ??
        const Color(0xFF94A3B8);

    final activeColor = widget.preset.activeColor ?? primary;

    final Color fillColor;
    final Color borderColor;
    final Color dotColor;

    if (!widget.enabled || widget.onChanged == null) {
      fillColor = widget.preset.fillColor ?? surface;
      borderColor = disabledColor.withValues(alpha: 0.65);
      dotColor = disabledColor;
    } else if (hasError) {
      fillColor = widget.preset.fillColor ?? surface;
      borderColor = errorColor;
      dotColor = errorColor;
    } else if (selected) {
      fillColor = widget.preset.fillColor ?? surface;
      borderColor = _isFocused ? focusColor : activeColor;
      dotColor = _isPressed ? activeColor.withValues(alpha: 0.8) : activeColor;
    } else {
      fillColor =
          widget.preset.fillColor ??
          (_isPressed ? primary.withValues(alpha: 0.08) : surface);
      borderColor = _isFocused
          ? focusColor
          : (widget.preset.borderColor ?? defaultBorder);
      dotColor = activeColor;
    }

    final glyph = _UIRadioGlyph(
      selected: selected,
      size: widget.preset.size,
      borderWidth: widget.preset.borderWidth,
      fillColor: fillColor,
      borderColor: borderColor,
      dotColor: dotColor,
    );

    Widget? labelWidget;
    if (widget.labelBuilder != null) {
      labelWidget = widget.labelBuilder!(context);
    } else if (widget.label != null) {
      final resolvedLabelStyle = uiTheme
          .resolveLabelStyle(context)
          .copyWith(
            color: !widget.enabled
                ? disabledColor
                : hasError
                ? errorColor
                : null,
          )
          .merge(widget.preset.labelStyle);
      labelWidget = Text(widget.label!, style: resolvedLabelStyle);
    }

    final Widget optionRow;
    if (labelWidget == null) {
      optionRow = glyph;
    } else if (widget.labelPosition == UIRadioLabelPosition.leading) {
      optionRow = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: labelWidget),
          SizedBox(width: widget.preset.spacing),
          glyph,
        ],
      );
    } else {
      optionRow = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          glyph,
          SizedBox(width: widget.preset.spacing),
          Flexible(child: labelWidget),
        ],
      );
    }

    final hasSectionLabel =
        (widget.sectionLabel != null && widget.sectionLabel!.isNotEmpty) ||
        widget.sectionLabelBuilder != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasSectionLabel) ...[
          UIFieldLabel(
            text: widget.sectionLabel,
            builder: widget.sectionLabelBuilder,
            required: widget.required,
            enabled: widget.enabled,
            hasError: hasError,
            style: widget.preset.sectionLabelStyle,
          ),
          SizedBox(height: widget.preset.labelSpacing),
        ],
        Focus(
          focusNode: _effectiveFocusNode,
          autofocus: widget.autofocus,
          canRequestFocus: _isInteractive,
          onFocusChange: (focused) {
            if (_isFocused != focused) {
              setState(() => _isFocused = focused);
            }
          },
          onKeyEvent: _handleKeyEvent,
          child: Semantics(
            inMutuallyExclusiveGroup: true,
            selected: selected,
            enabled: _isInteractive,
            label: widget.label ?? widget.sectionLabel,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: _isInteractive
                  ? (_) => setState(() => _isPressed = true)
                  : null,
              onTapUp: _isInteractive
                  ? (_) => setState(() => _isPressed = false)
                  : null,
              onTapCancel: () {
                if (_isPressed) setState(() => _isPressed = false);
              },
              onTap: _select,
              child: optionRow,
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 4),
          Text(widget.errorText!, style: uiTheme.resolveErrorStyle(context)),
        ],
      ],
    );
  }
}
