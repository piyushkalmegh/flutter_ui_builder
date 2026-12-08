import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_scope.dart';
import '../utils/ui_debouncer.dart';

/// Visual border and surface styles for [UITextField].
enum UITextFieldVariant { outlined, filled, underlined, minimal, flowing }

/// Active interaction state passed into slot builders and style resolvers.
enum UITextFieldState { idle, focused, error, disabled, readOnly }

/// Reusable field style configuration with factory presets.
@immutable
class UITextFieldPreset {
  const UITextFieldPreset({
    required this.variant,
    this.fillColor,
    this.borderColor,
    this.focusedBorderColor,
    this.errorColor,
    this.disabledColor,
    this.borderWidth = 1.25,
    this.focusedBorderWidth = 1.75,
    this.radius,
    this.horizontalPadding,
    this.verticalPadding,
    this.height,
    this.flowingLabel,
    this.labelStyle,
    this.textStyle,
    this.hintStyle,
    this.errorStyle,
  });

  const UITextFieldPreset.outlined({
    this.fillColor,
    this.borderColor,
    this.focusedBorderColor,
    this.errorColor,
    this.disabledColor,
    this.borderWidth = 1.25,
    this.focusedBorderWidth = 1.75,
    this.radius,
    this.horizontalPadding,
    this.verticalPadding,
    this.height,
    this.flowingLabel,
    this.labelStyle,
    this.textStyle,
    this.hintStyle,
    this.errorStyle,
  }) : variant = UITextFieldVariant.outlined;

  const UITextFieldPreset.filled({
    this.fillColor,
    this.borderColor,
    this.focusedBorderColor,
    this.errorColor,
    this.disabledColor,
    this.borderWidth = 1.0,
    this.focusedBorderWidth = 1.5,
    this.radius,
    this.horizontalPadding,
    this.verticalPadding,
    this.height,
    this.flowingLabel,
    this.labelStyle,
    this.textStyle,
    this.hintStyle,
    this.errorStyle,
  }) : variant = UITextFieldVariant.filled;

  const UITextFieldPreset.underlined({
    this.fillColor,
    this.borderColor,
    this.focusedBorderColor,
    this.errorColor,
    this.disabledColor,
    this.borderWidth = 1.25,
    this.focusedBorderWidth = 2.0,
    this.radius = 0.0,
    this.horizontalPadding,
    this.verticalPadding,
    this.height,
    this.flowingLabel,
    this.labelStyle,
    this.textStyle,
    this.hintStyle,
    this.errorStyle,
  }) : variant = UITextFieldVariant.underlined;

  const UITextFieldPreset.minimal({
    this.fillColor,
    this.borderColor,
    this.focusedBorderColor,
    this.errorColor,
    this.disabledColor,
    this.borderWidth = 0.0,
    this.focusedBorderWidth = 0.0,
    this.radius,
    this.horizontalPadding = 0.0,
    this.verticalPadding,
    this.height,
    this.flowingLabel,
    this.labelStyle,
    this.textStyle,
    this.hintStyle,
    this.errorStyle,
  }) : variant = UITextFieldVariant.minimal;

  /// Borderless edit box where [hint] or [label] acts as a placeholder and floats
  /// upward on focus or input. Pass `flowingLabel: true` to any bordered preset
  /// (`.outlined()`, `.filled()`, `.underlined()`) for a bordered floating field.
  const UITextFieldPreset.flowing({
    this.fillColor,
    this.borderColor,
    this.focusedBorderColor,
    this.errorColor,
    this.disabledColor,
    this.borderWidth = 0.0,
    this.focusedBorderWidth = 0.0,
    this.radius,
    this.horizontalPadding,
    this.verticalPadding,
    this.height,
    bool? flowingLabel = true,
    this.labelStyle,
    this.textStyle,
    this.hintStyle,
    this.errorStyle,
  }) : variant = UITextFieldVariant.flowing,
       flowingLabel = flowingLabel ?? true;

  final UITextFieldVariant variant;
  final Color? fillColor;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final Color? errorColor;
  final Color? disabledColor;
  final double borderWidth;
  final double focusedBorderWidth;
  final double? radius;
  final double? horizontalPadding;
  final double? verticalPadding;
  final double? height;
  final bool? flowingLabel;
  final TextStyle? labelStyle;
  final TextStyle? textStyle;
  final TextStyle? hintStyle;
  final TextStyle? errorStyle;

