import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_scope.dart';
import '../utils/ui_field_label.dart';

/// Enum to set label position
enum UICheckboxLabelPosition { leading, trailing }

/// Class to set the style preset
class UICheckboxStylePreset {
  /// Constructor to initialize the values
  const UICheckboxStylePreset({
    this.activeColor,
    this.checkColor,
    this.borderColor,
    this.disabledColor,
    this.errorColor,
    this.size = 20.0,
    this.borderWidth = 1.5,
    this.radius,
    this.spacing = 10.0,
    this.labelSpacing = 6.0,
    this.labelStyle,
    this.sectionLabelStyle,
  });

  /// Variable initialization
  final Color? activeColor;
  final Color? checkColor;
  final Color? borderColor;
  final Color? disabledColor;
  final Color? errorColor;
  final double size;
  final double borderWidth;
  final double? radius;
  final double spacing;
  final double labelSpacing;
  final TextStyle? labelStyle;
  final TextStyle? sectionLabelStyle;
}

class _UICheckboxGlyph extends StatelessWidget {
  const _UICheckboxGlyph({
    required this.value,
    required this.size,
    required this.borderWidth,
    required this.radius,
    required this.fillColor,
    required this.borderColor,
    required this.glyphColor,
  });

  final bool? value;
  final double size;
  final double borderWidth;
  final double radius;
  final Color fillColor;
  final Color borderColor;
  final Color glyphColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _UICheckboxGlyphPainter(
          value: value,
          borderWidth: borderWidth,
          radius: radius,
          fillColor: fillColor,
          borderColor: borderColor,
          glyphColor: glyphColor,
        ),
      ),
    );
  }
}

class _UICheckboxGlyphPainter extends CustomPainter {
  const _UICheckboxGlyphPainter({
    required this.value,
    required this.borderWidth,
    required this.radius,
    required this.fillColor,
    required this.borderColor,
    required this.glyphColor,
  });

  final bool? value;
  final double borderWidth;
  final double radius;
  final Color fillColor;
  final Color borderColor;
  final Color glyphColor;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = borderWidth / 2;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      (size.width - borderWidth).clamp(0.0, size.width),
      (size.height - borderWidth).clamp(0.0, size.height),
    );
    final effectiveRadius = radius.clamp(0.0, size.shortestSide / 2);
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(effectiveRadius),
    );

    final bgPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;
    canvas.drawRRect(rrect, bgPaint);

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;
    canvas.drawRRect(rrect, borderPaint);

    final glyphPaint = Paint()
      ..color = glyphColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = (size.shortestSide * 0.11).clamp(1.6, 2.4)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (value == true) {
      final path = Path()
        ..moveTo(size.width * 0.24, size.height * 0.52)
        ..lineTo(size.width * 0.44, size.height * 0.72)
        ..lineTo(size.width * 0.78, size.height * 0.32);
      canvas.drawPath(path, glyphPaint);
    } else if (value == null) {
      final y = size.height * 0.5;
      canvas.drawLine(
        Offset(size.width * 0.27, y),
        Offset(size.width * 0.73, y),
        glyphPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _UICheckboxGlyphPainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.borderWidth != borderWidth ||
        oldDelegate.radius != radius ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.glyphColor != glyphColor;
  }
}

/// Selection checkbox primitive using [UIScope], [UIKitTheme], and [UIFieldLabel]
/// without Material or Cupertino dependencies.
class UICheckbox extends StatefulWidget {
  /// Constructor to initialize the values
  const UICheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.sectionLabel,
    this.sectionLabelBuilder,
    this.label,
    this.labelBuilder,
    this.labelPosition = UICheckboxLabelPosition.trailing,
    this.preset = const UICheckboxStylePreset(),
    this.tristate = false,
    this.required = false,
    this.enabled = true,
    this.errorText,
    this.focusNode,
    this.autofocus = false,
  });

  /// Variable initialization
  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final String? sectionLabel;
  final WidgetBuilder? sectionLabelBuilder;
  final String? label;
  final WidgetBuilder? labelBuilder;
  final UICheckboxLabelPosition labelPosition;
  final UICheckboxStylePreset preset;
  final bool tristate;
  final bool required;
  final bool enabled;
  final String? errorText;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<UICheckbox> createState() => _UICheckboxState();
}

class _UICheckboxState extends State<UICheckbox> {
  FocusNode? _internalFocusNode;
  bool _isFocused = false;
  bool _isPressed = false;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  bool get _isInteractive => widget.enabled && widget.onChanged != null;

  @override
  void dispose() {
    _internalFocusNode?.dispose();
    super.dispose();
  }

  bool? _nextValue() {
    final current = widget.value;
    if (widget.tristate) {
      if (current == false) return true;
      if (current == true) return null;
      return false;
    }
    return !(current ?? false);
  }

  void _toggle() {
    if (!_isInteractive) return;
    widget.onChanged?.call(_nextValue());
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
        _toggle();
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final uiTheme = UIScope.of(context);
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

    final isCheckedOrIndeterminate =
        widget.value == true || widget.value == null;

    final Color fillColor;
    final Color borderColor;
    final Color glyphColor =
        widget.preset.checkColor ?? const Color(0xFFFFFFFF);

    if (!widget.enabled || widget.onChanged == null) {
      fillColor = isCheckedOrIndeterminate
          ? disabledColor.withValues(alpha: 0.45)
          : surface;
      borderColor = disabledColor.withValues(alpha: 0.6);
    } else if (hasError) {
      fillColor = isCheckedOrIndeterminate ? errorColor : surface;
      borderColor = errorColor;
    } else if (isCheckedOrIndeterminate) {
      final active = widget.preset.activeColor ?? primary;
      fillColor = _isPressed ? active.withValues(alpha: 0.85) : active;
      borderColor = _isFocused ? focusColor : active;
    } else {
      fillColor = _isPressed ? primary.withValues(alpha: 0.08) : surface;
      borderColor = _isFocused
          ? focusColor
          : (widget.preset.borderColor ?? defaultBorder);
    }

    final double boxRadius =
        widget.preset.radius ??
        (uiTheme.resolveRadius(context).clamp(2.0, 6.0));

    final boxWidget = _UICheckboxGlyph(
      value: widget.value,
      size: widget.preset.size,
      borderWidth: widget.preset.borderWidth,
      radius: boxRadius,
      fillColor: fillColor,
      borderColor: borderColor,
      glyphColor: glyphColor,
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
      optionRow = boxWidget;
    } else if (widget.labelPosition == UICheckboxLabelPosition.leading) {
      optionRow = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: labelWidget),
          SizedBox(width: widget.preset.spacing),
          boxWidget,
        ],
      );
    } else {
      optionRow = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          boxWidget,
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
            checked: widget.value == true,
            mixed: widget.tristate && widget.value == null,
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
              onTap: _toggle,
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
