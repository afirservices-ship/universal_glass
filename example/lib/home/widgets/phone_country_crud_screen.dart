
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/previews/form/afir_button.dart';
import 'package:universal_glass_example/home/widgets/glass_country_list_selector.dart';
import 'package:universal_glass_example/home/widgets/glass_operator_config_panel.dart';
import 'package:universal_glass_example/core/routing/app_router.dart';
import 'package:universal_glass_example/core/layout/app_glass_scaffold.dart';

class PhoneCountryCrudPage extends ConsumerStatefulWidget {
  const PhoneCountryCrudPage({super.key});

  @override
  ConsumerState<PhoneCountryCrudPage> createState() =>
      _PhoneCountryCrudPageState();
}

class _PhoneCountryCrudPageState extends ConsumerState<PhoneCountryCrudPage> {
  PhoneCountry? _selectedCountry;
  PhoneOperator? _selectedOperator;

  bool _saving = false;

/// Opération actuellement en cours : export, import ou reset.
String? _activeOperation;

bool get _isExporting => _activeOperation == 'export';

bool get _isImporting => _activeOperation == 'import';

  final TextEditingController _prefixTextController =
      TextEditingController();

  final FocusNode _prefixFocusNode = FocusNode();

  // ===========================================================================
  // GLASS CONTEXT
  // ===========================================================================

  /// Contexte situé à l'intérieur du GlassLayoutScope.
  ///
  /// Utilisé par UniversalGlassToast pour conserver le contexte Glass.
  BuildContext? _glassContext;

  PhoneInputController get _phoneController =>
      AppRouter.sharedPhoneController;

  @override
  void initState() {
    super.initState();

    _phoneController.addListener(_refreshState);
    _setupInitialCountry();
  }

  // ===========================================================================
  // STATE
  // ===========================================================================

  void _refreshState() {
    if (!mounted) return;

    final countries = _phoneController.allCountries;

    if (countries.isEmpty) return;

    PhoneCountry? updatedCountry;

    if (_selectedCountry != null) {
      for (final country in countries) {
        if (country.isoCode == _selectedCountry!.isoCode) {
          updatedCountry = country;
          break;
        }
      }
    }

    updatedCountry ??= countries.firstWhere(
      (country) => country.isoCode == 'BF',
      orElse: () => countries.first,
    );

    PhoneOperator? updatedOperator;

    if (_selectedOperator != null) {
      for (final operator in updatedCountry.operatorsDetailed) {
        if (operator.id == _selectedOperator!.id) {
          updatedOperator = operator;
          break;
        }
      }
    }

    updatedOperator ??= updatedCountry.operatorsDetailed.isNotEmpty
        ? updatedCountry.operatorsDetailed.first
        : null;

    setState(() {
      _selectedCountry = updatedCountry;
      _selectedOperator = updatedOperator;
    });
  }

  Future<void> _setupInitialCountry() async {
    int attempts = 0;

    while (_phoneController.allCountries.isEmpty && attempts < 10) {
      await Future.delayed(const Duration(milliseconds: 150));
      attempts++;
    }

    if (!mounted) return;

    final countries = _phoneController.allCountries;

    if (countries.isEmpty) return;

    final country = countries.firstWhere(
      (item) => item.isoCode == 'BF',
      orElse: () => countries.first,
    );

    setState(() {
      _selectedCountry = country;
      _selectedOperator = country.operatorsDetailed.isNotEmpty
          ? country.operatorsDetailed.first
          : null;
    });
  }

  // ===========================================================================
  // TOAST
  // ===========================================================================

