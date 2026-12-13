import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/components/forms/glass_form_footer.dart';
import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/previews/form/afir_breaker_switch.dart';
import 'package:universal_glass_example/previews/form/afir_dropdown_text.dart';
import 'package:universal_glass_example/previews/form/afir_form.dart';
import 'package:universal_glass_example/previews/form/afir_phone_input.dart';
import 'package:universal_glass_example/previews/form/afir_rich_text.dart';
import 'package:universal_glass_example/previews/form/afir_text_field.dart';
import 'package:universal_glass_example/previews/form/dropdown/dropdown_playground_data.dart';

class _TestDocType {
  const _TestDocType(this.id, this.name, this.minLength);
  final int id;
  final String name;
  final int minLength;
}

class GlassFormPreviewPage extends ConsumerStatefulWidget {
  const GlassFormPreviewPage({super.key});
  @override
  ConsumerState<GlassFormPreviewPage> createState() => _GlassFormPreviewPageState();
}

class _GlassFormPreviewPageState extends ConsumerState<GlassFormPreviewPage> {
  final _formKey = GlobalKey<FormState>();
  final GlassValidationRegistry _validationRegistry = GlassValidationRegistry();

  final _nameC = TextEditingController();
  final _emailC = TextEditingController();
  final _phoneC = TextEditingController();
  final _msgC = GlassRichController(
    validator: _validateMessage,
    autovalidateMode: AutovalidateMode.onUnfocus,
  );
  final _msgFocusNode = FocusNode();

  static String? _validateMessage(String value) {
    if (value.trim().isEmpty) return 'Message requis';
    return null;
  }

  final _docNumC = TextEditingController();

  static const _countries = DropdownPlaygroundData.countries;
  static const _regions = DropdownPlaygroundData.regions;
  static const _cities = DropdownPlaygroundData.cities;
  static const _docTypes = [
    _TestDocType(1, 'CNI', 10),
    _TestDocType(2, 'Passeport', 6),
    _TestDocType(3, 'Carte consulaire', 8),
  ];

  DropdownPlaygroundCountry? _country;
  DropdownPlaygroundCountry? _docCountry;
  DropdownPlaygroundRegion? _region;
  DropdownPlaygroundCity? _city;
  _TestDocType? _docType;

  bool _submitted = false;
  bool _isSubmitting = false;
  bool _isEnabled = true;

  List<DropdownPlaygroundRegion> get _avRegions {
    if (_country == null) return [];
    return _regions.where((r) => r.countryId == _country!.id).toList();
  }

  List<DropdownPlaygroundCity> get _avCities {
    if (_region == null) return [];
    return _cities.where((c) => c.regionId == _region!.id).toList();
  }

  @override
  void dispose() {
    _nameC.dispose();
    _emailC.dispose();
    _phoneC.dispose();
    _msgC.dispose();
    _msgFocusNode.dispose();
    _docNumC.dispose();
    _validationRegistry.clear();
    super.dispose();
  }

  void _onCountry(DropdownPlaygroundCountry? v) => setState(() { _country = v; _region = null; _city = null; });
  void _onRegion(DropdownPlaygroundRegion? v) => setState(() { _region = v; _city = null; });
  void _onCity(DropdownPlaygroundCity? v) => setState(() { _city = v; });
  void _onDocCountry(DropdownPlaygroundCountry? v) => setState(() { _docCountry = v; _docType = null; _docNumC.clear(); });
  void _onDocType(_TestDocType? v) => setState(() { _docType = v; if (v == null) _docNumC.clear(); });

  String? _vName(String? v) {
    if (v?.trim().isEmpty ?? true) return 'Nom requis';
    if (v!.trim().length < 2) return 'Min 2 chars';
    return null;
  }

