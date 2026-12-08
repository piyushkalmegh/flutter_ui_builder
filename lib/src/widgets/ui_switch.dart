import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_scope.dart';
import '../utils/ui_field_label.dart';

enum UISwitchLabelPosition { leading, trailing }

class UISwitchStylePreset {
  const UISwitchStylePreset({
    this.activeTrackColor,
    this.inactiveTrackColor,
    this.thumbColor,
    this.disabledTrackColor,
    this.disabledThumbColor,
    this.borderColor,
    this.errorColor,
    this.width = 44.0,
    this.height = 24.0,
    this.thumbPadding = 2.5,
    this.borderWidth = 1.0,
    this.spacing = 10.0,
    this.labelSpacing = 6.0,
    this.animationDuration = const Duration(milliseconds: 160),
    this.labelStyle,
    this.sectionLabelStyle,
  });

  final Color? activeTrackColor;
  final Color? inactiveTrackColor;
  final Color? thumbColor;
  final Color? disabledTrackColor;
  final Color? disabledThumbColor;
  final Color? borderColor;
  final Color? errorColor;
  final double width;
  final double height;
  final double thumbPadding;
  final double borderWidth;
  final double spacing;
  final double labelSpacing;
  final Duration animationDuration;
  final TextStyle? labelStyle;
  final TextStyle? sectionLabelStyle;
}

class _UISwitchTrackAndThumb extends StatelessWidget {
  const _UISwitchTrackAndThumb({
    required this.position,
    required this.width,
    required this.height,
    required this.thumbPadding,
    required this.borderWidth,
    required this.trackColor,
    required this.borderColor,
    required this.thumbColor,
    required this.isPressed,
  });

  final double position; // 0.0 (off) to 1.0 (on)
  final double width;
  final double height;
  final double thumbPadding;
  final double borderWidth;
  final Color trackColor;
  final Color borderColor;
  final Color thumbColor;
  final bool isPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _UISwitchPainter(
          position: position,
          thumbPadding: thumbPadding,
          borderWidth: borderWidth,
          trackColor: trackColor,
          borderColor: borderColor,
          thumbColor: thumbColor,
          isPressed: isPressed,
        ),
      ),
    );
  }
}

class _UISwitchPainter extends CustomPainter {
  const _UISwitchPainter({
    required this.position,
    required this.thumbPadding,
    required this.borderWidth,
    required this.trackColor,
    required this.borderColor,
    required this.thumbColor,
    required this.isPressed,
  });

  final double position;
  final double thumbPadding;
  final double borderWidth;
  final Color trackColor;
  final Color borderColor;
  final Color thumbColor;
  final bool isPressed;

  @override
  void paint(Canvas canvas, Size size) {
    final clampedPos = position.clamp(0.0, 1.0);
    final inset = borderWidth / 2;
    final trackRect = Rect.fromLTWH(
      inset,
      inset,
      (size.width - borderWidth).clamp(0.0, size.width),
      (size.height - borderWidth).clamp(0.0, size.height),
    );
    final trackRadius = trackRect.height / 2;
    final trackRRect = RRect.fromRectAndRadius(
      trackRect,
      Radius.circular(trackRadius),
    );

    canvas.drawRRect(
      trackRRect,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.fill,
    );

    if (borderWidth > 0) {
      canvas.drawRRect(
        trackRRect,
        Paint()
          ..color = borderColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = borderWidth,
      );
    }

    final baseThumbDiameter = (size.height - (thumbPadding + borderWidth) * 2)
        .clamp(6.0, size.height);
    final thumbDiameter = isPressed
        ? (baseThumbDiameter * 1.08).clamp(6.0, size.height - 2)
        : baseThumbDiameter;
    final thumbRadius = thumbDiameter / 2;

    final minCenterX = borderWidth + thumbPadding + (baseThumbDiameter / 2);
    final maxCenterX =
        size.width - borderWidth - thumbPadding - (baseThumbDiameter / 2);
    final thumbCenterX = minCenterX + (maxCenterX - minCenterX) * clampedPos;
    final thumbCenterY = size.height / 2;

    canvas.drawCircle(
      Offset(thumbCenterX, thumbCenterY),
      thumbRadius,
      Paint()
        ..color = thumbColor
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _UISwitchPainter oldDelegate) {
    return oldDelegate.position != position ||
        oldDelegate.thumbPadding != thumbPadding ||
        oldDelegate.borderWidth != borderWidth ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.thumbColor != thumbColor ||
        oldDelegate.isPressed != isPressed;
  }
}

/// Toggle switch primitive using [UIScope], [UIKitTheme], and [UIFieldLabel]
/// without Material or Cupertino dependencies.
class UISwitch extends StatefulWidget {
  const UISwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.sectionLabel,
    this.sectionLabelBuilder,
    this.label,
    this.labelBuilder,
    this.labelPosition = UISwitchLabelPosition.trailing,
    this.preset = const UISwitchStylePreset(),
    this.required = false,
    this.enabled = true,
    this.errorText,
    this.focusNode,
    this.autofocus = false,
    this.fullWidth = false,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? sectionLabel;
  final WidgetBuilder? sectionLabelBuilder;
  final String? label;
  final WidgetBuilder? labelBuilder;
  final UISwitchLabelPosition labelPosition;
  final UISwitchStylePreset preset;
  final bool required;
  final bool enabled;
  final String? errorText;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool fullWidth;

