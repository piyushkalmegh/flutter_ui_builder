import 'package:flutter/widgets.dart';

import 'ui_platform_mode.dart';

@immutable
class UIThemeConfig {
  const UIThemeConfig({
    this.platformMode = UIPlatformMode.adaptive,
    this.primaryColor,
    this.secondaryColor,
    this.surfaceColor,
    this.borderColor,
    this.focusColor,
    this.errorColor,
    this.disabledColor,
    this.fontFamily,
    this.labelStyle,
    this.inputTextStyle,
    this.hintStyle,
    this.errorStyle,
    this.radius = 10.0,
    this.horizontalPadding = 14.0,
    this.verticalPadding = 12.0,
    this.fieldHeight,
    this.flowingLabel = false,
    this.flowingLabelScale = 0.78,
  });

  final UIPlatformMode platformMode;
  final Color? primaryColor;
  final Color? secondaryColor;
  final Color? surfaceColor;
  final Color? borderColor;
  final Color? focusColor;
  final Color? errorColor;
  final Color? disabledColor;
  final String? fontFamily;
  final TextStyle? labelStyle;
  final TextStyle? inputTextStyle;
  final TextStyle? hintStyle;
  final TextStyle? errorStyle;
  final double radius;
  final double horizontalPadding;
  final double verticalPadding;
  final double? fieldHeight;
  final bool flowingLabel;
  final double flowingLabelScale;

  UIThemeConfig copyWith({
    UIPlatformMode? platformMode,
    Color? primaryColor,
    Color? secondaryColor,
    Color? surfaceColor,
    Color? borderColor,
    Color? focusColor,
    Color? errorColor,
    Color? disabledColor,
    String? fontFamily,
    TextStyle? labelStyle,
    TextStyle? inputTextStyle,
    TextStyle? hintStyle,
    TextStyle? errorStyle,
    double? radius,
    double? horizontalPadding,
    double? verticalPadding,
    double? fieldHeight,
    bool? flowingLabel,
    double? flowingLabelScale,
  }) {
    return UIThemeConfig(
      platformMode: platformMode ?? this.platformMode,
      primaryColor: primaryColor ?? this.primaryColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      surfaceColor: surfaceColor ?? this.surfaceColor,
      borderColor: borderColor ?? this.borderColor,
      focusColor: focusColor ?? this.focusColor,
      errorColor: errorColor ?? this.errorColor,
      disabledColor: disabledColor ?? this.disabledColor,
      fontFamily: fontFamily ?? this.fontFamily,
      labelStyle: labelStyle ?? this.labelStyle,
      inputTextStyle: inputTextStyle ?? this.inputTextStyle,
      hintStyle: hintStyle ?? this.hintStyle,
      errorStyle: errorStyle ?? this.errorStyle,
      radius: radius ?? this.radius,
      horizontalPadding: horizontalPadding ?? this.horizontalPadding,
      verticalPadding: verticalPadding ?? this.verticalPadding,
      fieldHeight: fieldHeight ?? this.fieldHeight,
      flowingLabel: flowingLabel ?? this.flowingLabel,
      flowingLabelScale: flowingLabelScale ?? this.flowingLabelScale,
    );
  }

  static double? _lerpNullableDouble(double? a, double? b, double t) {
    if (a == null && b == null) return null;
    final start = a ?? b!;
    final end = b ?? a!;
    return start + (end - start) * t;
  }

  static UIThemeConfig lerp(UIThemeConfig a, UIThemeConfig b, double t) {
    return UIThemeConfig(
      platformMode: t < 0.5 ? a.platformMode : b.platformMode,
      primaryColor: Color.lerp(a.primaryColor, b.primaryColor, t),
      secondaryColor: Color.lerp(a.secondaryColor, b.secondaryColor, t),
      surfaceColor: Color.lerp(a.surfaceColor, b.surfaceColor, t),
      borderColor: Color.lerp(a.borderColor, b.borderColor, t),
      focusColor: Color.lerp(a.focusColor, b.focusColor, t),
      errorColor: Color.lerp(a.errorColor, b.errorColor, t),
      disabledColor: Color.lerp(a.disabledColor, b.disabledColor, t),
      fontFamily: t < 0.5 ? a.fontFamily : b.fontFamily,
      labelStyle: TextStyle.lerp(a.labelStyle, b.labelStyle, t),
      inputTextStyle: TextStyle.lerp(a.inputTextStyle, b.inputTextStyle, t),
      hintStyle: TextStyle.lerp(a.hintStyle, b.hintStyle, t),
      errorStyle: TextStyle.lerp(a.errorStyle, b.errorStyle, t),
      radius: a.radius + (b.radius - a.radius) * t,
      horizontalPadding:
          a.horizontalPadding + (b.horizontalPadding - a.horizontalPadding) * t,
      verticalPadding:
          a.verticalPadding + (b.verticalPadding - a.verticalPadding) * t,
      fieldHeight: _lerpNullableDouble(a.fieldHeight, b.fieldHeight, t),
      flowingLabel: t < 0.5 ? a.flowingLabel : b.flowingLabel,
      flowingLabelScale:
          a.flowingLabelScale + (b.flowingLabelScale - a.flowingLabelScale) * t,
    );
  }
}
