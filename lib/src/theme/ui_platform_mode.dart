import 'package:flutter/foundation.dart';

/// Controls how `flutter_ui_builder` resolves platform-specific defaults.
enum UIPlatformMode {
  /// Automatically uses Cupertino conventions on iOS/macOS and Material
  /// conventions elsewhere.
  adaptive,

  /// Forces Material styling regardless of the current host platform.
  material,

  /// Forces Cupertino styling regardless of the current host platform.
  cupertino,
}

extension UIPlatformModeX on UIPlatformMode {
  /// Returns `true` when this mode resolves to Cupertino styling for [platform].
  bool resolvesToCupertino(TargetPlatform platform) {
    switch (this) {
      case UIPlatformMode.cupertino:
        return true;
      case UIPlatformMode.material:
        return false;
      case UIPlatformMode.adaptive:
        return platform == TargetPlatform.iOS ||
            platform == TargetPlatform.macOS;
    }
  }

  /// Returns `true` when this mode resolves to Material styling for [platform].
  bool resolvesToMaterial(TargetPlatform platform) {
    return !resolvesToCupertino(platform);
  }
}
