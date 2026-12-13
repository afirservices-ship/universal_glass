import 'package:flutter/material.dart';

import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/previews/form/afir_dropdown_text.dart';

import 'dropdown_playground_data.dart';

/// ============================================================================
/// DROPDOWN LINKED TEST
/// ============================================================================
///
/// Test fonctionnel de trois Dropdowns dépendants :
///
/// Pays
///   ↓
/// Région
///   ↓
/// Ville
///
/// Chaque sélection parentale réinitialise les sélections enfants devenues
/// invalides.
///
/// Exemple :
///
/// Burkina Faso
///   → Centre
///      → Ouagadougou
///
/// Si le pays change, la région et la ville sont automatiquement effacées.
class DropdownLinkedTest extends StatefulWidget {
  const DropdownLinkedTest({super.key});

  @override
  State<DropdownLinkedTest> createState() => _DropdownLinkedTestState();
}

class _DropdownLinkedTestState extends State<DropdownLinkedTest> {
  DropdownPlaygroundCountry? _selectedCountry;
  DropdownPlaygroundRegion? _selectedRegion;
  DropdownPlaygroundCity? _selectedCity;

  // ==========================================================================
  // DATA FILTERING
  // ==========================================================================

  List<DropdownPlaygroundRegion> get _availableRegions {
    final DropdownPlaygroundCountry? country = _selectedCountry;

    if (country == null) {
      return const <DropdownPlaygroundRegion>[];
    }

    return DropdownPlaygroundData.regions
        .where(
          (DropdownPlaygroundRegion region) => region.countryId == country.id,
        )
        .toList();
  }

  List<DropdownPlaygroundCity> get _availableCities {
    final DropdownPlaygroundRegion? region = _selectedRegion;

    if (region == null) {
      return const <DropdownPlaygroundCity>[];
    }

    return DropdownPlaygroundData.cities
        .where((DropdownPlaygroundCity city) => city.regionId == region.id)
        .toList();
  }

  // ==========================================================================
  // COUNTRY
  // ==========================================================================

  void _onCountryChanged(DropdownPlaygroundCountry? country) {
    setState(() {
      _selectedCountry = country;
      _selectedRegion = null;
      _selectedCity = null;
    });
  }

  // ==========================================================================
  // REGION
  // ==========================================================================

  void _onRegionChanged(DropdownPlaygroundRegion? region) {
    setState(() {
      _selectedRegion = region;
      _selectedCity = null;
    });
  }

  // ==========================================================================
  // CITY
  // ==========================================================================

  void _onCityChanged(DropdownPlaygroundCity? city) {
    setState(() {
      _selectedCity = city;
    });
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext glass = GlassLayoutScope.of(context);

    return GlassSurfaceContainer(
      padding: EdgeInsets.all(glass.spacing(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassSectionHeader(
            title: 'Dropdowns liés',
            subtitle: 'Pays → Région → Ville',
            icon: Icons.account_tree_rounded,
          ),
          SizedBox(height: glass.spacing(16)),
          GlassResponsiveGrid(
            spacing: glass.spacing(12),
            runSpacing: glass.spacing(12),
            mobileColumns: 1,
            tabletColumns: 2,
            desktopColumns: 3,
            expandItems: true,
            children: [
              _buildCountryDropdown(),
              _buildRegionDropdown(),
              _buildCityDropdown(),
            ],
          ),
          SizedBox(height: glass.spacing(16)),
          _buildSelectionResult(context, glass),
        ],
      ),
    );
  }

  // ==========================================================================
  // COUNTRY DROPDOWN
  // ==========================================================================

