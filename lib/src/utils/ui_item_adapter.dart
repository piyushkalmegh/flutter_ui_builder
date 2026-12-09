import 'package:flutter/widgets.dart';

/// Bridges an API model [T] with UI display labels and server/form values [V]
/// without requiring Material or Cupertino packages.
class UIItemAdapter<T, V> {
  /// Constructor to initialize the values
  const UIItemAdapter({
    required this.labelOf,
    required this.valueOf,
    this.idOf,
    this.searchTextOf,
    this.enabledOf,
    this.subtitleBuilder,
  });

  /// Variable initialization
  final String Function(T item) labelOf;
  final V Function(T item) valueOf;
  final Object? Function(T item)? idOf;
  final String Function(T item)? searchTextOf;
  final bool Function(T item)? enabledOf;
  final Widget Function(BuildContext context, T item)? subtitleBuilder;

  /// Object identifier
  Object? identityOf(T item) => idOf != null ? idOf!(item) : valueOf(item);

  /// To search
  String searchableString(T item) {
    if (searchTextOf != null) return searchTextOf!(item);
    return labelOf(item);
  }

  ///
  V? findValueByIdentity(List<T> items, Object? targetId) {
    for (final item in items) {
      if (identityOf(item) == targetId) {
        return valueOf(item);
      }
    }
    return null;
  }

  ///
  T? findItemByValue(List<T> items, V? targetValue) {
    if (targetValue == null) return null;
    for (final item in items) {
      if (valueOf(item) == targetValue) {
        return item;
      }
    }
    return null;
  }

  ///
  List<V> mapSelectedValues(List<T> selectedItems) {
    return [for (final item in selectedItems) valueOf(item)];
  }
}
