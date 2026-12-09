import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_scope.dart';

/// Enum to style the button
enum UIButtonVariant { filled, outlined, ghost, soft }

/// Enum to set the button size
enum UIButtonSize { small, medium, large }

/// Class to set the style preset
class UIButtonStylePreset {
  /// Constructor to initialize the values
  const UIButtonStylePreset({
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.borderWidth = 1.25,
    this.radius,
    this.horizontalPadding,
    this.verticalPadding,
    this.minHeight,
    this.textStyle,
  });

  /// Variable initialization
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final double borderWidth;
  final double? radius;
  final double? horizontalPadding;
  final double? verticalPadding;
  final double? minHeight;
  final TextStyle? textStyle;
}

/// Class to set the spinner
class _ButtonSpinner extends StatefulWidget {
  const _ButtonSpinner({required this.color, this.size = 16.0});

  final Color color;
  final double size;

  @override
  State<_ButtonSpinner> createState() => _ButtonSpinnerState();
}

/// Spinner state
class _ButtonSpinnerState extends State<_ButtonSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: RotationTransition(
        turns: _controller,
        child: CustomPaint(painter: _ButtonSpinnerPainter(color: widget.color)),
      ),
    );
  }
}

class _ButtonSpinnerPainter extends CustomPainter {
  const _ButtonSpinnerPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = 2.0;
    final rect =
        Offset(stroke / 2, stroke / 2) &
        Size(size.width - stroke, size.height - stroke);

    final trackPaint = Paint()
      ..color = color.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    final arcPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 0, 6.2831853, false, trackPaint);
    canvas.drawArc(rect, -1.5707963, 4.3, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _ButtonSpinnerPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

/// Lays out action buttons horizontally with consistent spacing and optional
/// equal-width expansion inside a row without manual [Expanded] boilerplate.
class UIButtonRow extends StatelessWidget {
  /// Constructor to initialize the values
  const UIButtonRow({
    super.key,
    required this.children,
    this.spacing = 12.0,
    this.equalWidth = false,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.mainAxisSize = MainAxisSize.max,
  });

  /// Variable initialization
  final List<Widget> children;
  final double spacing;
  final bool equalWidth;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisSize mainAxisSize;

  @override
  Widget build(BuildContext context) {
    final mapped = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0 && spacing > 0) {
        mapped.add(SizedBox(width: spacing));
      }
      final child = children[i];
      mapped.add(equalWidth ? Expanded(child: child) : child);
    }

    return Row(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: mainAxisSize,
      children: mapped,
    );
  }
}

/// Action button primitive using [OverlayPortal]-free widgets, [UIScope],
/// and [UIKitTheme] without Material or Cupertino dependencies.
class UIButton extends StatefulWidget {
  /// Constructor to initialize the values
  const UIButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = UIButtonVariant.filled,
    this.size = UIButtonSize.medium,
    this.preset = const UIButtonStylePreset(),
    this.enabled = true,
    this.loading = false,
    this.loadingText,
    this.leadingBuilder,
    this.trailingBuilder,
    this.childBuilder,
    this.focusNode,
    this.autofocus = false,
    this.expand = false,
  });

  /// Variable initialization
  final String label;
  final VoidCallback? onPressed;
  final UIButtonVariant variant;
  final UIButtonSize size;
  final UIButtonStylePreset preset;
  final bool enabled;
  final bool loading;
  final String? loadingText;
  final WidgetBuilder? leadingBuilder;
  final WidgetBuilder? trailingBuilder;
  final Widget Function(BuildContext context, bool isPressed, bool isFocused)?
  childBuilder;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool expand;

  @override
  State<UIButton> createState() => _UIButtonState();
}

class _UIButtonState extends State<UIButton> {
  FocusNode? _internalFocusNode;
  bool _isPressed = false;
  bool _isFocused = false;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  bool get _isInteractive =>
      widget.enabled && !widget.loading && widget.onPressed != null;