  void _showToast({
    required String title,
    required String message,
    required GlassToastType type,
    required GlassToastPosition position,
    GlassStyle? style,
    Color? backgroundColor,
  }) {
    if (!mounted) return;

    final toastContext = _glassContext;

    if (toastContext == null) {
      debugPrint(
        'UniversalGlassToast: GlassLayoutScope context indisponible.',
      );
      return;
    }

    UniversalGlassToast.show(
      toastContext,
      title: title,
      message: message,
      type: type,
      position: position,
      style: style,
      backgroundColor: backgroundColor,
    );
  }


Future<void> _exportJson() async {
  if (_saving) return;

  setState(() {
    _saving = true;
    _activeOperation = 'export';
  });

  try {
    final path = await _phoneController.exportToJson();

    if (!mounted) return;

    if (path.isNotEmpty) {
      if (!kIsWeb) {
        await Clipboard.setData(ClipboardData(text: path));
      }

      _showToast(
        title: 'Export réussi',
        message: 'Fichier: ${path.split('/').last}',
        type: GlassToastType.success,
        position: GlassToastPosition.topCenter,
      );
    } else {
      _showToast(
        title: 'Export annulé',
        message: 'Aucun fichier sélectionné',
        type: GlassToastType.warning,
        position: GlassToastPosition.center,
      );
    }
  } catch (e, stackTrace) {
    if (!mounted) return;

    _showToast(
      title: 'Erreur',
      message: 'Export annulé ou échoué',
      type: GlassToastType.error,
      position: GlassToastPosition.topCenter,
    );

    debugPrint('Export error: $e');
    debugPrintStack(stackTrace: stackTrace);
  } finally {
    if (mounted) {
      setState(() {
        _saving = false;
        _activeOperation = null;
      });
    }
  }
}


Future<void> _importJson() async {
  if (_saving) return;

  setState(() {
    _saving = true;
    _activeOperation = 'import';
  });

  try {
    final success = await _phoneController.importFromJson();

    if (!mounted) return;

    if (success) {
      _refreshState();

      _showToast(
        title: 'Import réussi',
        message: 'Cache mis à jour',
        type: GlassToastType.success,
        position: GlassToastPosition.center,
      );
    } else {
      _showToast(
        title: 'Erreur',
        message: 'Fichier invalide',
        type: GlassToastType.error,
        position: GlassToastPosition.center,
      );
    }
  } catch (e, stackTrace) {
    if (!mounted) return;

    _showToast(
      title: 'Erreur',
      message: 'Import annulé',
      type: GlassToastType.error,
      position: GlassToastPosition.center,
    );

    debugPrint('Import error: $e');
    debugPrintStack(stackTrace: stackTrace);
  } finally {
    if (mounted) {
      setState(() {
        _saving = false;
        _activeOperation = null;
      });
    }
  }
}

// ===========================================================================
// CONFIRMATION RESET
// ===========================================================================

Future<void> _confirmReset() async {
  if (_saving) return;

  final bool? confirmed = await GlassDialog.show<bool>(
    context: _glassContext ?? context,
    title: 'Réinitialiser les préfixes ?',
    subtitle: 'Confirmation requise',
    icon: Icons.warning_amber_rounded,
    style: GlassStyle.transparentAqua,
    effects: GlassEffects(
      bgGradient: GlassGradientPresets.sunset,
    ),
    barrierDismissible: false,
    width: 460,
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GlassText(
          'Voulez-vous vraiment réinitialiser les données des préfixes réseau ?',
          fontSize: 14,
        ),
        const SizedBox(height: 12),
        GlassText(
          'Toutes les modifications personnalisées seront remplacées par les données JSON d’origine.',
          fontSize: 12,
        ),
      ],
    ),
    actions: [
      AfirButton(
        label: 'Annuler',
        leadingIcon: Icons.close_rounded,
        onTap: () => Navigator.of(
          _glassContext ?? context,
        ).pop(false),
        height: 42,
        style: GlassStyle.transparentAqua,
        showGlow: false,
        shape: GlassShapeType.pill,
        useIconBubble: false,
        showTooltip: false,
      ),
      AfirButton(
        label: 'Confirmer',
        leadingIcon: Icons.restore_rounded,
        onTap: () => Navigator.of(
          _glassContext ?? context,
        ).pop(true),
        height: 42,
        style: GlassStyle.transparentRed,
        effects: GlassEffects(
          bgGradient: GlassGradientPresets.sunset,
        ),
        showGlow: false,
        shape: GlassShapeType.pill,
        useIconBubble: false,
        showTooltip: false,
      ),
    ],
  );

  if (!mounted || confirmed != true) return;

  await _resetToDefault();
}




  // ===========================================================================
  // RESET
  // ===========================================================================

  Future<void> _resetToDefault() async {
    if (_saving) return;

    setState(() {
      _saving = true;
       _activeOperation = 'reset';
    });

    try {
      await _phoneController.resetToDefault();

      if (!mounted) return;

      _refreshState();

      _showToast(
        title: 'Reset effectué',
        message: 'Retour au JSON d’asset',
        type: GlassToastType.warning,
        position: GlassToastPosition.center,
      );
    } catch (e, stackTrace) {
      if (!mounted) return;

      _showToast(
        title: 'Erreur',
        message: 'Reset échoué',
        type: GlassToastType.error,
        position: GlassToastPosition.center,
      );

      debugPrint('Reset error: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
          _activeOperation = null;
        });
      }
    }
  }

  // ===========================================================================
  // DISPOSE
  // ===========================================================================

  @override
  void dispose() {
    _phoneController.removeListener(_refreshState);

    _prefixTextController.dispose();
    _prefixFocusNode.dispose();

    _glassContext = null;

    super.dispose();
  }

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    final GlassThemeState theme = ref.watch(glassThemeProvider);

    return AppGlassScaffold(
      title: 'Gestion des Préfixes Réseau',
      subtitle: 'PHONE CRUD PANEL',
      showLogo: false,
      showBackButton: true,
      includeAppBarSpacing: false,
      blur: theme.blur,
      noise: theme.noise,
      hideNavigation: true,
      maxWidth: 1200,
      
      child: Builder(
        builder: (BuildContext innerContext) {
          _glassContext = innerContext;

          final glass = GlassLayoutScope.of(innerContext);
          final palette = glass.palette;
          final isMobile = glass.isMobile;

          return ListenableBuilder(
            listenable: _phoneController,
            builder: (context, _) {
              if (_phoneController.isLoading) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 16 : 24,
                  vertical: 20,
                ),
                child: GlassResponsiveGrid(
                  spacing: 20,
                  runSpacing: 20,
                  mobileColumns: 1,
                  tabletColumns: 2,
                  desktopColumns: 2,
                  children: [
                    // ========================================================
                    // LISTE DES PAYS
                    // ========================================================

                    GlassSurfaceContainer(
                      style: glass.effectiveGlassStyle,
                      effects: glass.effects,
                      borderRadius: BorderRadius.circular(
                        glass.theme.borderRadius,
                      ),
                      padding: EdgeInsets.all(isMobile ? 16 : 24),
                      child: GlassCountryListSelector(
                        countries: _phoneController.allCountries,
                        selectedCountry: _selectedCountry,
                        onCountrySelected: (country) {
                          setState(() {
                            _selectedCountry = country;

                            _selectedOperator =
                                country.operatorsDetailed.isNotEmpty
                                    ? country.operatorsDetailed.first
                                    : null;

                            _prefixTextController.clear();
                          });
                        },
                      ),
                    ),

                    // ========================================================
                    // CONFIGURATION DU PAYS
                    // ========================================================

                    if (_selectedCountry != null)
                      GlassSurfaceContainer(
                        role: GlassSurfaceRole.card,
                        style: glass.effectiveGlassStyle,
                        effects: glass.effects,
                        borderRadius: BorderRadius.circular(
                          glass.theme.borderRadius,
                        ),
                        padding: EdgeInsets.all(isMobile ? 16 : 24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Configurer : ${_selectedCountry!.name} '
                              '${_selectedCountry!.flag}',
                              style: TextStyle(
                                fontSize: glass.fontSize(15),
                                fontWeight: FontWeight.bold,
                                color: palette.textPrimary,
                              ),
                            ),

                            const SizedBox(height: 20),

                            GlassOperatorConfigPanel(
                              country: _selectedCountry!,
                              controller: _phoneController,
                              palette: palette,
                              selectedOperator: _selectedOperator,
                              prefixTextController: _prefixTextController,
                              prefixFocusNode: _prefixFocusNode,
                              inputStyle: GlassInputStyle.compact().copyWith(
                                enableBlur: false,
                                shape: GlassShapeType.pill,
                              ),
                              saving: _saving,
                              onOperatorSelected: (op) {
                                setState(() {
                                  _selectedOperator = op;
                                });
                              },
                              onChanged: _refreshState,
                              onToast: _showToast,
                            ),

                            const SizedBox(height: 28),

                            // ================================================
                            // EXPORT
                            // ================================================
                            AfirButton(
                              label: _isExporting
                                  ? 'Export en cours...'
                                  : 'Exporter JSON',
                              leadingIcon: Icons.download_rounded,
                              onTap: _exportJson,
                              enabled: !_saving,
                              height: 45,
                              style: GlassStyle.transparentAqua,
                              effects: GlassEffects(
                                bgGradient: GlassGradientPresets.ocean,
                              ),
                              showGlow: false,
                              shape: GlassShapeType.pill,
                              useIconBubble: false,
                              showTooltip: false,
                              showSpinner: _isExporting,
                              replaceIcon: false,
                              spinnerPosition: SpinnerPosition.right,
                              spinnerColor: Colors.white,
                            ),

                            const SizedBox(height: 12),

                            // ================================================
                            // IMPORT / RESET
                            // ================================================
                            Row(
                              children: [
                                Expanded(
                                  child: AfirButton(
                                    label: _isImporting
                                        ? 'Import en cours...'
                                        : 'Importer JSON',
                                    leadingIcon: Icons.upload_rounded,
                                    onTap: _importJson,
                                    enabled: !_saving,
                                    height: 45,
                                    style: GlassStyle.transparentGreen,
                                    effects: GlassEffects(
                                      bgGradient: GlassGradientPresets.emerald,
                                    ),
                                    showGlow: false,
                                    shape: GlassShapeType.pill,
                                    useIconBubble: false,
                                    showTooltip: false,
                                    showSpinner: _isImporting,
                                    replaceIcon: false,
                                    spinnerPosition: SpinnerPosition.right,
                                    spinnerColor: Colors.white,
                                  ),
                                ),

                                const SizedBox(width: 12),

                                Expanded(
                                  child: AfirButton(
                                    label: 'Réinitialiser',
                                    leadingIcon: Icons.restore_rounded,
                                    onTap: _confirmReset,
                                    enabled: !_saving,
                                    height: 45,
                                    style: GlassStyle.transparentRed,
                                    effects: GlassEffects(
                                      bgGradient: GlassGradientPresets.sunset,
                                    ),
                                    showGlow: false,
                                    shape: GlassShapeType.pill,
                                    useIconBubble: false,
                                    showTooltip: false,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