  UITextFieldPreset copyWith({
    UITextFieldVariant? variant,
    Color? fillColor,
    Color? borderColor,
    Color? focusedBorderColor,
    Color? errorColor,
    Color? disabledColor,
    double? borderWidth,
    double? focusedBorderWidth,
    double? radius,
    double? horizontalPadding,
    double? verticalPadding,
    double? height,
    bool? flowingLabel,
    TextStyle? labelStyle,
    TextStyle? textStyle,
    TextStyle? hintStyle,
    TextStyle? errorStyle,
  }) {
    return UITextFieldPreset(
      variant: variant ?? this.variant,
      fillColor: fillColor ?? this.fillColor,
      borderColor: borderColor ?? this.borderColor,
      focusedBorderColor: focusedBorderColor ?? this.focusedBorderColor,
      errorColor: errorColor ?? this.errorColor,
      disabledColor: disabledColor ?? this.disabledColor,
      borderWidth: borderWidth ?? this.borderWidth,
      focusedBorderWidth: focusedBorderWidth ?? this.focusedBorderWidth,
      radius: radius ?? this.radius,
      horizontalPadding: horizontalPadding ?? this.horizontalPadding,
      verticalPadding: verticalPadding ?? this.verticalPadding,
      height: height ?? this.height,
      flowingLabel: flowingLabel ?? this.flowingLabel,
      labelStyle: labelStyle ?? this.labelStyle,
      textStyle: textStyle ?? this.textStyle,
      hintStyle: hintStyle ?? this.hintStyle,
      errorStyle: errorStyle ?? this.errorStyle,
    );
  }
}

typedef UITextFieldSlotBuilder = Widget Function(
  BuildContext context,
  UITextFieldState state,
  bool isObscured,
  VoidCallback toggleObscure,
  VoidCallback clearText,
);

typedef UITextFieldErrorBuilder = Widget Function(
  BuildContext context,
  String errorText,
  UITextFieldState state,
);

typedef UITextFieldContainerBuilder = Widget Function(
  BuildContext context,
  UITextFieldState state,
  Widget inputRow,
);

class _PasswordEyeIcon extends StatelessWidget {
  const _PasswordEyeIcon({required this.obscured, required this.color})
    : size = 18.0;

  final bool obscured;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _EyePainter(obscured: obscured, color: color),
      ),
    );
  }
}

class _EyePainter extends CustomPainter {
  const _EyePainter({required this.obscured, required this.color});

  final bool obscured;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;
    final midY = h * 0.5;

    final eyePath = Path()
      ..moveTo(w * 0.12, midY)
      ..quadraticBezierTo(w * 0.5, h * 0.12, w * 0.88, midY)
      ..quadraticBezierTo(w * 0.5, h * 0.88, w * 0.12, midY)
      ..close();

    canvas.drawPath(eyePath, paint);

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.5, midY), w * 0.13, fillPaint);

    if (obscured) {
      canvas.drawLine(
        Offset(w * 0.18, h * 0.82),
        Offset(w * 0.82, h * 0.18),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EyePainter oldDelegate) {
    return oldDelegate.obscured != obscured || oldDelegate.color != color;
  }
}

/// Customizable text field using [UIScope] and [UIKitTheme] with style presets,
/// typography tokens, configurable height, floating labels along the top border,
/// eye toggle, and slot builders.
class UITextField extends StatefulWidget {
  const UITextField({
    super.key,
    this.controller,
    this.focusNode,
    this.preset = const UITextFieldPreset.outlined(),
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.validator,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.onChanged,
    this.onDebouncedChanged,
    this.debounceDuration = const Duration(milliseconds: 300),
    this.onSubmitted,
    this.onTap,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.obscureText = false,
    this.enableObscureToggle = false,
    this.useEyeIcon = false,
    this.showClearButton = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.textAlign = TextAlign.start,
    this.inputFormatters,
    this.autofillHints,
    this.prefixBuilder,
    this.suffixBuilder,
    this.errorBuilder,
    this.containerBuilder,
    this.clearIcon,
    this.obscureIcon,
    this.visibleIcon,
  }) : assert(
         maxLines == 1 || !obscureText,
         'Obscured fields must have maxLines == 1.',
       );

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final UITextFieldPreset preset;
  final String? label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final String? Function(String? value)? validator;
  final AutovalidateMode autovalidateMode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onDebouncedChanged;
  final Duration debounceDuration;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final bool obscureText;
  final bool enableObscureToggle;
  final bool useEyeIcon;
  final bool showClearButton;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final TextAlign textAlign;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final UITextFieldSlotBuilder? prefixBuilder;
  final UITextFieldSlotBuilder? suffixBuilder;
  final UITextFieldErrorBuilder? errorBuilder;
  final UITextFieldContainerBuilder? containerBuilder;
  final Widget? clearIcon;
  final Widget? obscureIcon;
  final Widget? visibleIcon;

