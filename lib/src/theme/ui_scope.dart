import 'package:flutter/widgets.dart';
import 'ui_kit_theme.dart';
import 'ui_platform_mode.dart';
import 'ui_theme_config.dart';

class _UIKitInheritedScope extends InheritedWidget {
  const _UIKitInheritedScope({
    required this.theme,
    required super.child,
  });

  final UIKitTheme theme;

  @override
  bool updateShouldNotify(_UIKitInheritedScope oldWidget) {
    return oldWidget.theme != theme;
  }
}

class UIScope extends StatelessWidget {
  const UIScope({
    super.key,
    required this.child,
    this.config,
    this.platformMode,
    this.primaryColor,
    this.secondaryColor,
    this.surfaceColor,
    this.borderColor,
    this.focusColor,
    this.errorColor,
    this.disabledColor,
    this.radius,
    this.horizontalPadding,
    this.verticalPadding,
  });

  final Widget child;
  final UIThemeConfig? config;
  final UIPlatformMode? platformMode;
  final Color? primaryColor;
  final Color? secondaryColor;
  final Color? surfaceColor;
  final Color? borderColor;
  final Color? focusColor;
  final Color? errorColor;
  final Color? disabledColor;
  final double? radius;
  final double? horizontalPadding;
  final double? verticalPadding;

  /// Resolves the nearest [UIKitTheme] from an ancestor [UIScope],
  /// falling back to a default [UIKitTheme] if none is present.
  static UIKitTheme of(BuildContext context) {
    final scope =
    context.dependOnInheritedWidgetOfExactType<_UIKitInheritedScope>();
    return scope?.theme ?? const UIKitTheme();
  }

  /// Resolves the nearest [UIKitTheme] without registering a dependency,
  /// or returns `null` if no ancestor [UIScope] exists.
  static UIKitTheme? maybeOf(BuildContext context) {
    final element =
    context.getElementForInheritedWidgetOfExactType<_UIKitInheritedScope>();
    final widget = element?.widget;
    return widget is _UIKitInheritedScope ? widget.theme : null;
  }

  @override
  Widget build(BuildContext context) {
    final parentTheme = of(context);

    final baseTheme =
    config != null ? UIKitTheme.fromConfig(config!) : parentTheme;

    final resolvedTheme = baseTheme.withOverrides(
      platformMode: platformMode,
      primaryColor: primaryColor,
      secondaryColor: secondaryColor,
      surfaceColor: surfaceColor,
      borderColor: borderColor,
      focusColor: focusColor,
      errorColor: errorColor,
      disabledColor: disabledColor,
      radius: radius,
      horizontalPadding: horizontalPadding,
      verticalPadding: verticalPadding,
    );

    return _UIKitInheritedScope(
      theme: resolvedTheme,
      child: child,
    );
  }
}
