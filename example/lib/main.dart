import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_ui_builder/flutter_ui_builder.dart';

void main() {
  runApp(const FlutterUIBuilderExampleApp());
}

enum DemoThemePreset { oceanOutlined, emeraldFlowing, amberWarm }

class CityOption {
  const CityOption({
    required this.code,
    required this.name,
    required this.region,
    this.isActive = true,
  });

  final String code;
  final String name;
  final String region;
  final bool isActive;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CityOption &&
          runtimeType == other.runtimeType &&
          code == other.code;

  @override
  int get hashCode => code.hashCode;
}

class DepartmentItem {
  const DepartmentItem({
    required this.deptId,
    required this.code,
    required this.name,
    required this.tier,
    this.enabled = true,
  });

  final int deptId;
  final String code;
  final String name;
  final String tier;
  final bool enabled;
}

class PriorityOption {
  const PriorityOption({
    required this.code,
    required this.title,
    required this.sla,
    this.enabled = true,
  });

  final String code;
  final String title;
  final String sla;
  final bool enabled;
}

const List<CityOption> _sampleCities = [
  CityOption(code: 'PNQ', name: 'Pune', region: 'Maharashtra'),
  CityOption(code: 'BLR', name: 'Bengaluru', region: 'Karnataka'),
  CityOption(code: 'MUM', name: 'Mumbai', region: 'Maharashtra'),
  CityOption(code: 'HYD', name: 'Hyderabad', region: 'Telangana'),
  CityOption(code: 'DEL', name: 'New Delhi', region: 'Delhi NCR'),
  CityOption(
    code: 'CHN',
    name: 'Chennai',
    region: 'Tamil Nadu',
    isActive: false,
  ),
];

class DemoThemeSpec {
  const DemoThemeSpec({
    required this.preset,
    required this.title,
    required this.backdropColor,
    required this.config,
  });

  final DemoThemePreset preset;
  final String title;
  final Color backdropColor;
  final UIThemeConfig config;
}

final Map<DemoThemePreset, DemoThemeSpec> _themeSpecs = {
  DemoThemePreset.oceanOutlined: const DemoThemeSpec(
    preset: DemoThemePreset.oceanOutlined,
    title: 'Ocean Outlined',
    backdropColor: Color(0xFFF1F5F9),
    config: UIThemeConfig(
      platformMode: UIPlatformMode.adaptive,
      primaryColor: Color(0xFF2563EB),
      secondaryColor: Color(0xFF0284C7),
      surfaceColor: Color(0xFFFFFFFF),
      borderColor: Color(0xFFCBD5E1),
      focusColor: Color(0xFF1D4ED8),
      errorColor: Color(0xFFDC2626),
      radius: 10.0,
      horizontalPadding: 14.0,
      verticalPadding: 12.0,
      fieldHeight: 48.0,
      flowingLabel: false,
      labelStyle: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      inputTextStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
    ),
  ),
  DemoThemePreset.emeraldFlowing: const DemoThemeSpec(
    preset: DemoThemePreset.emeraldFlowing,
    title: 'Emerald Flowing',
    backdropColor: Color(0xFFECFDF5),
    config: UIThemeConfig(
      platformMode: UIPlatformMode.cupertino,
      primaryColor: Color(0xFF059669),
      secondaryColor: Color(0xFF0D9488),
      surfaceColor: Color(0xFFFFFFFF),
      borderColor: Color(0xFFA7F3D0),
      focusColor: Color(0xFF047857),
      errorColor: Color(0xFFE11D48),
      radius: 16.0,
      horizontalPadding: 16.0,
      verticalPadding: 10.0,
      fieldHeight: 58.0,
      flowingLabel: true,
      flowingLabelScale: 0.76,
      labelStyle: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
      inputTextStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
    ),
  ),
  DemoThemePreset.amberWarm: const DemoThemeSpec(
    preset: DemoThemePreset.amberWarm,
    title: 'Amber Warm',
    backdropColor: Color(0xFFFFFBEB),
    config: UIThemeConfig(
      platformMode: UIPlatformMode.material,
      primaryColor: Color(0xFFD97706),
      secondaryColor: Color(0xFFB45309),
      surfaceColor: Color(0xFFFFFEFA),
      borderColor: Color(0xFFFDE68A),
      focusColor: Color(0xFFB45309),
      errorColor: Color(0xFFB91C1C),
      radius: 6.0,
      horizontalPadding: 12.0,
      verticalPadding: 14.0,
      fieldHeight: 52.0,
      flowingLabel: false,
      labelStyle: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
      ),
      inputTextStyle: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w400),
    ),
  ),
};