  @override
  State<UISwitch> createState() => _UISwitchState();
}

class _UISwitchState extends State<UISwitch>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _positionAnimation;
  FocusNode? _internalFocusNode;
  bool _isFocused = false;
  bool _isPressed = false;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  bool get _isInteractive => widget.enabled && widget.onChanged != null;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.preset.animationDuration,
      value: widget.value ? 1.0 : 0.0,
    );
    _positionAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
  }

  @override
  void didUpdateWidget(covariant UISwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.preset.animationDuration != widget.preset.animationDuration) {
      _controller.duration = widget.preset.animationDuration;
    }
    if (oldWidget.value != widget.value) {
      if (widget.value) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _toggle() {
    if (!_isInteractive) return;
    widget.onChanged?.call(!widget.value);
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
        uiTheme.config.disabledColor ?? const Color(0xFF94A3B8);

    final activeTrack = widget.preset.activeTrackColor ?? primary;
    final inactiveTrack =
        widget.preset.inactiveTrackColor ?? const Color(0xFFCBD5E1);
    final disabledTrack =
        widget.preset.disabledTrackColor ??
        disabledColor.withValues(alpha: 0.35);
    final thumbColor = widget.preset.thumbColor ?? const Color(0xFFFFFFFF);
    final disabledThumb =
        widget.preset.disabledThumbColor ??
        const Color(0xFFFFFFFF).withValues(alpha: 0.9);

    final Color resolvedTrackColor;
    final Color resolvedBorderColor;
    final Color resolvedThumbColor;

    if (!widget.enabled || widget.onChanged == null) {
      resolvedTrackColor = widget.value
          ? disabledTrack.withValues(alpha: 0.65)
          : disabledTrack;
      resolvedBorderColor = disabledColor.withValues(alpha: 0.45);
      resolvedThumbColor = disabledThumb;
    } else if (hasError) {
      resolvedTrackColor = widget.value
          ? errorColor
          : errorColor.withValues(alpha: 0.16);
      resolvedBorderColor = _isFocused ? focusColor : errorColor;
      resolvedThumbColor = widget.value ? thumbColor : surface;
    } else if (widget.value) {
      resolvedTrackColor = _isPressed
          ? activeTrack.withValues(alpha: 0.88)
          : activeTrack;
      resolvedBorderColor = _isFocused ? focusColor : activeTrack;
      resolvedThumbColor = thumbColor;
    } else {
      resolvedTrackColor = _isPressed
          ? inactiveTrack.withValues(alpha: 0.85)
          : inactiveTrack;
      resolvedBorderColor = _isFocused
          ? focusColor
          : (widget.preset.borderColor ?? defaultBorder);
      resolvedThumbColor = thumbColor;
    }

    final switchWidget = AnimatedBuilder(
      animation: _positionAnimation,
      builder: (context, child) {
        return _UISwitchTrackAndThumb(
          position: _positionAnimation.value,
          width: widget.preset.width,
          height: widget.preset.height,
          thumbPadding: widget.preset.thumbPadding,
          borderWidth: widget.preset.borderWidth,
          trackColor: resolvedTrackColor,
          borderColor: resolvedBorderColor,
          thumbColor: resolvedThumbColor,
          isPressed: _isPressed,
        );
      },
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

    final Widget toggleRow;
    if (labelWidget == null) {
      toggleRow = switchWidget;
    } else if (widget.labelPosition == UISwitchLabelPosition.leading) {
      if (widget.fullWidth) {
        toggleRow = Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: labelWidget),
            SizedBox(width: widget.preset.spacing),
            switchWidget,
          ],
        );
      } else {
        toggleRow = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: labelWidget),
            SizedBox(width: widget.preset.spacing),
            switchWidget,
          ],
        );
      }
    } else {
      toggleRow = widget.fullWidth
          ? Row(
              mainAxisSize: MainAxisSize.max,
              children: [
                switchWidget,
                SizedBox(width: widget.preset.spacing),
                Expanded(child: labelWidget),
              ],
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                switchWidget,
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
            toggled: widget.value,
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
              child: toggleRow,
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
