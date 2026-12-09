import 'package:flutter/widgets.dart';

/// Lightweight form state controller that manages freezing, async loading,
/// and per-field or form-level validation errors without Material/Cupertino.
class UIFormController extends ChangeNotifier {
  /// Constructor to initialize the form controller
  UIFormController({
    Map<String, String?> initialErrors = const {},
    bool initialFrozen = false,
    bool initialSubmitting = false,
  }) : _errors = Map<String, String?>.from({
         for (final entry in initialErrors.entries)
           if (entry.value != null && entry.value!.isNotEmpty)
             entry.key: entry.value,
       }),
       _isFrozen = initialFrozen,
       _isSubmitting = initialSubmitting;

  final Map<String, String?> _errors;
  bool _isFrozen;
  bool _isSubmitting;
  String? _formMessage;
  bool _isFormError = false;

  /// Getter to get the value that the form is frozen or not
  bool get isFrozen => _isFrozen;

  /// Getter to get the value that the form is in submitting mode
  bool get isSubmitting => _isSubmitting;

  /// True only when the form is neither frozen nor currently submitting.
  bool get isInteractive => !_isFrozen && !_isSubmitting;

  /// Getter to get the value that the form has any errors
  bool get hasErrors =>
      _errors.isNotEmpty || (_isFormError && _formMessage != null);

  /// Getter to get the value of message
  String? get formMessage => _formMessage;

  /// Getter to get the value that the form has any errors
  bool get isFormError => _isFormError;

  /// Getter to get the value that the form has any errors
  Map<String, String?> get errors => Map<String, String?>.unmodifiable(_errors);

  /// Returns the current validation error message for [fieldKey], if any.
  String? errorOf(String fieldKey) => _errors[fieldKey];

  /// To set the complete form is frozen
  void setFrozen(bool frozen) {
    if (_isFrozen == frozen) return;
    _isFrozen = frozen;
    notifyListeners();
  }

  /// Change the value of form frozen
  void toggleFrozen() => setFrozen(!_isFrozen);

  /// To set that form is submitting
  void setSubmitting(bool submitting) {
    if (_isSubmitting == submitting) return;
    _isSubmitting = submitting;
    notifyListeners();
  }

  /// To set the error for the form components
  void setError(String fieldKey, String? message) {
    final next = (message == null || message.isEmpty) ? null : message;
    final prev = _errors[fieldKey];
    if (prev == next) return;

    if (next == null) {
      _errors.remove(fieldKey);
    } else {
      _errors[fieldKey] = next;
    }
    notifyListeners();
  }

  /// Clears any validation error stored for [fieldKey].
  void clearError(String fieldKey) => setError(fieldKey, null);

  /// To set the multiple errors for the form components
  void setErrors(Map<String, String?> errors, {String? formError}) {
    _errors
      ..clear()
      ..addEntries(
        errors.entries
            .where((e) => e.value != null && e.value!.isNotEmpty)
            .map((e) => MapEntry(e.key, e.value!)),
      );
    if (formError != null && formError.isNotEmpty) {
      _formMessage = formError;
      _isFormError = true;
    }
    notifyListeners();
  }

  /// Toggles manual form freeze state while not actively submitting.
  void clearAllErrors() {
    final hadFieldErrors = _errors.isNotEmpty;
    final hadFormMsg = _formMessage != null;
    if (!hadFieldErrors && !hadFormMsg) return;
    _errors.clear();
    _formMessage = null;
    _isFormError = false;
    notifyListeners();
  }

  /// This sets the messages if have any errors on the screen
  void setFormMessage(String? message, {bool isError = false}) {
    final normalized = (message == null || message.isEmpty) ? null : message;
    if (_formMessage == normalized && _isFormError == isError) return;
    _formMessage = normalized;
    _isFormError = normalized != null && isError;
    notifyListeners();
  }

  /// Runs a synchronous or asynchronous validator map. Returns `true` if valid.
  bool validate(Map<String, String? Function()> validators) {
    final nextErrors = <String, String?>{};
    for (final entry in validators.entries) {
      final err = entry.value();
      if (err != null && err.isNotEmpty) {
        nextErrors[entry.key] = err;
      }
    }

    _errors
      ..clear()
      ..addAll(nextErrors);

    if (_errors.isNotEmpty) {
      _formMessage = 'Please fix the highlighted fields before continuing.';
      _isFormError = true;
      notifyListeners();
      return false;
    }

    _formMessage = null;
    _isFormError = false;
    notifyListeners();
    return true;
  }

  /// Guards an async submission so concurrent taps are ignored and loading
  /// automatically resets in `finally`.
  Future<T?> runSubmit<T>({
    Map<String, String? Function()>? validators,
    required Future<T> Function() action,
    String? successMessage,
    String Function(Object error)? errorMessageBuilder,
  }) async {
    if (_isSubmitting || _isFrozen) return null;

    if (validators != null && !validate(validators)) {
      return null;
    }

    _isSubmitting = true;
    _formMessage = null;
    _isFormError = false;
    notifyListeners();

    try {
      final result = await action();
      if (successMessage != null) {
        _formMessage = successMessage;
        _isFormError = false;
      }
      return result;
    } catch (error) {
      _formMessage = errorMessageBuilder != null
          ? errorMessageBuilder(error)
          : 'Action failed. Please try again.';
      _isFormError = true;
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}

/// Scope + reactive wrapper that rebuilds form children whenever [controller]
/// changes and exposes [UIForm.of(context)] for nested controls.
class UIForm extends InheritedNotifier<UIFormController> {
  /// Constructor to initialize the form
  const UIForm({
    super.key,
    required UIFormController controller,
    required super.child,
  }) : super(notifier: controller);

  /// Use this to set context of Form for that screen
  static UIFormController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<UIForm>();
    assert(scope != null, 'No UIForm found in widget tree.');
    return scope!.notifier!;
  }

  /// Use this to set context of Form for that screen in case of not surety
  static UIFormController? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<UIForm>()?.notifier;
  }
}
