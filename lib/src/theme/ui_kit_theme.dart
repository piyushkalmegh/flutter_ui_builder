import 'package:flutter/material.dart';

import 'ui_platform_mode.dart';
import 'ui_theme_config.dart';

@immutable
class UIKitTheme {
  const UIKitTheme({this.config = const UIThemeConfig()});

  factory UIKitTheme.fromConfig(UIThemeConfig config) {
    return UIKitTheme(config: config);
  }

  final UIThemeConfig config;

  String? get fontFamily => config.fontFamily;

  Color? get secondaryColor => config.secondaryColor;

  double? get fieldHeight => config.fieldHeight;

  bool get flowingLabel => config.flowingLabel;

  bool isCupertino(BuildContext context) {
    final platform = Theme.of(context).platform;
    return config.platformMode.resolvesToCupertino(platform);
  }

  TextStyle _applyFontFamily(TextStyle style) {
    if (config.fontFamily == null || style.fontFamily != null) {
      return style;
    }
    return style.copyWith(fontFamily: config.fontFamily);
  }

  Color resolvePrimary(BuildContext context) {
    if (config.primaryColor != null) return config.primaryColor!;
    return isCupertino(context)
        ? const Color(0xFF007AFF)
        : const Color(0xFF2563EB);
  }

  Color resolveSecondary(BuildContext context) {
    if (config.secondaryColor != null) return config.secondaryColor!;
    return isCupertino(context)
        ? const Color(0xFF5856D6)
        : const Color(0xFF4F46E5);
  }

  Color resolveFocus(BuildContext context) {
    return config.focusColor ?? resolvePrimary(context);
  }

  Color resolveBorder(BuildContext context) {
    if (config.borderColor != null) return config.borderColor!;
    return isCupertino(context)
        ? const Color(0xFFD1D1D6)
        : const Color(0xFFCBD5E1);
  }

  Color resolveSurface(BuildContext context) {
    if (config.surfaceColor != null) return config.surfaceColor!;
    return const Color(0xFFFFFFFF);
  }

  Color resolveError(BuildContext context) {
    if (config.errorColor != null) return config.errorColor!;
    return isCupertino(context)
        ? const Color(0xFFFF3B30)
        : const Color(0xFFDC2626);
  }

  Color resolveDisabled(BuildContext context) {
    if (config.disabledColor != null) return config.disabledColor!;
    return const Color(0xFF94A3B8);
  }

  double resolveRadius(BuildContext context) {
    if (isCupertino(context) && config.radius > 8.0) return 8.0;
    return config.radius;
  }

  double? resolveFieldHeight() => config.fieldHeight;

  bool resolveFlowingLabel() => config.flowingLabel;

  TextStyle resolveLabelStyle(BuildContext context) {
    final base = TextStyle(
      fontFamily: config.fontFamily,
      fontSize: isCupertino(context) ? 13 : 12.5,
      fontWeight: FontWeight.w600,
      color: const Color(0xFF1E293B),
    );
    if (config.labelStyle == null) return base;
    return _applyFontFamily(base.merge(config.labelStyle));
  }

  TextStyle resolveInputTextStyle(BuildContext context) {
    final base = TextStyle(
      fontFamily: config.fontFamily,
      fontSize: isCupertino(context) ? 15 : 14,
      fontWeight: FontWeight.w400,
      color: const Color(0xFF0F172A),
    );
    if (config.inputTextStyle == null) return base;
    return _applyFontFamily(base.merge(config.inputTextStyle));
  }

  TextStyle resolveHintStyle(BuildContext context) {
    final inputFontSize = resolveInputTextStyle(context).fontSize;
    final base = TextStyle(
      fontFamily: config.fontFamily,
      fontSize: inputFontSize,
      fontWeight: FontWeight.w400,
      color: const Color(0xFF94A3B8),
    );
    if (config.hintStyle == null) return base;
    return _applyFontFamily(base.merge(config.hintStyle));
  }

  TextStyle resolveErrorStyle(BuildContext context) {
    final base = TextStyle(
      fontFamily: config.fontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: resolveError(context),
    );
    if (config.errorStyle == null) return base;
    return _applyFontFamily(base.merge(config.errorStyle));
  }

  UIKitTheme withOverrides({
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
    return UIKitTheme(
      config: config.copyWith(
        platformMode: platformMode,
        primaryColor: primaryColor,
        secondaryColor: secondaryColor,
        surfaceColor: surfaceColor,
        borderColor: borderColor,
        focusColor: focusColor,
        errorColor: errorColor,
        disabledColor: disabledColor,
        fontFamily: fontFamily,
        labelStyle: labelStyle,
        inputTextStyle: inputTextStyle,
        hintStyle: hintStyle,
        errorStyle: errorStyle,
        radius: radius,
        horizontalPadding: horizontalPadding,
        verticalPadding: verticalPadding,
        fieldHeight: fieldHeight,
        flowingLabel: flowingLabel,
        flowingLabelScale: flowingLabelScale,
      ),
    );
  }

  UIKitTheme copyWith({UIThemeConfig? config}) {
    return UIKitTheme(config: config ?? this.config);
  }

  static UIKitTheme lerp(UIKitTheme a, UIKitTheme b, double t) {
    return UIKitTheme(config: UIThemeConfig.lerp(a.config, b.config, t));
  }
}
