## 0.0.1

* **Initial Preview Release**
* **Theming Core (`UIScope`, `UIKitTheme`, `UIThemeConfig`, `UIPlatformMode`):**
    * Inherited subtree token propagation without requiring `MaterialApp` or `CupertinoApp`.
    * Built-in presets (`.outlined()`, `.filled()`, `.underlined()`, `.minimal()`, `.flowing()`) and adaptive/platform overrides.
* **Typography (`UIText`):**
    * Semantic variants (`display`, `title`, `body`, `caption`), inline substring highlights (`UITextHighlight`), and expandable `Show more` / `Show less` toggles with configurable alignment.
* **Text Input (`UITextField`):**
    * Full `TextEditingController`, `FocusNode`, `TextInputFormatter`, and keyboard action support.
    * Built-in clear button, password obscure toggle (eye icon or text), flowing labels, and idle/focused/error/disabled states.
* **Dropdowns (`UIDropdown<T>`, `UIMultiDropdown<T>`):**
    * Overlay-anchored single and multi-select dropdowns with client/custom search filtering, Select All, custom selected-value builders, and keyboard/outside-tap dismissal.
* **Selection Controls (`UICheckbox`, `UICheckboxGroup<T>`, `UIRadio<T>`, `UIRadioGroup<T>`, `UISwitch`):**
    * Custom-painted indicators built strictly on `flutter/widgets.dart` and `flutter/services.dart`.
    * Standardized top-level `UIFieldLabel` headers with required indicators (`*`), `vertical`/`horizontal`/`wrap` group layouts, Select All / Clear All actions, tristate checkbox support, and `fullWidth` switch rows.
* **Actions (`UIButton`, `UIButtonRow`):**
    * `filled`, `outlined`, `text`, and `ghost` variants with `small`/`medium`/`large` sizes, async loading spinner + `loadingText`, leading/trailing builders, and equal-width button rows.
* **Data Mapping & Form State (`UIItemAdapter<T, V>`, `UIForm`, `UIFormController`):**
    * Decouples API domain models (`T`) from display labels and server payloads (`V`).
    * Centralized form freezing (`isFrozen`), async submit guarding (`runSubmit`), and per-field or form-level validation errors.