  String? _vEmail(String? v) {
    if (v?.trim().isEmpty ?? true) return 'Email requis';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v!.trim())) return 'Email invalide';
    return null;
  }

  String? _vDocNum(String? v) {
    if (_docType == null) return null;
    if (v?.trim().isEmpty ?? true) return 'Numéro requis';
    if (v!.trim().length < _docType!.minLength) return 'Min ${_docType!.minLength} chars';
    return null;
  }

  bool _validateAll() {
    final bool registryValid = _validationRegistry.validateAll();
    final bool richTextValid = _msgC.validate();
    return registryValid && richTextValid;
  }

  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;
    if (!_validateAll()) { setState(() => _submitted = false); return; }
    setState(() { _isSubmitting = true; _submitted = false; });
    FocusScope.of(context).unfocus();
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() { _isSubmitting = false; _submitted = true; });
  }

  void _reset() {
    if (_isSubmitting) return;
    _nameC.clear(); _emailC.clear(); _phoneC.clear(); _msgC.clear(); _docNumC.clear();
    _validationRegistry.resetValidation();
    _msgC.resetValidation();
    setState(() {
      _country = null; _region = null; _city = null;
      _docCountry = null; _docType = null;
      _submitted = false; _isSubmitting = false; _isEnabled = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(glassThemeProvider);

    return GlassScaffold(
      title: 'Glass Form',
      subtitle: 'FORM PREVIEW',
      blur: theme.effectiveBlur,
      noise: theme.effectiveNoise,
      showBackButton: true,
      maxWidth: 1200,
      child: Builder(
        builder: (ctx) {
          final glass = GlassLayoutScope.of(ctx);
          final compact = glass.isMobile;

          return Padding(
            padding: EdgeInsets.fromLTRB(compact ? 12 : 24, 12, compact ? 12 : 24, 24),
            child: GlassValidationScope(
              registry: _validationRegistry,
              child: AfirForm(
                title: 'Glass Form',
                subtitle: 'Liaisons Pays→Région→Ville & Document',
                maxHeight: 600,
                icon: Icons.assignment_outlined,
                formKey: _formKey,
                onChanged: () { if (_submitted) setState(() => _submitted = false); },
                // Tooltip direct dans l'action - plus de wrapper externe
                customActions: GlassFormFooter(
                  spacing: 12,
                  runSpacing: 8,
                  alignment: Alignment.center,
                 itemWidth: GlassGridItemWidth.content,
                  //itemWidth: GlassGridItemWidth.fixed(300),
                  actions: [
                    GlassAction.form(
                      label: 'Reset',
                      colorRole: GlassActionColor.danger,
                      loadingLabel: 'Reset...',
                      icon: const Icon(Icons.refresh_rounded),
                      enabled: !_isSubmitting,
                      tooltip: 'Vide tous les champs et reset la validation du registry',
                      tooltipTitle: 'Réinitialiser',
                      tooltipIconType: GlassTooltipIcon.warn,
                      tooltipPosition: GlassTooltipPosition.top,
                      onTap: () async => _reset(),
                    ),
                    GlassAction.async(
                      label: 'Valider',
                      colorRole: GlassActionColor.primary,
                      loadingLabel: 'Validation...',
                      icon: const Icon(Icons.add_circle_outline_sharp),
                      spinnerPosition: SpinnerPosition.right,
                      tooltip: 'Lance _validationRegistry.validateAll() + _msgC.validate()',
                      tooltipTitle: 'Valider le formulaire',
                      tooltipIconType: GlassTooltipIcon.info,
                      tooltipTransform: const GlassControlTransform.neon(depth: 2),
                      tooltipPosition: GlassTooltipPosition.top,
                      onTap: _handleSubmit,
                    ),
                  ],
                ),
                children: [
                  GlassResponsiveGrid(
                    spacing: 20, runSpacing: 20,
                    mobileColumns: 1, tabletColumns: 2, desktopColumns: 2,
                    expandItems: true,
                    children: [
                      GlassSection(
                        showSeparator: true,
                        title: 'Perso',
                        icon: Icons.person_outline_rounded,
                        children: [
                          AfirTextField(controller: _nameC, label: 'Nom', validator: _vName, prefixIcon: Icons.person_outline_rounded),
                          AfirTextField(controller: _emailC, label: 'Email', validator: _vEmail, prefixIcon: Icons.email_outlined),
                          AfirPhoneInput(controller: _phoneC, label: 'Téléphone', required: true),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const GlassText('Activer le service'),
                              AfirBreakerSwitch(value: _isEnabled, onChanged: (v) => setState(() => _isEnabled = v)),
                            ],
                          ),
                        ],
                      ),
                      GlassSection(
                        showSeparator: true,
                        title: 'Localisation',
                        subtitle: 'Pays→Région→Ville',
                        icon: Icons.map_outlined,
                        children: [
                          AfirDropdownText<DropdownPlaygroundCountry>(
                            label: 'Pays', items: _countries, value: _country,
                            itemLabelExtractor: (c) => c.name, onChanged: _onCountry,
                            prefixIcon: Icons.public_rounded, enableSearch: true,
                          ),
                          AfirDropdownText<DropdownPlaygroundRegion>(
                            label: 'Région', items: _avRegions, value: _region,
                            itemLabelExtractor: (r) => r.name, onChanged: _country == null ? null : _onRegion,
                            prefixIcon: Icons.map_outlined, enableSearch: true,
                          ),
                          AfirDropdownText<DropdownPlaygroundCity>(
                            label: 'Ville', items: _avCities, value: _city,
                            itemLabelExtractor: (c) => c.name, onChanged: _region == null ? null : _onCity,
                            prefixIcon: Icons.location_city_rounded, enableSearch: true,
                          ),
                        ],
                      ),
                      GlassSection(
                        title: 'Document', subtitle: 'Pays→Type→Numéro', icon: Icons.badge_outlined,
                        children: [
                          AfirDropdownText<DropdownPlaygroundCountry>(
                            label: 'Pays doc', items: _countries, value: _docCountry,
                            itemLabelExtractor: (c) => c.name, onChanged: _onDocCountry,
                            prefixIcon: Icons.public_rounded, enableSearch: true,
                          ),
                          AfirDropdownText<_TestDocType>(
                            label: 'Type', items: _docCountry == null ? [] : _docTypes, value: _docType,
                            itemLabelExtractor: (t) => t.name, onChanged: _docCountry == null ? null : _onDocType,
                            prefixIcon: Icons.badge_outlined,
                          ),
                          AfirTextField(controller: _docNumC, label: 'Numéro', validator: _vDocNum, prefixIcon: Icons.numbers_rounded),
                        ],
                      ),
                      GlassSection(
                        title: 'Message', icon: Icons.message_outlined,
                        children: [
                          AfirRichText(
                            controller: _msgC, focusNode: _msgFocusNode,
                            label: 'Message', hintText: 'Saisissez votre message...',
                            helperText: 'Vous pouvez mettre en forme votre message.',
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (_submitted) ...[
                    SizedBox(height: glass.spacing(20)),
                    GlassSurfaceContainer(
                      role: GlassSurfaceRole.card,
                      style: glass.effectiveGlassStyle,
                      effects: glass.effects,
                      borderRadius: BorderRadius.circular(glass.theme.borderRadius),
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          Icon(Icons.check_circle_rounded, color: glass.palette.primary),
                          const SizedBox(width: 12),
                          const Expanded(child: GlassText('Formulaire valide')),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}