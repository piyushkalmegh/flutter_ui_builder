import 'dart:async';

import 'package:flutter/foundation.dart';

/// Reusable timer wrapper for debouncing rapid callbacks such as search queries
/// or field changes, with safe cleanup on disposal.
class UIDebouncer {
  UIDebouncer({this.duration = const Duration(milliseconds: 300)});

  final Duration duration;
  Timer? _timer;

  bool get isActive => _timer?.isActive ?? false;

  void run(VoidCallback action, {Duration? overrideDuration}) {
    _timer?.cancel();
    _timer = Timer(overrideDuration ?? duration, action);
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    cancel();
  }
}
