import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/previews/form/afir_slider.dart';
import 'package:universal_glass_example/previews/form/afir_text_field.dart';
import 'package:universal_glass_example/previews/form/afir_dropdown_text.dart';
import 'package:universal_glass_example/previews/form/afir_phone_input.dart';

class ModalFormContent extends StatefulWidget {
  const ModalFormContent({super.key});

  @override
  State<ModalFormContent> createState() => ModalFormContentState();
}

class ModalFormContentState extends State<ModalFormContent> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _city = TextEditingController();
  final _bio = TextEditingController();
  double _rectValue = 60;

  double _bValue = 40;

  double _value = 20;
  String? _type = 'Particulier';
  final _types = const ['Particulier', 'Professionnel', 'Entreprise'];

  final _phoneKey = GlobalKey<UniversalGlassPhoneInputState>();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _city.dispose();
    _bio.dispose();
    super.dispose();
  }

  bool validate() {
    final state = _phoneKey.currentState;
    final phoneValid = state?.validate(state.controller.text) ?? true;
    // ajoute tes autres validations ici
    return phoneValid;
  }

  @override
  Widget build(BuildContext context) {
    return GlassResponsiveGrid(
      mobileColumns: 1,
      tabletColumns: 2,
      desktopColumns: 2,
      spacing: 16,
      runSpacing: 16,
      itemWidth: GlassGridItemWidth.fill,
      expandItems: true,
      children: [
        AfirTextField(
          controller: _name,
          label: 'Nom',
          hintText: 'Votre nom',
          prefixIcon: Icons.person_outline_rounded,
          textInputAction: TextInputAction.next,
        ),
        AfirTextField(
          controller: _email,
          label: 'Email',
          hintText: 'exemple@email.com',
          prefixIcon: Icons.mail_outline_rounded,
          keyboardType: TextInputType.emailAddress,
        ),
        // Phone avec ton wrapper AfirPhoneInput
        AfirPhoneInput(
          controller: _phone,
          validationKey: _phoneKey,
          label: 'Téléphone',
          initialCountryIsoCode: 'BF',
          required: true,
          maxPhoneDigits: 8,
          phoneFormatGroups: const [2, 2, 2, 2],
          showOperatorBadge: true,
        ),
        AfirTextField(
          controller: _city,
          label: 'Ville',
          hintText: 'Votre ville',
          prefixIcon: Icons.location_on_outlined,
        ),
        AfirTextField(
          controller: _bio,
          label: 'Description',
          hintText: 'Présentez-vous...',
          prefixIcon: Icons.notes_rounded,
        ),
        AfirDropdownText<String>(
          label: 'Type de profil',
          hintText: 'Choisissez un type',
          prefixIcon: Icons.badge_outlined,
          items: _types,
          value: _type,
          itemLabelExtractor: (e) => e,
          onChanged: (v) => setState(() => _type = v),
        ),

        // BUSSEAU - effet creusé
AfirSlider(
  label: "Busseau",
  value: _rectValue,
  min: 0, max: 100,
  tickMark: GlassSliderTickMark.line,
  tooltipShape: GlassSliderTooltipShape.rectangular,
  //transform: const GlassControlTransform.busseau(depth: 8, bevel: 4),
 
  onChanged: (v) => setState(() => _rectValue = v),
),

 // BUSSEAU - effet creusé
AfirSlider(
  label: "Busseau",
  value: _bValue,
  min: 0, max: 100,
  showTicks: false,
  tickMark: GlassSliderTickMark.dot,
  tooltipShape: GlassSliderTooltipShape.rectangular,
  //transform: const GlassControlTransform.relief(depth: 8),

  onChanged: (v) => setState(() => _bValue = v),
),

AfirSlider(
  value: _value,
  min: 0,
  max: 100,
  showValueInput: true,
  decimalPlaces: 1,
  step: 0.1,
  onChanged: (value) {
    setState(() => _value = value);
  },
)
      ],
    );
  }
}
