import 'dart:async';

import 'package:flutter/foundation.dart';

/// Reusable timer wrapper for debouncing rapid callbacks such as search queries
/// or field changes, with safe cleanup on disposal.
class UIDebouncer {
  /// Constructor to initialize the form controller
  UIDebouncer({this.duration = const Duration(milliseconds: 300)});

  /// Variable initialization
  final Duration duration;
  Timer? _timer;

  /// Getter to get the value of isActive
  bool get isActive => _timer?.isActive ?? false;

  /// To run the debouncer which reset the timer
  void run(VoidCallback action, {Duration? overrideDuration}) {
    _timer?.cancel();
    _timer = Timer(overrideDuration ?? duration, action);
  }

  /// To cancel the debounce time
  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  /// To dispose the debounce
  void dispose() {
    cancel();
  }
}