class FlutterUIBuilderExampleApp extends StatefulWidget {
  const FlutterUIBuilderExampleApp({super.key});

  @override
  State<FlutterUIBuilderExampleApp> createState() =>
      _FlutterUIBuilderExampleAppState();
}

class _FlutterUIBuilderExampleAppState
    extends State<FlutterUIBuilderExampleApp> {
  DemoThemePreset _activePreset = DemoThemePreset.oceanOutlined;

  void _selectPreset(DemoThemePreset preset) {
    if (_activePreset == preset) return;
    setState(() => _activePreset = preset);
  }

  void _cyclePreset() {
    final values = DemoThemePreset.values;
    final nextIndex = (values.indexOf(_activePreset) + 1) % values.length;
    setState(() => _activePreset = values[nextIndex]);
  }

  @override
  Widget build(BuildContext context) {
    final spec = _themeSpecs[_activePreset]!;

    return UIScope(
      config: spec.config,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Overlay(
          initialEntries: [
            OverlayEntry(
              builder: (_) => ShowcaseHomePage(
                activePreset: _activePreset,
                backdropColor: spec.backdropColor,
                onSelectPreset: _selectPreset,
                onCyclePreset: _cyclePreset,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ShowcaseHomePage extends StatefulWidget {
  const ShowcaseHomePage({
    super.key,
    required this.activePreset,
    required this.backdropColor,
    required this.onSelectPreset,
    required this.onCyclePreset,
  });

  final DemoThemePreset activePreset;
  final Color backdropColor;
  final ValueChanged<DemoThemePreset> onSelectPreset;
  final VoidCallback onCyclePreset;

  @override
  State<ShowcaseHomePage> createState() => _ShowcaseHomePageState();
}

class _ShowcaseHomePageState extends State<ShowcaseHomePage> {
  // Centralized form controller
  final UIFormController _formController = UIFormController();

  // Cluster 1: Text & Dropdowns
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final FocusNode _nameFocusNode = FocusNode();

  CityOption? _selectedCity = _sampleCities.first;
  List<CityOption> _selectedCities = [_sampleCities[0], _sampleCities[1]];

  // Cluster 2: Checkboxes & Adapter Multi-Selection
  bool _acceptTerms = false;
  bool? _tristateFlag;
  List<String> _selectedPermissions = ['Read', 'Write'];
  UICheckboxGroupLayout _checkboxLayout = UICheckboxGroupLayout.vertical;

  final List<DepartmentItem> apiDepartments = const [
    DepartmentItem(
      deptId: 101,
      code: 'ENG_CORE',
      name: 'Core Engineering',
      tier: 'Tier 1 • Platform',
    ),
    DepartmentItem(
      deptId: 102,
      code: 'QA_OPS',
      name: 'Quality Assurance',
      tier: 'Tier 1 • Reliability',
    ),
    DepartmentItem(
      deptId: 103,
      code: 'PROD_UI',
      name: 'Product Design',
      tier: 'Tier 2 • UX Systems',
    ),
    DepartmentItem(
      deptId: 104,
      code: 'SEC_AUDIT',
      name: 'Security Compliance',
      tier: 'Restricted • Admin Only',
      enabled: false,
    ),
  ];

  late final UIItemAdapter<DepartmentItem, int> departmentAdapter =
      UIItemAdapter<DepartmentItem, int>(
        labelOf: (dept) => dept.name,
        valueOf: (dept) => dept.deptId,
        idOf: (dept) => dept.code,
        searchTextOf: (dept) => '${dept.name} ${dept.code} ${dept.tier}',
        enabledOf: (dept) => dept.enabled,
        subtitleBuilder: (context, dept) => Text(
          '${dept.tier} (${dept.code})',
          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
        ),
      );

  List<DepartmentItem> _selectedDepartments = const [];
  List<int> _serverDepartmentIds = const [101];

  // Cluster 3: Radios & Adapter Single Selection
  String? _selectedPlan = 'standard';
  UIRadioGroupLayout _radioLayout = UIRadioGroupLayout.vertical;

  final List<PriorityOption> apiPriorities = const [
    PriorityOption(code: 'LOW', title: 'Low', sla: 'Response within 48h'),
    PriorityOption(code: 'MEDIUM', title: 'Medium', sla: 'Response within 12h'),
    PriorityOption(code: 'HIGH', title: 'High', sla: 'Response within 2h'),
    PriorityOption(
      code: 'CRITICAL',
      title: 'Critical (Pager)',
      sla: 'Immediate escalation',
      enabled: false,
    ),
  ];

  late final UIItemAdapter<PriorityOption, String> priorityAdapter =
      UIItemAdapter<PriorityOption, String>(
        labelOf: (option) => option.title,
        valueOf: (option) => option.code,
        idOf: (option) => option.code,
        searchTextOf: (option) =>
            '${option.title} ${option.code} ${option.sla}',
        enabledOf: (option) => option.enabled,
        subtitleBuilder: (context, option) => Text(
          option.sla,
          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
        ),
      );

  String? _selectedPriorityCode = 'HIGH';

  // Cluster 4: Switches & Submission Preview
  bool _twoFactorEnabled = true;
  bool _compactSwitchRow = false;
  bool _leadingSwitchLabel = true;

  final FocusNode _submitFocusNode = FocusNode();
  final bool _useCustomChildBuilder = false;
  String? _lastPayloadPreview;

  Map<String, String? Function()> get _validators => {
    'name': () =>
        _nameController.text.trim().isEmpty ? 'Full name is required' : null,
    'city': () => _selectedCity == null ? 'Primary city is required' : null,
    'permissions': () =>
        _selectedPermissions.isEmpty ? 'Select at least one permission' : null,
    'terms': () => !_acceptTerms ? 'You must accept terms to continue' : null,
    'plan': () => _selectedPlan == null ? 'Select a plan tier' : null,
    'priority': () =>
        _selectedPriorityCode == null ? 'Choose a priority' : null,
    'twoFactor': () =>
        !_twoFactorEnabled ? '2FA is recommended for production' : null,
  };

  @override
  void dispose() {
    _formController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _codeController.dispose();
    _notesController.dispose();
    _nameFocusNode.dispose();
    _submitFocusNode.dispose();
    super.dispose();
  }

  bool _matchesCityQuery(CityOption city, String query) {
    final q = query.toLowerCase();
    return city.name.toLowerCase().contains(q) ||
        city.code.toLowerCase().contains(q) ||
        city.region.toLowerCase().contains(q);
  }

  Map<String, Object?> _buildPayload() {
    return <String, Object?>{
      'fullName': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'orgCode': _codeController.text.trim(),
      'primaryCityCode': _selectedCity?.code,
      'hubCodes': [for (final c in _selectedCities) c.code],
      'permissions': _selectedPermissions,
      'departmentIdsDirect': departmentAdapter.mapSelectedValues(
        _selectedDepartments,
      ),
      'departmentIdsAdapted': _serverDepartmentIds,
      'plan': _selectedPlan,
      'priorityCode': _selectedPriorityCode,
      'twoFactorEnabled': _twoFactorEnabled,
    };
  }

  void _clearAllData() {
    _formController.clearAllErrors();
    _formController.setFormMessage(null);
    setState(() {
      _lastPayloadPreview = null;
      _nameController.clear();
      _emailController.clear();
      _passwordController.clear();
      _codeController.clear();
      _notesController.clear();
      _selectedCity = null;
      _selectedCities = const [];
      _selectedPermissions = const [];
      _selectedDepartments = const [];
      _serverDepartmentIds = const [];
      _acceptTerms = false;
      _tristateFlag = null;
      _selectedPlan = null;
      _selectedPriorityCode = null;
      _twoFactorEnabled = false;
    });
  }

  void _validateAndPreview() {
    final isValid = _formController.validate(_validators);
    setState(() {
      if (!isValid) {
        _lastPayloadPreview = null;
        return;
      }
      final payload = _buildPayload();
      _lastPayloadPreview = payload.entries
          .map((e) => '${e.key}: ${e.value}')
          .join('\n');
      _formController.setFormMessage(
        'Validated & ready for "${_nameController.text.trim()}" (${_selectedCity!.name})',
      );
    });
  }

  Future<void> _submitForm() async {
    await _formController.runSubmit<void>(
      validators: _validators,
      action: () async {
        await Future<void>.delayed(const Duration(seconds: 2));
        if (!mounted) return;
        final payload = _buildPayload();
        setState(() {
          _lastPayloadPreview = payload.entries
              .map((e) => '${e.key}: ${e.value}')
              .join('\n');
        });
      },
      successMessage: 'Submission completed.',
    );
  }

  Widget _clusterCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) {
    final uiTheme = UIScope.of(context);
    final primary = uiTheme.resolvePrimary(context);
    final surface = uiTheme.resolveSurface(context);
    final border = uiTheme.resolveBorder(context);
    final radius = uiTheme.resolveRadius(context);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UIText(
            title,
            variant: UITextVariant.title,
            style: TextStyle(color: primary),
          ),
          const SizedBox(height: 4),
          UIText(
            subtitle,
            variant: UITextVariant.caption,
            style: const TextStyle(color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uiTheme = UIScope.of(context);
    final primary = uiTheme.resolvePrimary(context);
    final secondary = uiTheme.resolveSecondary(context);
    final surface = uiTheme.resolveSurface(context);
    final border = uiTheme.resolveBorder(context);
    final radius = uiTheme.resolveRadius(context);
    final useFlowing = uiTheme.resolveFlowingLabel();
    final activeSpec = _themeSpecs[widget.activePreset]!;

    return ColoredBox(
      color: widget.backdropColor,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: UIForm(
            controller: _formController,
            child: ListenableBuilder(
              listenable: _formController,
              builder: (context, _) {
                final form = UIForm.of(context);
                final enabled = form.isInteractive;

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 660),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Header & Theme Switcher Cluster
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: UIText(
                                'Flutter UI Builder Demo',
                                variant: UITextVariant.display,
                              ),
                            ),
                            const SizedBox(width: 12),
                            GestureDetector(
                              onTap: widget.onCyclePreset,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: primary,
                                  borderRadius: BorderRadius.circular(radius),
                                ),
                                child: const UIText(
                                  'Switch Theme',
                                  variant: UITextVariant.caption,
                                  style: TextStyle(
                                    color: Color(0xFFFFFFFF),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        UIText(
                          'Active: ${activeSpec.title} • Tap presets to test tokens, flowing labels, and radii.',
                          variant: UITextVariant.body,
                          highlights: {
                            activeSpec.title: UITextHighlight(
                              style: TextStyle(
                                color: secondary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          },
                        ),
                        const SizedBox(height: 12),

                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: DemoThemePreset.values.map((preset) {
                            final entry = _themeSpecs[preset]!;
                            final selected = preset == widget.activePreset;
                            final swatch = entry.config.primaryColor ?? primary;

                            return GestureDetector(
                              onTap: () => widget.onSelectPreset(preset),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: selected ? swatch : surface,
                                  borderRadius: BorderRadius.circular(radius),
                                  border: Border.all(
                                    color: selected ? swatch : border,
                                    width: selected ? 1.5 : 1.0,
                                  ),
                                ),
                                child: UIText(
                                  entry.title,
                                  variant: UITextVariant.caption,
                                  style: TextStyle(
                                    color: selected
                                        ? const Color(0xFFFFFFFF)
                                        : const Color(0xFF1E293B),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),

                        // CLUSTER 1: Text Fields & Single/Multi Dropdowns
                        _clusterCard(
                          context: context,
                          title: '1. Text Inputs & Dropdowns',
                          subtitle: 'Outlined, filled, underlined, clear button, password toggle, search, and custom chips.',
                          children: [
                            UITextField(
                              controller: _nameController,
                              focusNode: _nameFocusNode,
                              label: 'Full Name',
                              hint: 'Enter full name',
                              errorText: form.errorOf('name'),
                              enabled: enabled,
                              showClearButton: true,
                              preset: useFlowing
                                  ? const UITextFieldPreset.flowing()
                                  : const UITextFieldPreset.outlined(),
                              onChanged: (_) => form.clearError('name'),
                            ),
                            const SizedBox(height: 14),
                            UITextField(
                              controller: _emailController,
                              label: 'Work Email',
                              hint: 'name@company.com',
                              enabled: enabled,
                              preset: const UITextFieldPreset.filled(
                                flowingLabel: true,
                                height: 56.0,
                              ),
                            ),
                            const SizedBox(height: 14),
                            UITextField(
                              controller: _passwordController,
                              label: 'Passcode',
                              hint: 'Enter passcode',
                              enabled: enabled,
                              obscureText: true,
                              enableObscureToggle: true,
                              useEyeIcon: true,
                              preset: useFlowing
                                  ? const UITextFieldPreset.flowing()
                                  : const UITextFieldPreset.filled(),
                            ),
                            const SizedBox(height: 14),
                            UITextField(
                              controller: _codeController,
                              label: 'Uppercase Org Code',
                              hint: 'E.G. RIB_CX',
                              enabled: enabled,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[A-Za-z0-9_]'),
                                ),
                                TextInputFormatter.withFunction(
                                  (oldValue, newValue) => newValue.copyWith(
                                    text: newValue.text.toUpperCase(),
                                  ),
                                ),
                              ],
                              preset: const UITextFieldPreset.outlined(),
                            ),
                            const SizedBox(height: 14),
                            UIDropdown<CityOption>(
                              items: _sampleCities,
                              value: _selectedCity,
                              label: 'Primary City',
                              enabled: enabled,
                              errorText: form.errorOf('city'),
                              searchable: true,
                              searchHint: 'Search city, code, or region...',
                              itemLabel: (city) =>
                                  '${city.name} (${city.code})',
                              filterItems: (items, query) => items
                                  .where((c) => _matchesCityQuery(c, query))
                                  .toList(),
                              onChanged: (city) {
                                setState(() => _selectedCity = city);
                                form.clearError('city');
                              },
                            ),
                            const SizedBox(height: 14),
                            UIMultiDropdown<CityOption>(
                              label: 'Active Hubs (Multi-Select)',
                              hint: 'Select one or more hubs',
                              items: _sampleCities,
                              values: _selectedCities,
                              enabled: enabled,
                              itemLabel: (city) =>
                                  '${city.name} (${city.code})',
                              searchable: true,
                              searchHint: 'Filter hubs...',
                              showSelectAll: true,
                              filterItems: (items, query) => items
                                  .where((c) => _matchesCityQuery(c, query))
                                  .toList(),
                              selectedBuilder:
                                  (context, values, displayText, isOpen) {
                                    if (values.isEmpty) {
                                      return Text(
                                        displayText,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF94A3B8),
                                        ),
                                      );
                                    }
                                    return SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        children: values.map((city) {
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              right: 6,
                                            ),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 3,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: primary.withValues(
                                                  alpha: 0.12,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      radius > 4
                                                          ? radius - 2
                                                          : 4,
                                                    ),
                                              ),
                                              child: Text(
                                                city.code,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: primary,
                                                ),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    );
                                  },
                              onChanged: (nextValues) {
                                setState(() => _selectedCities = nextValues);
                              },
                            ),
                            const SizedBox(height: 14),
                            UITextField(
                              controller: _notesController,
                              label: 'Notes',
                              hint: 'Optional notes...',
                              enabled: enabled,
                              preset: useFlowing
                                  ? const UITextFieldPreset.flowing()
                                  : const UITextFieldPreset.underlined(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // CLUSTER 2: Checkboxes, Select/Clear All & UIItemAdapter Multi-Select
                        _clusterCard(
                          context: context,
                          title: '2. Checkboxes & Multi-Select Adapter',
                          subtitle: 'Single checkbox, tristate indeterminate box, Select All / Clear All, layout modes, and POJO-to-ID mapping.',
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: UICheckboxGroupLayout.values.map((
                                mode,
                              ) {
                                final active = _checkboxLayout == mode;
                                return GestureDetector(
                                  onTap: () =>
                                      setState(() => _checkboxLayout = mode),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? primary.withValues(alpha: 0.14)
                                          : surface,
                                      borderRadius: BorderRadius.circular(
                                        radius,
                                      ),
                                      border: Border.all(
                                        color: active ? primary : border,
                                      ),
                                    ),
                                    child: UIText(
                                      'Group Layout: ${mode.name}',
                                      variant: UITextVariant.caption,
                                      style: TextStyle(
                                        color: active
                                            ? primary
                                            : const Color(0xFF475569),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 14),
                            UICheckboxGroup<String>(
                              groupLabel: 'Role Permissions',
                              required: true,
                              items: const [
                                'Read',
                                'Write',
                                'Delete',
                                'Export',
                              ],
                              values: _selectedPermissions,
                              itemLabel: (item) => item,
                              enabled: enabled,
                              layout: _checkboxLayout,
                              errorText: form.errorOf('permissions'),
                              onChanged: (next) {
                                setState(() => _selectedPermissions = next);
                                form.clearError('permissions');
                              },
                            ),
                            const SizedBox(height: 16),
                            UICheckboxGroup<DepartmentItem>(
                              groupLabel:
                                  'Departments (Direct POJO + Subtitles)',
                              items: apiDepartments,
                              values: _selectedDepartments,
                              itemLabel: departmentAdapter.labelOf,
                              itemValue: departmentAdapter.identityOf,
                              itemEnabled: departmentAdapter.enabledOf,
                              itemSubtitleBuilder:
                                  departmentAdapter.subtitleBuilder,
                              enabled: enabled,
                              layout: UICheckboxGroupLayout.vertical,
                              onChanged: (nextSelected) {
                                setState(
                                  () => _selectedDepartments = nextSelected,
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                            UICheckboxGroup.adapted<DepartmentItem, int>(
                              groupLabel: 'Departments via .adapted<T, int> (Server IDs)',
                              items: apiDepartments,
                              selectedValues: _serverDepartmentIds,
                              adapter: departmentAdapter,
                              enabled: enabled,
                              showMasterCheckbox: true,
                              showSelectAllAction: true,
                              showClearAllAction: true,
                              onValuesChanged: (ids) {
                                setState(() => _serverDepartmentIds = ids);
                              },
                            ),
                            const SizedBox(height: 8),
                            UIText(
                              'Bound Server Dept IDs: $_serverDepartmentIds',
                              variant: UITextVariant.caption,
                              style: const TextStyle(color: Color(0xFF475569)),
                            ),
                            const SizedBox(height: 14),
                            UICheckbox(
                              sectionLabel: 'Tristate Sync Indicator',
                              label:
                                  'Cycle state (${_tristateFlag == null
                                      ? 'Indeterminate'
                                      : _tristateFlag!
                                      ? 'Checked'
                                      : 'Unchecked'})',
                              value: _tristateFlag,
                              tristate: true,
                              enabled: enabled,
                              onChanged: (next) =>
                                  setState(() => _tristateFlag = next),
                            ),
                            const SizedBox(height: 12),
                            UICheckbox(
                              sectionLabel: 'Compliance Agreement',
                              required: true,
                              value: _acceptTerms,
                              enabled: enabled,
                              errorText: form.errorOf('terms'),
                              label: 'Accept terms and conditions',
                              onChanged: (next) {
                                setState(() => _acceptTerms = next ?? false);
                                form.clearError('terms');
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // CLUSTER 3: Radio Buttons & UIItemAdapter Single Selection
                        _clusterCard(
                          context: context,
                          title: '3. Radio Buttons & Single-Select Adapter',
                          subtitle: 'Standalone UIRadio with sectionLabel, group layouts, disabled option, and UIItemAdapter server code binding.',
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: UIRadioGroupLayout.values.map((mode) {
                                final active = _radioLayout == mode;
                                return GestureDetector(
                                  onTap: () =>
                                      setState(() => _radioLayout = mode),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? primary.withValues(alpha: 0.14)
                                          : surface,
                                      borderRadius: BorderRadius.circular(
                                        radius,
                                      ),
                                      border: Border.all(
                                        color: active ? primary : border,
                                      ),
                                    ),
                                    child: UIText(
                                      'Radio Layout: ${mode.name}',
                                      variant: UITextVariant.caption,
                                      style: TextStyle(
                                        color: active
                                            ? primary
                                            : const Color(0xFF475569),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 14),
                            UIRadio<String>(
                              sectionLabel: 'Billing Plan (Standalone)',
                              required: true,
                              labelPosition: UIRadioLabelPosition.trailing,
                              value: 'standard',
                              groupValue: _selectedPlan,
                              enabled: enabled,
                              errorText: form.errorOf('plan'),
                              label: 'Standard Plan',
                              onChanged: (picked) {
                                setState(() => _selectedPlan = picked);
                                form.clearError('plan');
                              },
                            ),
                            const SizedBox(height: 10),
                            UIRadio<String>(
                              value: 'pro',
                              groupValue: _selectedPlan,
                              enabled: enabled,
                              label: 'Pro Plan',
                              onChanged: (picked) {
                                setState(() => _selectedPlan = picked);
                                form.clearError('plan');
                              },
                            ),
                            const SizedBox(height: 16),
                            UIRadioGroup.adapted<PriorityOption, String>(
                              groupLabel: 'Incident Priority (Adapter Code)',
                              required: true,
                              items: apiPriorities,
                              selectedValue: _selectedPriorityCode,
                              adapter: priorityAdapter,
                              enabled: enabled,
                              layout: _radioLayout,
                              errorText: form.errorOf('priority'),
                              onValueChanged: (serverCode) {
                                setState(
                                  () => _selectedPriorityCode = serverCode,
                                );
                                form.clearError('priority');
                              },
                            ),
                            const SizedBox(height: 8),
                            UIText(
                              'Selected Priority Server Code: ${_selectedPriorityCode ?? 'None'}',
                              variant: UITextVariant.caption,
                              style: const TextStyle(color: Color(0xFF475569)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // CLUSTER 4: Switches, Buttons, ButtonRow & UIForm Freeze / Loading
                        _clusterCard(
                          context: context,
                          title:
                              '4. Switches, Actions & UIForm Freeze / Loading',
                          subtitle: 'Full-width vs compact leading/trailing labels, button variants, loading spinner, and freezing all form inputs.',
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                GestureDetector(
                                  onTap: () => setState(
                                    () => _leadingSwitchLabel =
                                        !_leadingSwitchLabel,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(
                                        radius,
                                      ),
                                      border: Border.all(color: border),
                                    ),
                                    child: UIText(
                                      'Position: ${_leadingSwitchLabel ? 'Leading' : 'Trailing'}',
                                      variant: UITextVariant.caption,
                                      style: TextStyle(
                                        color: secondary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => setState(
                                    () =>
                                        _compactSwitchRow = !_compactSwitchRow,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(
                                        radius,
                                      ),
                                      border: Border.all(color: border),
                                    ),
                                    child: UIText(
                                      'Width: ${_compactSwitchRow ? 'Compact' : 'Full Width'}',
                                      variant: UITextVariant.caption,
                                      style: TextStyle(
                                        color: primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: form.isSubmitting
                                      ? null
                                      : form.toggleFrozen,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: form.isFrozen ? primary : surface,
                                      borderRadius: BorderRadius.circular(
                                        radius,
                                      ),
                                      border: Border.all(color: primary),
                                    ),
                                    child: UIText(
                                      form.isFrozen
                                          ? 'Unfreeze Form'
                                          : 'Freeze Form',
                                      variant: UITextVariant.caption,
                                      style: TextStyle(
                                        color: form.isFrozen
                                            ? const Color(0xFFFFFFFF)
                                            : primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            UISwitch(
                              sectionLabel: 'Security Settings',
                              label: 'Enable two-factor authentication',
                              required: true,
                              fullWidth: !_compactSwitchRow,
                              value: _twoFactorEnabled,
                              enabled: enabled,
                              errorText: form.errorOf('twoFactor'),
                              labelPosition: _leadingSwitchLabel
                                  ? UISwitchLabelPosition.leading
                                  : UISwitchLabelPosition.trailing,
                              onChanged: (next) {
                                setState(() => _twoFactorEnabled = next);
                                form.clearError('twoFactor');
                              },
                            ),
                            const SizedBox(height: 18),
                            UIButtonRow(
                              equalWidth: true,
                              spacing: 12,
                              children: [
                                UIButton(
                                  label: 'Clear All',
                                  variant: UIButtonVariant.outlined,
                                  expand: true,
                                  enabled: !form.isSubmitting,
                                  onPressed: _clearAllData,
                                ),
                                UIButton(
                                  label: 'Validate & Preview',
                                  variant: UIButtonVariant.filled,
                                  expand: true,
                                  enabled: enabled,
                                  onPressed: _validateAndPreview,
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            UIButton(
                              key: const ValueKey(
                                'full_attribute_submit_button',
                              ),
                              label: 'Submit Form (2s Loading)',
                              onPressed: _submitForm,
                              variant: UIButtonVariant.filled,
                              size: UIButtonSize.large,
                              preset: UIButtonStylePreset(
                                backgroundColor: primary,
                                foregroundColor: const Color(0xFFFFFFFF),
                                borderColor: primary,
                                borderWidth: 1.5,
                                radius: radius,
                                horizontalPadding: 20.0,
                                verticalPadding: 14.0,
                                minHeight: 52.0,
                                textStyle: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.2,
                                ),
                              ),
                              enabled: !form.isFrozen,
                              loading: form.isSubmitting,
                              loadingText: 'Submitting form...',
                              leadingBuilder: (context) => Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFFFFFFF),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              trailingBuilder: (context) => const Text(
                                '→',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFFFFFFF),
                                ),
                              ),
                              childBuilder: _useCustomChildBuilder
                                  ? (context, isPressed, isFocused) => Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          form.isSubmitting
                                              ? 'Submitting form...'
                                              : 'Submit Form',
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: isPressed
                                                ? const Color(0xFFE2E8F0)
                                                : const Color(0xFFFFFFFF),
                                          ),
                                        ),
                                        if (isFocused) ...[
                                          const SizedBox(width: 6),
                                          const Text(
                                            '[FOCUSED]',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFFFFFFFF),
                                            ),
                                          ),
                                        ],
                                      ],
                                    )
                                  : null,
                              focusNode: _submitFocusNode,
                              autofocus: false,
                              expand: true,
                            ),
                            if (form.formMessage != null) ...[
                              const SizedBox(height: 12),
                              UIText(
                                form.formMessage!,
                                variant: UITextVariant.caption,
                                style: TextStyle(
                                  color: form.isFormError
                                      ? uiTheme.resolveError(context)
                                      : primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                            if (_lastPayloadPreview != null) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: widget.backdropColor,
                                  borderRadius: BorderRadius.circular(radius),
                                  border: Border.all(color: border),
                                ),
                                child: UIText(
                                  _lastPayloadPreview!,
                                  variant: UITextVariant.caption,
                                  style: const TextStyle(
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 16),

                        // CLUSTER 5: Text & Field Edge-Case Sandbox
                        ChangesSandboxCard(onCycleTheme: widget.onCyclePreset),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class ChangesSandboxCard extends StatefulWidget {
  const ChangesSandboxCard({super.key, required this.onCycleTheme});

  final VoidCallback onCycleTheme;

  @override
  State<ChangesSandboxCard> createState() => _ChangesSandboxCardState();
}

class _ChangesSandboxCardState extends State<ChangesSandboxCard> {
  final TextEditingController _floatingHintController = TextEditingController();
  final TextEditingController _borderlessController = TextEditingController();
  final TextEditingController _passwordEyeController = TextEditingController();

  final FocusNode _floatingHintFocus = FocusNode();
  final FocusNode _borderlessFocus = FocusNode();
  final FocusNode _passwordEyeFocus = FocusNode();

  AlignmentGeometry _toggleAlignment = Alignment.centerRight;
  bool _useEyeIcon = true;

  static const String _sampleLongBio =
      'Built on package:flutter/widgets.dart and services.dart, UIScope propagates '
      'UIKitTheme tokens across UIText, UITextField, and UIDropdown<T> without '
      'requiring Material or Cupertino wrappers. Tap "Show more" to inspect the '
      'full paragraph and verify that toggle alignment tracks left, center, or '
      'right cleanly across dynamic theme updates.';

  @override
  void dispose() {
    _floatingHintController.dispose();
    _borderlessController.dispose();
    _passwordEyeController.dispose();
    _floatingHintFocus.dispose();
    _borderlessFocus.dispose();
    _passwordEyeFocus.dispose();
    super.dispose();
  }

  void _cycleAlignment() {
    setState(() {
      if (_toggleAlignment == Alignment.centerLeft) {
        _toggleAlignment = Alignment.center;
      } else if (_toggleAlignment == Alignment.center) {
        _toggleAlignment = Alignment.centerRight;
      } else {
        _toggleAlignment = Alignment.centerLeft;
      }
    });
  }

  String get _alignmentLabel {
    if (_toggleAlignment == Alignment.centerLeft) return 'Left';
    if (_toggleAlignment == Alignment.center) return 'Center';
    return 'Right';
  }

  @override
  Widget build(BuildContext context) {
    final uiTheme = UIScope.of(context);
    final primary = uiTheme.resolvePrimary(context);
    final secondary = uiTheme.resolveSecondary(context);
    final surface = uiTheme.resolveSurface(context);
    final border = uiTheme.resolveBorder(context);
    final radius = uiTheme.resolveRadius(context);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: UIText(
                  '5. Text & Input Edge-Case Sandbox',
                  variant: UITextVariant.title,
                  style: TextStyle(color: primary),
                ),
              ),
              GestureDetector(
                onTap: widget.onCycleTheme,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: primary,
                    borderRadius: BorderRadius.circular(radius),
                  ),
                  child: const UIText(
                    'Next Theme',
                    variant: UITextVariant.caption,
                    style: TextStyle(
                      color: Color(0xFFFFFFFF),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          UITextField(
            controller: _floatingHintController,
            focusNode: _floatingHintFocus,
            hint: 'First Name',
            showClearButton: true,
            preset: const UITextFieldPreset.flowing(height: 56.0),
          ),
          const SizedBox(height: 12),

          UITextField(
            controller: _borderlessController,
            focusNode: _borderlessFocus,
            hint: 'Tap anywhere in empty space to focus',
            preset: const UITextFieldPreset.minimal(),
          ),
          const SizedBox(height: 12),

          UITextField(
            controller: _passwordEyeController,
            focusNode: _passwordEyeFocus,
            hint: 'Password',
            obscureText: true,
            enableObscureToggle: true,
            useEyeIcon: _useEyeIcon,
            preset: const UITextFieldPreset.outlined(),
          ),
          const SizedBox(height: 8),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              GestureDetector(
                onTap: () => setState(() => _useEyeIcon = !_useEyeIcon),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(radius),
                    border: Border.all(color: border),
                  ),
                  child: UIText(
                    'Toggle: ${_useEyeIcon ? 'Eye Icon' : 'Show/Hide'}',
                    variant: UITextVariant.caption,
                    style: TextStyle(
                      color: secondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: _cycleAlignment,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(radius),
                    border: Border.all(color: border),
                  ),
                  child: UIText(
                    'Show More Align: $_alignmentLabel',
                    variant: UITextVariant.caption,
                    style: TextStyle(
                      color: primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          UIText(
            _sampleLongBio,
            variant: UITextVariant.body,
            maxLines: 2,
            expandable: true,
            showMoreText: 'Show more',
            showLessText: 'Show less',
            toggleAlignment: _toggleAlignment,
            toggleStyle: TextStyle(color: primary),
          ),
        ],
      ),
    );
  }
}