  @override
  void dispose() {
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (!_isInteractive) return;
    setState(() => _isPressed = true);
  }

  void _handleTapUp(TapUpDetails details) {
    if (!_isInteractive) return;
    setState(() => _isPressed = false);
  }

  void _handleTapCancel() {
    if (!_isPressed) return;
    setState(() => _isPressed = false);
  }

  void _handleTap() {
    if (!_isInteractive) return;
    widget.onPressed?.call();
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (!_isInteractive) return KeyEventResult.ignored;

    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.enter ||
          event.logicalKey == LogicalKeyboardKey.space) {
        setState(() => _isPressed = true);
        return KeyEventResult.handled;
      }
    } else if (event is KeyUpEvent) {
      if (event.logicalKey == LogicalKeyboardKey.enter ||
          event.logicalKey == LogicalKeyboardKey.space) {
        if (_isPressed) {
          setState(() => _isPressed = false);
          widget.onPressed?.call();
        }
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  double _defaultMinHeight() {
    if (widget.preset.minHeight != null) return widget.preset.minHeight!;
    switch (widget.size) {
      case UIButtonSize.small:
        return 36.0;
      case UIButtonSize.medium:
        return 44.0;
      case UIButtonSize.large:
        return 52.0;
    }
  }

  EdgeInsets _defaultPadding(UIKitTheme uiTheme) {
    final h =
        widget.preset.horizontalPadding ??
        switch (widget.size) {
          UIButtonSize.small => uiTheme.config.horizontalPadding * 0.75,
          UIButtonSize.medium => uiTheme.config.horizontalPadding,
          UIButtonSize.large => uiTheme.config.horizontalPadding * 1.25,
        };
    final v =
        widget.preset.verticalPadding ??
        switch (widget.size) {
          UIButtonSize.small => uiTheme.config.verticalPadding * 0.55,
          UIButtonSize.medium => uiTheme.config.verticalPadding * 0.85,
          UIButtonSize.large => uiTheme.config.verticalPadding * 1.05,
        };
    return EdgeInsets.symmetric(horizontal: h, vertical: v);
  }

  double _defaultFontSize(BuildContext context, UIKitTheme uiTheme) {
    final base = uiTheme.isCupertino(context) ? 15.0 : 14.0;
    return switch (widget.size) {
      UIButtonSize.small => base - 1.0,
      UIButtonSize.medium => base,
      UIButtonSize.large => base + 1.5,
    };
  }

  @override
  Widget build(BuildContext context) {
    final uiTheme = UIScope.of(context);
    final primary = uiTheme.resolvePrimary(context);
    final borderToken = uiTheme.resolveBorder(context);
    final disabledColor =
        uiTheme.config.disabledColor ?? const Color(0xFF94A3B8);
    final radius = widget.preset.radius ?? uiTheme.resolveRadius(context);

    final Color bgColor;
    final Color fgColor;
    final Color? borderColor;

    if (!widget.enabled || widget.onPressed == null) {
      switch (widget.variant) {
        case UIButtonVariant.filled:
          bgColor =
              widget.preset.backgroundColor ??
              disabledColor.withValues(alpha: 0.35);
          fgColor = widget.preset.foregroundColor ?? const Color(0xFFFFFFFF);
          borderColor = null;
        case UIButtonVariant.outlined:
          bgColor = widget.preset.backgroundColor ?? const Color(0x00000000);
          fgColor = widget.preset.foregroundColor ?? disabledColor;
          borderColor =
              widget.preset.borderColor ?? disabledColor.withValues(alpha: 0.5);
        case UIButtonVariant.ghost:
          bgColor = widget.preset.backgroundColor ?? const Color(0x00000000);
          fgColor = widget.preset.foregroundColor ?? disabledColor;
          borderColor = null;
        case UIButtonVariant.soft:
          bgColor =
              widget.preset.backgroundColor ??
              disabledColor.withValues(alpha: 0.14);
          fgColor = widget.preset.foregroundColor ?? disabledColor;
          borderColor = null;
      }
    } else {
      final pressedTint = _isPressed ? 0.12 : 0.0;
      switch (widget.variant) {
        case UIButtonVariant.filled:
          bgColor =
              widget.preset.backgroundColor ??
              (_isPressed ? primary.withValues(alpha: 0.88) : primary);
          fgColor = widget.preset.foregroundColor ?? const Color(0xFFFFFFFF);
          borderColor = widget.preset.borderColor;
        case UIButtonVariant.outlined:
          bgColor =
              widget.preset.backgroundColor ??
              primary.withValues(alpha: _isPressed ? 0.10 : 0.0);
          fgColor = widget.preset.foregroundColor ?? primary;
          borderColor =
              widget.preset.borderColor ??
              (_isFocused ? uiTheme.resolveFocus(context) : primary);
        case UIButtonVariant.ghost:
          bgColor =
              widget.preset.backgroundColor ??
              primary.withValues(alpha: _isPressed ? 0.10 : 0.0);
          fgColor = widget.preset.foregroundColor ?? primary;
          borderColor = widget.preset.borderColor;
        case UIButtonVariant.soft:
          bgColor =
              widget.preset.backgroundColor ??
              primary.withValues(alpha: 0.12 + pressedTint);
          fgColor = widget.preset.foregroundColor ?? primary;
          borderColor = widget.preset.borderColor;
      }
    }

    final focusRingColor = uiTheme.resolveFocus(context);
    final resolvedTextStyle = TextStyle(
      fontFamily: uiTheme.fontFamily,
      fontSize: _defaultFontSize(context, uiTheme),
      fontWeight: FontWeight.w600,
      color: fgColor,
    ).merge(widget.preset.textStyle);

    final activeLabel = widget.loading && widget.loadingText != null
        ? widget.loadingText!
        : widget.label;

    final Widget content = widget.childBuilder != null
        ? widget.childBuilder!(context, _isPressed, _isFocused)
        : Row(
            mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.loading) ...[
                _ButtonSpinner(
                  color: fgColor,
                  size: widget.size == UIButtonSize.small ? 14.0 : 16.0,
                ),
                const SizedBox(width: 8),
              ] else if (widget.leadingBuilder != null) ...[
                widget.leadingBuilder!(context),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  activeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: resolvedTextStyle,
                ),
              ),
              if (!widget.loading && widget.trailingBuilder != null) ...[
                const SizedBox(width: 8),
                widget.trailingBuilder!(context),
              ],
            ],
          );

    final effectiveBorderColor = _isFocused && widget.enabled
        ? focusRingColor
        : borderColor;
    final effectiveBorderWidth = _isFocused && widget.enabled
        ? (widget.preset.borderWidth > 1.5 ? widget.preset.borderWidth : 1.75)
        : widget.preset.borderWidth;

    return Focus(
      focusNode: _effectiveFocusNode,
      autofocus: widget.autofocus,
      canRequestFocus: widget.enabled,
      onFocusChange: (focused) {
        if (_isFocused != focused) {
          setState(() => _isFocused = focused);
        }
      },
      onKeyEvent: _handleKeyEvent,
      child: Semantics(
        button: true,
        enabled: _isInteractive,
        label: activeLabel,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _handleTapDown,
          onTapUp: _handleTapUp,
          onTapCancel: _handleTapCancel,
          onTap: _handleTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: _defaultMinHeight(),
              minWidth: widget.expand ? double.infinity : 0.0,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(radius),
                border: effectiveBorderColor != null
                    ? Border.all(
                        color: effectiveBorderColor,
                        width: effectiveBorderWidth,
                      )
                    : (_isFocused && borderToken.a > 0
                          ? Border.all(color: focusRingColor, width: 1.5)
                          : null),
              ),
              child: Padding(
                padding: _defaultPadding(uiTheme),
                child: Center(
                  widthFactor: widget.expand ? null : 1.0,
                  child: content,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