  @override
  State<UITextField> createState() => _UITextFieldState();
}

class _UITextFieldState extends State<UITextField> {
  TextEditingController? _internalController;
  FocusNode? _internalFocusNode;
  late bool _isObscured;
  String? _validationError;

  late final UIDebouncer _debouncer = UIDebouncer(
    duration: widget.debounceDuration,
  );

  TextEditingController get _effectiveController =>
      widget.controller ?? (_internalController ??= TextEditingController());

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _isObscured = widget.obscureText;
    _effectiveFocusNode.addListener(_handleFocusChange);
    _effectiveController.addListener(_handleControllerChange);
    if (widget.autovalidateMode == AutovalidateMode.always) {
      _validationError = widget.validator?.call(_effectiveController.text);
    }
  }

  @override
  void didUpdateWidget(covariant UITextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.debounceDuration != widget.debounceDuration) {
      _debouncer.cancel();
    }

    if (oldWidget.obscureText != widget.obscureText) {
      _isObscured = widget.obscureText;
    }

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_handleControllerChange);
      if (oldWidget.controller == null) {
        _internalController?.removeListener(_handleControllerChange);
      }
      _effectiveController.addListener(_handleControllerChange);
    }

    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode?.removeListener(_handleFocusChange);
      if (oldWidget.focusNode == null) {
        _internalFocusNode?.removeListener(_handleFocusChange);
      }
      _effectiveFocusNode.addListener(_handleFocusChange);
    }
  }

  @override
  void dispose() {
    _debouncer.dispose();
    _effectiveFocusNode.removeListener(_handleFocusChange);
    _effectiveController.removeListener(_handleControllerChange);
    _internalController?.dispose();
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (!mounted) return;
    if (widget.autovalidateMode == AutovalidateMode.onUserInteraction &&
        !_effectiveFocusNode.hasFocus) {
      _validationError = widget.validator?.call(_effectiveController.text);
    }
    setState(() {});
  }

  void _handleControllerChange() {
    if (!mounted) return;
    if (widget.autovalidateMode == AutovalidateMode.always ||
        (widget.autovalidateMode == AutovalidateMode.onUserInteraction &&
            _validationError != null)) {
      _validationError = widget.validator?.call(_effectiveController.text);
    }
    setState(() {});
  }

  void _handleTextChanged(String value) {
    if (widget.autovalidateMode != AutovalidateMode.disabled) {
      _validationError = widget.validator?.call(value);
    }
    widget.onChanged?.call(value);

    if (widget.onDebouncedChanged != null) {
      _debouncer.run(() {
        if (mounted) {
          widget.onDebouncedChanged?.call(value);
        }
      }, overrideDuration: widget.debounceDuration);
    }
    setState(() {});
  }

  void _toggleObscure() {
    if (!widget.enabled) return;
    setState(() {
      _isObscured = !_isObscured;
    });
  }

  void _clearText() {
    if (!widget.enabled || widget.readOnly) return;
    _effectiveController.clear();
    _handleTextChanged('');
    if (!_effectiveFocusNode.hasFocus) {
      _effectiveFocusNode.requestFocus();
    }
  }

  UITextFieldState _resolveState(String? effectiveError) {
    if (!widget.enabled) return UITextFieldState.disabled;
    if (effectiveError != null && effectiveError.isNotEmpty) {
      return UITextFieldState.error;
    }
    if (_effectiveFocusNode.hasFocus) return UITextFieldState.focused;
    if (widget.readOnly) return UITextFieldState.readOnly;
    return UITextFieldState.idle;
  }

  Color _disabledBaseColor(UIKitTheme uiTheme) {
    return uiTheme.config.disabledColor ?? const Color(0xFF94A3B8);
  }

  Color _resolveBackgroundColor(UIKitTheme uiTheme, UITextFieldState state) {
    if (state == UITextFieldState.disabled) {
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

  Color _resolveBorderColor(UIKitTheme uiTheme, UITextFieldState state) {
    if (state == UITextFieldState.disabled) {
      return widget.preset.disabledColor ?? _disabledBaseColor(uiTheme);
    }
    if (state == UITextFieldState.error) {
      return widget.preset.errorColor ?? uiTheme.resolveError(context);
    }
    if (state == UITextFieldState.focused) {
      return widget.preset.focusedBorderColor ?? uiTheme.resolveFocus(context);
    }
    return widget.preset.borderColor ?? uiTheme.resolveBorder(context);
  }

  Decoration _buildDecoration(UIKitTheme uiTheme, UITextFieldState state) {
    final bgColor = _resolveBackgroundColor(uiTheme, state);
    final borderColor = _resolveBorderColor(uiTheme, state);
    final radiusValue = widget.preset.radius ?? uiTheme.resolveRadius(context);
    final width = state == UITextFieldState.focused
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
                  color: state == UITextFieldState.focused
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
          border: width > 0
              ? Border.all(color: borderColor, width: width)
              : null,
        );
    }
  }

  Color _resolveLabelColor(UIKitTheme uiTheme, UITextFieldState state) {
    if (state == UITextFieldState.disabled) {
      return _disabledBaseColor(uiTheme);
    }
    if (state == UITextFieldState.error) {
      return widget.preset.errorColor ?? uiTheme.resolveError(context);
    }
    if (state == UITextFieldState.focused) {
      return uiTheme.resolveFocus(context);
    }
    return const Color(0xFF1E293B);
  }

  Widget _buildTrailingControls(
    BuildContext context,
    UIKitTheme uiTheme,
    UITextFieldState state,
  ) {
    final children = <Widget>[];
    final iconColor = state == UITextFieldState.disabled
        ? _disabledBaseColor(uiTheme)
        : state == UITextFieldState.error
        ? uiTheme.resolveError(context)
        : state == UITextFieldState.focused
        ? uiTheme.resolveFocus(context)
        : const Color(0xFF64748B);

    if (widget.showClearButton &&
        widget.enabled &&
        !widget.readOnly &&
        _effectiveController.text.isNotEmpty) {
      children.add(
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _clearText,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child:
                widget.clearIcon ??
                IconTheme.merge(
                  data: IconThemeData(color: iconColor, size: 18),
                  child: const Text('×', style: TextStyle(fontSize: 18)),
                ),
          ),
        ),
      );
    }

    if (widget.enableObscureToggle) {
      final Widget toggleChild;
      if (_isObscured) {
        toggleChild =
            widget.obscureIcon ??
            (widget.useEyeIcon
                ? _PasswordEyeIcon(obscured: true, color: iconColor)
                : Text(
                    'Show',
                    style: TextStyle(
                      fontFamily: uiTheme.fontFamily,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: iconColor,
                    ),
                  ));
      } else {
        toggleChild =
            widget.visibleIcon ??
            (widget.useEyeIcon
                ? _PasswordEyeIcon(obscured: false, color: iconColor)
                : Text(
                    'Hide',
                    style: TextStyle(
                      fontFamily: uiTheme.fontFamily,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: iconColor,
                    ),
                  ));
      }

      children.add(
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.enabled ? _toggleObscure : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: toggleChild,
          ),
        ),
      );
    }

    if (widget.suffixBuilder != null) {
      children.add(
        widget.suffixBuilder!(
          context,
          state,
          _isObscured,
          _toggleObscure,
          _clearText,
        ),
      );
    }

    if (children.isEmpty) return const SizedBox.shrink();

    return Row(mainAxisSize: MainAxisSize.min, children: children);
  }

  @override
  Widget build(BuildContext context) {
    final uiTheme = UIScope.of(context);
    final effectiveError = widget.errorText ?? _validationError;
    final state = _resolveState(effectiveError);

    final hasText = _effectiveController.text.isNotEmpty;
    final isFocused = _effectiveFocusNode.hasFocus;
    final hasExplicitLabel = widget.label != null;
    final candidateFlowingText = widget.label ?? widget.hint;

    final useFlowingLabel =
        candidateFlowingText != null &&
        candidateFlowingText.isNotEmpty &&
        (widget.preset.flowingLabel ??
            (widget.preset.variant == UITextFieldVariant.flowing ||
                uiTheme.resolveFlowingLabel()));

    final hPad =
        widget.preset.horizontalPadding ?? uiTheme.config.horizontalPadding;
    final vPad =
        widget.preset.verticalPadding ?? uiTheme.config.verticalPadding;
    final configuredHeight =
        widget.preset.height ?? uiTheme.resolveFieldHeight();

    final baseTextStyle = uiTheme
        .resolveInputTextStyle(context)
        .copyWith(
          color: state == UITextFieldState.disabled
              ? _disabledBaseColor(uiTheme)
              : null,
        )
        .merge(widget.preset.textStyle);

    final baseHintStyle = uiTheme
        .resolveHintStyle(context)
        .copyWith(fontSize: baseTextStyle.fontSize)
        .merge(widget.preset.hintStyle);

    final labelColor = _resolveLabelColor(uiTheme, state);
    final resolvedLabelStyle = uiTheme
        .resolveLabelStyle(context)
        .copyWith(color: labelColor)
        .merge(widget.preset.labelStyle);

    final effectiveTextInputType =
        widget.keyboardType ??
        (widget.maxLines != 1 ? TextInputType.multiline : TextInputType.text);

    final effectiveFormatters = <TextInputFormatter>[
      ...?widget.inputFormatters,
      if (widget.maxLength != null)
        LengthLimitingTextInputFormatter(widget.maxLength),
    ];

    final textWidget = SizedBox(
      width: double.infinity,
      child: EditableText(
        controller: _effectiveController,
        focusNode: _effectiveFocusNode,
        style: baseTextStyle,
        cursorColor: uiTheme.resolveFocus(context),
        backgroundCursorColor: uiTheme.resolveBorder(context),
        selectionColor: uiTheme.resolveFocus(context).withValues(alpha: 0.22),
        showCursor: widget.enabled && !widget.readOnly,
        readOnly: widget.readOnly || !widget.enabled,
        autofocus: widget.autofocus,
        obscureText: _isObscured,
        maxLines: widget.maxLines,
        minLines: widget.minLines,
        keyboardType: effectiveTextInputType,
        textInputAction: widget.textInputAction,
        textCapitalization: widget.textCapitalization,
        textAlign: widget.textAlign,
        inputFormatters: effectiveFormatters,
        autofillHints: widget.autofillHints,
        onChanged: _handleTextChanged,
        onSubmitted: widget.onSubmitted,
        onTapOutside: (_) {
          if (_effectiveFocusNode.hasFocus) {
            _effectiveFocusNode.unfocus();
          }
        },
      ),
    );

    final prefixSlot = widget.prefixBuilder?.call(
      context,
      state,
      _isObscured,
      _toggleObscure,
      _clearText,
    );

    final trailingSlot = _buildTrailingControls(context, uiTheme, state);

    final Widget wrappedField;
    if (useFlowingLabel) {
      final flowingText = candidateFlowingText;
      final isFloated = isFocused || hasText;
      final floatedFontSize =
          (resolvedLabelStyle.fontSize ?? 12.0) *
          uiTheme.config.flowingLabelScale;
      final idleFontSize =
          baseHintStyle.fontSize ?? resolvedLabelStyle.fontSize ?? 14.0;
      final hasBorderLine =
          widget.preset.variant == UITextFieldVariant.outlined ||
          widget.preset.variant == UITextFieldVariant.filled ||
          widget.preset.borderWidth > 0;

      final showSecondaryHint =
          hasExplicitLabel &&
          widget.hint != null &&
          widget.hint!.isNotEmpty &&
          widget.hint != widget.label &&
          isFloated &&
          !hasText;

      final fieldHeight = configuredHeight ?? 52.0;
      final topBorderHeadroom = (floatedFontSize * 0.65).clamp(8.0, 12.0);

      Widget innerBox = Container(
        padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
        decoration: _buildDecoration(uiTheme, state),
        child: Row(
          children: [
            if (prefixSlot != null) ...[prefixSlot, const SizedBox(width: 8)],
            Expanded(
              child: Stack(
                alignment: AlignmentDirectional.centerStart,
                children: [
                  if (showSecondaryHint)
                    IgnorePointer(
                      child: Text(
                        widget.hint!,
                        style: baseHintStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  textWidget,
                ],
              ),
            ),
            if (trailingSlot is! SizedBox) ...[
              const SizedBox(width: 6),
              trailingSlot,
            ],
          ],
        ),
      );

      if (widget.maxLines == 1) {
        innerBox = SizedBox(height: fieldHeight, child: innerBox);
      } else {
        innerBox = ConstrainedBox(
          constraints: BoxConstraints(minHeight: fieldHeight),
          child: innerBox,
        );
      }

      final labelTextWidget = AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        style: resolvedLabelStyle.copyWith(
          fontSize: isFloated ? floatedFontSize : idleFontSize,
          fontWeight: isFloated
              ? (resolvedLabelStyle.fontWeight ?? FontWeight.w600)
              : FontWeight.w400,
          color: isFloated ? labelColor : const Color(0xFF94A3B8),
        ),
        child: Text(flowingText, maxLines: 1, overflow: TextOverflow.ellipsis),
      );

      // Center the floated label vertically right over the top border line
      // of `innerBox` (located at `topBorderHeadroom`).
      final restingTop =
          topBorderHeadroom +
          ((fieldHeight - idleFontSize) / 2).clamp(8.0, 28.0);
      final labelLeft = hPad + (prefixSlot != null ? 24.0 : 0.0);

      final stackedField = SizedBox(
        height: widget.maxLines == 1 ? fieldHeight + topBorderHeadroom : null,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: topBorderHeadroom,
              left: 0,
              right: 0,
              bottom: widget.maxLines == 1 ? 0 : null,
              child: innerBox,
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOutCubic,
              top: isFloated ? topBorderHeadroom : restingTop,
              left: labelLeft,
              child: IgnorePointer(
                child: FractionalTranslation(
                  translation: isFloated ? const Offset(0, -0.5) : Offset.zero,
                  child: (isFloated && hasBorderLine)
                      ? ColoredBox(
                          color: const Color(0xFFFFFFFF),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 2.0,
                            ),
                            child: labelTextWidget,
                          ),
                        )
                      : labelTextWidget,
                ),
              ),
            ),
          ],
        ),
      );

      final tappableField = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (!widget.enabled) return;
          widget.onTap?.call();
          if (!_effectiveFocusNode.hasFocus) {
            _effectiveFocusNode.requestFocus();
          }
        },
        child: stackedField,
      );

      wrappedField = widget.containerBuilder != null
          ? widget.containerBuilder!(context, state, tappableField)
          : tappableField;
    } else {
      final inputArea = SizedBox(
        width: double.infinity,
        child: Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            if (widget.hint != null && !hasText)
              IgnorePointer(
                child: Text(
                  widget.hint!,
                  style: baseHintStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            textWidget,
          ],
        ),
      );

      Widget boxContent = Container(
        padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
        decoration: _buildDecoration(uiTheme, state),
        child: Row(
          children: [
            if (prefixSlot != null) ...[prefixSlot, const SizedBox(width: 8)],
            Expanded(child: inputArea),
            if (trailingSlot is! SizedBox) ...[
              const SizedBox(width: 6),
              trailingSlot,
            ],
          ],
        ),
      );

      if (configuredHeight != null) {
        boxContent = widget.maxLines == 1
            ? SizedBox(height: configuredHeight, child: boxContent)
            : ConstrainedBox(
                constraints: BoxConstraints(minHeight: configuredHeight),
                child: boxContent,
              );
      }

      final inputRow = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (!widget.enabled) return;
          widget.onTap?.call();
          if (!_effectiveFocusNode.hasFocus) {
            _effectiveFocusNode.requestFocus();
          }
        },
        child: boxContent,
      );

      wrappedField = widget.containerBuilder != null
          ? widget.containerBuilder!(context, state, inputRow)
          : inputRow;
    }

    final supportingText = effectiveError != null && effectiveError.isNotEmpty
        ? (widget.errorBuilder != null
              ? widget.errorBuilder!(context, effectiveError, state)
              : Text(
                  effectiveError,
                  style: uiTheme
                      .resolveErrorStyle(context)
                      .copyWith(
                        color:
                            widget.preset.errorColor ??
                            uiTheme.resolveError(context),
                      )
                      .merge(widget.preset.errorStyle),
                ))
        : (widget.helperText != null
              ? Text(
                  widget.helperText!,
                  style: TextStyle(
                    fontFamily: uiTheme.fontFamily,
                    fontSize: 12,
                    color: const Color(0xFF64748B),
                  ),
                )
              : null);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.label != null && !useFlowingLabel) ...[
          Text(widget.label!, style: resolvedLabelStyle),
          const SizedBox(height: 6),
        ],
        wrappedField,
        if (supportingText != null) ...[
          const SizedBox(height: 5),
          supportingText,
        ],
      ],
    );
  }
}
