# flutter_ui_builder

A highly customizable Flutter UI component library designed to simplify UI development with minimal boilerplate. Build beautiful, reusable form fields and UI components with flexible styling, theming, and configuration options.

Designed for teams that want full control over design tokens, predictable form ergonomics, and clean separation between API models and UI widgets—without pulling in Material or Cupertino scaffold requirements.

> **Try It Live:** To inspect detailed control configurations and interactive scenarios, check the `main.dart` file in the project (`example/lib/main.dart`) and run it.
>
> **Feedback & Issues:** This is an initial `0.0.1` release—if you run into any issues, report them immediately. Even if you have suggestions or requested changes in mind, still raise a ticket for them.

---
## Features

* **Zero External Dependencies:** Built exclusively with `flutter/widgets.dart` and `flutter/services.dart`.
* **Token-Based Subtree Theming (`UIScope`):** Configure colors, radii, padding, field heights, typography, and flowing labels once and override per widget.
* **Complete Form Primitive Suite:**
    * `UIText` & `UITextField`
    * `UIDropdown<T>` & `UIMultiDropdown<T>`
    * `UICheckbox` & `UICheckboxGroup<T>`
    * `UIRadio` & `UIRadioGroup<T>`
    * `UISwitch`
    * `UIButton` & `UIButtonRow`
    * `UIFieldLabel`

* **API POJO-to-Server Mapping (`UIItemAdapter<T, V>`):** Bind full API objects to groups and dropdowns while emitting server IDs or codes.
* **Form Freezing & Validation (`UIForm` & `UIFormController`):** Freeze all inputs during async submissions, prevent duplicate taps, and manage field-level validation errors in one place.
---
## Installation

Add `flutter_ui_builder` to your `pubspec.yaml`:

```yaml
dependencies:
  flutter_ui_builder: ^0.0.1
```

Import the package:

```dart
import 'package:flutter_ui_builder/flutter_ui_builder.dart';
```

---
## Quick Start

Wrap your widget subtree with `UIScope`, `Directionality`, and `Overlay` (required for dropdown overlays):

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_ui_builder/flutter_ui_builder.dart';

void main() {
  runApp(
    UIScope(
      config: const UIThemeConfig(
        primaryColor: Color(0xFF2563EB),
        surfaceColor: Color(0xFFFFFFFF),
        borderColor: Color(0xFFCBD5E1),
        errorColor: Color(0xFFDC2626),
        radius: 10.0,
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Overlay(
          initialEntries: [
            OverlayEntry(builder: (_) => const MyFormScreen()),
          ],
        ),
      ),
    ),
  );
}
```

--- 
## Core Workflows

### 1. API Model to Server Payload (`UIItemAdapter<T, V>`)

Keep your UI strongly typed over your API model (`T`) while binding and emitting backend IDs or codes (`V`):

```dart
class DepartmentItem {
  const DepartmentItem({
    required this.id,
    required this.code,
    required this.name,
  });

  final int id;
  final String code;
  final String name;
}

const departmentAdapter = UIItemAdapter<DepartmentItem, int>(
  labelOf: (d) => d.name,
  valueOf: (d) => d.id,
  idOf: (d) => d.code,
);

UICheckboxGroup.adapted<DepartmentItem, int>(
  groupLabel: 'Departments',
  items: departmentsFromApi,
  selectedValues: selectedDepartmentIds,
  adapter: departmentAdapter,
  onValuesChanged: (ids) => setState(() => selectedDepartmentIds = ids),
);
```

### 2. Form Freezing, Loading & Validation (`UIForm` + `UIFormController`)

```dart
final _form = UIFormController();

UIForm(
  controller: _form,
  child: ListenableBuilder(
    listenable: _form,
    builder: (context, _) {
      final canEdit = _form.isInteractive;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UITextField(
            controller: _nameController,
            label: 'Full Name',
            enabled: canEdit,
            errorText: _form.errorOf('name'),
            onChanged: (_) => _form.clearError('name'),
          ),
          const SizedBox(height: 16),
          UISwitch(
            sectionLabel: 'Security',
            label: 'Enable Two-Factor Authentication',
            labelPosition: UISwitchLabelPosition.leading,
            fullWidth: true,
            value: _twoFactorEnabled,
            enabled: canEdit,
            onChanged: (next) => setState(() => _twoFactorEnabled = next),
          ),
          const SizedBox(height: 20),
          UIButtonRow(
            equalWidth: true,
            spacing: 12,
            children: [
              UIButton(
                label: _form.isFrozen ? 'Unfreeze' : 'Freeze',
                variant: UIButtonVariant.outlined,
                expand: true,
                enabled: !_form.isSubmitting,
                onPressed: _form.toggleFrozen,
              ),
              UIButton(
                label: 'Submit',
                expand: true,
                enabled: !_form.isFrozen,
                loading: _form.isSubmitting,
                loadingText: 'Submitting...',
                onPressed: () => _form.runSubmit(
                  validators: {
                    'name': () => _nameController.text.trim().isEmpty
                        ? 'Full name is required'
                        : null,
                  },
                  action: () async {
                    await saveToServer();
                  },
                  successMessage: 'Saved successfully.',
                ),
              ),
            ],
          ),
        ],
      );
    },
  ),
);
```

---

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---