  Widget _buildCountryDropdown() {
    return AfirDropdownText<DropdownPlaygroundCountry>(
      label: 'Pays',
      hintText: 'Sélectionner un pays...',
      items: DropdownPlaygroundData.countries,
      value: _selectedCountry,
      itemLabelExtractor: (DropdownPlaygroundCountry country) => country.name,
      prefixIcon: Icons.public_rounded,
      enableSearch: true,
      searchMinItems: 0,
      sortMode: GlassDropdownSortMode.ascending,
      allowClear: true,
      closeOnSelect: true,
      showItemNumbers: true,
      visibleItemCount: 4,
      onChanged: _onCountryChanged,
    );
  }

  // ==========================================================================
  // REGION DROPDOWN
  // ==========================================================================

  Widget _buildRegionDropdown() {
    final bool enabled = _selectedCountry != null;

    return AfirDropdownText<DropdownPlaygroundRegion>(
      label: 'Région',
      hintText: enabled
          ? 'Sélectionner une région...'
          : 'Sélectionnez d’abord un pays',
      items: _availableRegions,
      value: _selectedRegion,
      itemLabelExtractor: (DropdownPlaygroundRegion region) => region.name,
      prefixIcon: Icons.map_rounded,
      enableSearch: true,
      searchMinItems: 0,
      sortMode: GlassDropdownSortMode.ascending,
      allowClear: true,
      closeOnSelect: true,
      showItemNumbers: true,
      visibleItemCount: 4,
      onChanged: enabled ? _onRegionChanged : null,
    );
  }

  // ==========================================================================
  // CITY DROPDOWN
  // ==========================================================================

  Widget _buildCityDropdown() {
    final bool enabled = _selectedRegion != null;

    return AfirDropdownText<DropdownPlaygroundCity>(
      label: 'Ville',
      hintText: enabled
          ? 'Sélectionner une ville...'
          : 'Sélectionnez d’abord une région',
      items: _availableCities,
      value: _selectedCity,
      itemLabelExtractor: (DropdownPlaygroundCity city) => city.name,
      prefixIcon: Icons.location_city_rounded,
      enableSearch: true,
      searchMinItems: 0,
      sortMode: GlassDropdownSortMode.ascending,
      allowClear: true,
      closeOnSelect: true,
      showItemNumbers: true,
      visibleItemCount: 4,
      onChanged: enabled ? _onCityChanged : null,
    );
  }

  // ==========================================================================
  // RESULT
  // ==========================================================================

  Widget _buildSelectionResult(BuildContext context, GlassLayoutContext glass) {
    final String countryText =
        _selectedCountry?.name ?? 'Aucun pays sélectionné';

    final String regionText =
        _selectedRegion?.name ?? 'Aucune région sélectionnée';

    final String cityText = _selectedCity?.name ?? 'Aucune ville sélectionnée';

    final bool completeSelection =
        _selectedCountry != null &&
        _selectedRegion != null &&
        _selectedCity != null;

    return GlassSurfaceContainer(
      padding: EdgeInsets.all(glass.spacing(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                completeSelection
                    ? Icons.check_circle_rounded
                    : Icons.info_outline_rounded,
                size: 20,
              ),
              SizedBox(width: glass.spacing(8)),
              Text(
                completeSelection ? 'Sélection complète' : 'Sélection actuelle',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          SizedBox(height: glass.spacing(10)),
          _buildResultLine(
            context: context,
            icon: Icons.public_rounded,
            label: 'Pays',
            value: countryText,
          ),
          SizedBox(height: glass.spacing(6)),
          _buildResultLine(
            context: context,
            icon: Icons.map_rounded,
            label: 'Région',
            value: regionText,
          ),
          SizedBox(height: glass.spacing(6)),
          _buildResultLine(
            context: context,
            icon: Icons.location_city_rounded,
            label: 'Ville',
            value: cityText,
          ),
          if (completeSelection) ...[
            SizedBox(height: glass.spacing(10)),
            Text(
              'IDs : '
              '${_selectedCountry!.id} / '
              '${_selectedRegion!.id} / '
              '${_selectedCity!.id}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResultLine({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.bodyMedium,
              children: [
                TextSpan(
                  text: '$label : ',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                TextSpan(text: value),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
