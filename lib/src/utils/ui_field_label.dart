import 'package:flutter/widgets.dart';

import '../theme/ui_scope.dart';

/// This is a common class for labels used in all other components
class UIFieldLabel extends StatelessWidget {
  /// Constructor to initialize the values
  const UIFieldLabel({
    super.key,
    this.text,
    this.builder,
    this.required = false,
    this.enabled = true,
    this.hasError = false,
    this.style,
  });

  /// Variable initialization
  final String? text;
  final WidgetBuilder? builder;
  final bool required;
  final bool enabled;
  final bool hasError;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    if (builder != null) {
      return builder!(context);
    }
    if (text == null || text!.isEmpty) {
      return const SizedBox.shrink();
    }

    final uiTheme = UIScope.of(context);
    final baseStyle = uiTheme.resolveLabelStyle(context).merge(style);
    final errorColor = uiTheme.resolveError(context);
    final disabledColor =
        uiTheme.config.disabledColor ?? const Color(0xFF94A3B8);

    final effectiveColor = !enabled
        ? disabledColor
        : hasError
        ? errorColor
        : baseStyle.color;

    if (!required) {
      return Text(text!, style: baseStyle.copyWith(color: effectiveColor));
    }

    return RichText(
      text: TextSpan(
        text: text!,
        style: baseStyle.copyWith(color: effectiveColor),
        children: [
          TextSpan(
            text: ' *',
            style: baseStyle.copyWith(
              color: enabled ? errorColor : disabledColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
