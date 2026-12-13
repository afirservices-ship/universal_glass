
import 'package:flutter/material.dart';

import 'package:universal_glass/enums/glass_enums.dart';

/// Transformation visuelle optionnelle appliquée aux contrôles Universal Glass.
///
/// Cette classe définit les effets de relief indépendamment de la logique
/// fonctionnelle du contrôle.
///
/// Les transformations peuvent être utilisées sur des boutons, des curseurs,
/// des cartes et d'autres contrôles personnalisés.
///
/// Exemple :
///
/// ```dart
/// const GlassControlTransform transform =
///     GlassControlTransform.relief(depth: 3);
/// ```
///
/// Exemple avec un effet 3D :
///
/// ```dart
/// const GlassControlTransform transform =
///     GlassControlTransform.threeD(depth: 6);
/// ```
///
/// Exemple avec un effet néon :
///
/// ```dart
/// const GlassControlTransform transform =
///     GlassControlTransform.neon(depth: 10);
/// ```
///
/// La configuration peut être sérialisée avec [toJson] et restaurée
/// avec [GlassControlTransform.fromJson].
class GlassControlTransform {
  /// Profondeur maximale autorisée pour les calculs graphiques.
  static const double _maxDepth = 100.0;

  /// Nombre maximal de couches pour le relief extrudé.
  static const int _maxExtrudedLayers = 12;

  /// Type de relief appliqué au contrôle.
  final GlassRelief relief;

  /// Profondeur configurée du relief.
  ///
  /// Cette valeur reste stable pendant les interactions.
  final double depth;

  /// Intensité configurée du biseau.
  final double bevel;

  /// Indique si le contrôle est actuellement pressé.
  final bool isPressed;

  const GlassControlTransform({
    this.relief = GlassRelief.flat,
    this.depth = 4,
    this.bevel = 2,
    this.isPressed = false,
  });

  /// Transformation sans relief.
  const GlassControlTransform.flat()
      : this(
          relief: GlassRelief.flat,
        );

  /// Relief classique.
  const GlassControlTransform.relief({
    double depth = 3,
  }) : this(
          relief: GlassRelief.relief,
          depth: depth,
        );

  /// Relief 3D.
  const GlassControlTransform.threeD({
    double depth = 6,
  }) : this(
          relief: GlassRelief.threeD,
          depth: depth,
        );

  /// Effet biseauté.
  const GlassControlTransform.busseau({
    double depth = 8,
    double bevel = 4,
  }) : this(
          relief: GlassRelief.busseau,
          depth: depth,
          bevel: bevel,
        );

  /// État enfoncé.
  const GlassControlTransform.pressed({
    double depth = 2,
  }) : this(
          relief: GlassRelief.pressed,
          depth: depth,
          isPressed: true,
        );

  /// Relief concave.
  const GlassControlTransform.concave({
    double depth = 8,
    double bevel = 4,
  }) : this(
          relief: GlassRelief.concave,
          depth: depth,
          bevel: bevel,
        );

  /// Relief convexe.
  const GlassControlTransform.convex({
    double depth = 6,
    double bevel = 3,
  }) : this(
          relief: GlassRelief.convex,
          depth: depth,
          bevel: bevel,
        );

  /// Effet neumorphique doux.
  const GlassControlTransform.softNeumorph({
    double depth = 6,
  }) : this(
          relief: GlassRelief.softNeumorph,
          depth: depth,
        );

  /// Effet néon.
  const GlassControlTransform.neon({
    double depth = 10,
  }) : this(
          relief: GlassRelief.neon,
          depth: depth,
        );

  /// Effet chanfreiné.
  const GlassControlTransform.chamfer({
    double bevel = 3,
  }) : this(
          relief: GlassRelief.chamfer,
          bevel: bevel,
        );

  /// Effet extrudé.
  const GlassControlTransform.extrudedLong({
    double depth = 12,
  }) : this(
          relief: GlassRelief.extrudedLong,
          depth: depth,
        );

  /// Indique si aucune transformation visuelle n'est appliquée.
  bool get isFlat => relief == GlassRelief.flat;

  /// Profondeur sûre pour les calculs graphiques.
  ///
  /// Les valeurs non finies sont remplacées par zéro.
  double get _safeDepth {
    if (!depth.isFinite) {
      return 0;
    }

    return depth.clamp(0.0, _maxDepth).toDouble();
  }

  /// Biseau sûr pour les calculs graphiques.
  double get _safeBevel {
    if (!bevel.isFinite) {
      return 0;
    }

    return bevel.clamp(0.0, _maxDepth).toDouble();
  }

  /// Profondeur visuelle effective.
  ///
  /// La profondeur configurée n'est jamais modifiée :
  /// pendant l'appui, seule la profondeur utilisée pour le rendu est réduite.
  double get effectiveDepth {
    final double factor = isPressed ? 0.5 : 1.0;

    return (_safeDepth * factor).clamp(0.0, _maxDepth).toDouble();
  }

  /// Retourne une copie avec les propriétés spécifiées modifiées.
  GlassControlTransform copyWith({
    GlassRelief? relief,
    double? depth,
    double? bevel,
    bool? isPressed,
  }) {
    return GlassControlTransform(
      relief: relief ?? this.relief,
      depth: depth ?? this.depth,
      bevel: bevel ?? this.bevel,
      isPressed: isPressed ?? this.isPressed,
    );
  }

  /// Retourne une copie adaptée à l'état pressé ou relâché.
  ///
  /// La profondeur d'origine est conservée pour éviter toute réduction
  /// cumulative lorsque plusieurs copies sont créées successivement.
  GlassControlTransform copyWithPressed(bool pressed) {
    return copyWith(isPressed: pressed);
  }

  /// Crée une ombre portée.
  BoxShadow _shadow({
    required Color color,
    required Offset offset,
    required double blurRadius,
    double spreadRadius = 0,
  }) {
    return BoxShadow(
      color: color,
      offset: offset,
      blurRadius: blurRadius.clamp(0.0, _maxDepth).toDouble(),
      spreadRadius: spreadRadius.clamp(0.0, _maxDepth).toDouble(),
    );
  }

  /// Produit une décoration avec un dégradé radial.
  ///
  /// Cette méthode conserve la couleur de base pour éviter de dépendre
  /// obligatoirement d'une couleur de fond explicite.
  RadialGradient _radialGradient({
    required List<Color> colors,
    AlignmentGeometry center = Alignment.center,
    double radius = 0.9,
  }) {
    return RadialGradient(
      colors: colors,
      center: center,
      radius: radius,
    );
  }

  /// Applique le relief à une décoration existante.
  ///
  /// [base] représente la décoration initiale.
  ///
  /// [active] représente la couleur active du contrôle.
  ///
  /// [bg] représente la couleur de fond de référence. Lorsqu'elle est
  /// disponible, elle sert à calculer les gradients du relief.
  ///
  /// Important :
  /// cette méthode modifie la décoration qu'on lui fournit. Les variantes
  /// qui définissent leurs propres gradients, bordures ou ombres peuvent
  /// remplacer ceux de [base].
  ///
  /// Pour les surfaces vitrées, il est recommandé d'appliquer le relief
  /// sur une décoration extérieure dédiée, afin de ne pas remplacer
  /// involontairement les décorations du moteur de surface.
  BoxDecoration decorate(
    BoxDecoration base,
    Color active,
    Color bg,
  ) {
    final double d = effectiveDepth;
    final double b = _safeBevel;

    final Color background = base.color ?? bg;
    final Color safeBackground = background;

    switch (relief) {
      case GlassRelief.flat:
        return base;

      case GlassRelief.relief:
        return base.copyWith(
          boxShadow: [
            _shadow(
              color: Colors.black.withValues(
                alpha: isPressed ? 0.18 : 0.25,
              ),
              offset: Offset(0, d),
              blurRadius: d * 1.5,
            ),
            _shadow(
              color: Colors.white.withValues(alpha: 0.15),
              offset: Offset(0, isPressed ? 0 : -1),
              blurRadius: 1,
            ),
          ],
        );

      case GlassRelief.embossed:
        return base.copyWith(
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.12),
            width: (b / 2).clamp(0.0, 2.0).toDouble(),
          ),
          boxShadow: [
            _shadow(
              color: Colors.white.withValues(alpha: 0.20),
              offset: const Offset(-1, -1),
              blurRadius: 1,
            ),
            _shadow(
              color: Colors.black.withValues(alpha: 0.30),
              offset: Offset(d / 2, d / 2),
              blurRadius: d,
            ),
          ],
        );

      case GlassRelief.threeD:
        return base.copyWith(
          boxShadow: [
            _shadow(
              color: Colors.black.withValues(
                alpha: isPressed ? 0.25 : 0.40,
              ),
              offset: Offset(0, d),
              blurRadius: d,
            ),
            _shadow(
              color: active.withValues(alpha: 0.15),
              offset: Offset(0, isPressed ? 0 : 1),
              blurRadius: b,
            ),
          ],
        );

      case GlassRelief.busseau:
        return base.copyWith(
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.20),
            width: 1,
          ),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withValues(alpha: 0.15),
              safeBackground.withValues(alpha: 0.30),
            ],
          ),
          boxShadow: [
            _shadow(
              color: Colors.white.withValues(alpha: 0.25),
              offset: Offset(-b / 2, -b / 2),
              blurRadius: 1,
            ),
            _shadow(
              color: Colors.black.withValues(alpha: 0.35),
              offset: Offset(b / 2, b / 2),
              blurRadius: b,
            ),
          ],
        );

      case GlassRelief.pressed:
        return base.copyWith(
          color: safeBackground.withValues(
            alpha: isPressed ? 0.12 : 0.18,
          ),
          border: Border.all(
            color: Colors.black.withValues(alpha: 0.40),
            width: 1,
          ),
          boxShadow: [
            _shadow(
              color: Colors.black.withValues(alpha: 0.40),
              offset: Offset(b / 2, b / 2),
              blurRadius: b / 2,
            ),
          ],
        );

      case GlassRelief.concave:
        return base.copyWith(
          gradient: _radialGradient(
            colors: [
              Colors.black.withValues(
                alpha: isPressed ? 0.25 : 0.35,
              ),
              safeBackground,
            ],
          ),
          border: Border.all(
            color: Colors.black.withValues(alpha: 0.50),
            width: 1,
          ),
          boxShadow: [
            _shadow(
              color: Colors.white.withValues(alpha: 0.08),
              offset: Offset(-b / 2, -b / 2),
              blurRadius: 1,
            ),
          ],
        );

      case GlassRelief.convex:
        return base.copyWith(
          gradient: _radialGradient(
            colors: [
              Colors.white.withValues(alpha: 0.25),
              safeBackground.withValues(alpha: 0.18),
            ],
            center: const Alignment(-0.3, -0.3),
          ),
          boxShadow: [
            _shadow(
              color: Colors.black.withValues(alpha: 0.35),
              offset: Offset(0, d),
              blurRadius: d,
            ),
            _shadow(
              color: Colors.white.withValues(alpha: 0.20),
              offset: const Offset(0, -1),
              blurRadius: 1,
            ),
          ],
        );

      case GlassRelief.softNeumorph:
        return base.copyWith(
          boxShadow: [
            _shadow(
              color: Colors.white.withValues(alpha: 0.12),
              offset: Offset(-d / 2, -d / 2),
              blurRadius: d,
            ),
            _shadow(
              color: Colors.black.withValues(alpha: 0.35),
              offset: Offset(d / 2, d / 2),
              blurRadius: d,
            ),
          ],
        );

      case GlassRelief.neon:
        return base.copyWith(
          boxShadow: [
            _shadow(
              color: active.withValues(
                alpha: isPressed ? 0.60 : 0.90,
              ),
              offset: Offset.zero,
              blurRadius: d,
              spreadRadius: 1,
            ),
            _shadow(
              color: active.withValues(alpha: 0.40),
              offset: Offset.zero,
              blurRadius: d * 2,
              spreadRadius: 2,
            ),
            _shadow(
              color: active.withValues(alpha: 0.15),
              offset: Offset.zero,
              blurRadius: d * 3,
              spreadRadius: 4,
            ),
          ],
        );

      case GlassRelief.chamfer:
        return base.copyWith(
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.18),
            width: (b / 2).clamp(1.0, 2.0).toDouble(),
          ),
          boxShadow: [
            _shadow(
              color: Colors.black.withValues(alpha: 0.35),
              offset: Offset(b, b),
              blurRadius: b,
            ),
            _shadow(
              color: Colors.white.withValues(alpha: 0.12),
              offset: Offset(-b / 2, -b / 2),
              blurRadius: 1,
            ),
          ],
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.fromRGBO(255, 255, 255, 0.10),
              Colors.transparent,
              Color.fromRGBO(0, 0, 0, 0.15),
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        );

      case GlassRelief.extrudedLong:
        final int layerCount = d.ceil().clamp(
          0,
          _maxExtrudedLayers,
        );

        return base.copyWith(
          boxShadow: [
            for (int index = 1; index <= layerCount; index++)
              _shadow(
                color: Colors.black.withValues(
                  alpha: (0.35 - index * 0.02)
                      .clamp(0.05, 0.35)
                      .toDouble(),
                ),
                offset: Offset(index * 0.6, index * 0.6),
                blurRadius: 0,
              ),
            _shadow(
              color: Colors.white.withValues(alpha: 0.15),
              offset: const Offset(0, -1),
              blurRadius: 1,
            ),
          ],
        );

      case GlassRelief.hardNeumorph:
        return base.copyWith(
          boxShadow: [
            _shadow(
              color: Colors.white.withValues(alpha: 0.18),
              offset: Offset(-d, -d),
              blurRadius: d,
            ),
            _shadow(
              color: Colors.black.withValues(alpha: 0.50),
              offset: Offset(d, d),
              blurRadius: d,
            ),
          ],
        );
    }
  }

  /// Construit la décoration du thumb d'un contrôle.
  ///
  /// L'état pressé est pris en compte sans modifier la profondeur configurée.
  BoxDecoration thumbDecoration(Color active) {
    final BoxDecoration base = BoxDecoration(
      color: active.withValues(
        alpha: isPressed ? 0.12 : 0.18,
      ),
      shape: BoxShape.circle,
    );

    if (isFlat) {
      return base;
    }

    return decorate(
      base,
      active,
      active,
    );
  }

  /// Sérialise la transformation pour la persistance.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'relief': relief.name,
      'depth': depth,
      'bevel': bevel,
      'isPressed': isPressed,
    };
  }

  /// Restaure une transformation depuis une représentation JSON.
  ///
  /// Les valeurs absentes ou invalides utilisent les valeurs par défaut.
  factory GlassControlTransform.fromJson(
    Map<String, dynamic> json,
  ) {
    GlassRelief resolvedRelief = GlassRelief.flat;

    final Object? rawRelief = json['relief'];

    if (rawRelief is String) {
      for (final GlassRelief value in GlassRelief.values) {
        if (value.name == rawRelief) {
          resolvedRelief = value;
          break;
        }
      }
    }

    final Object? rawDepth = json['depth'];
    final Object? rawBevel = json['bevel'];
    final Object? rawPressed = json['isPressed'];

    final double parsedDepth = rawDepth is num
        ? rawDepth.toDouble()
        : 4.0;

    final double parsedBevel = rawBevel is num
        ? rawBevel.toDouble()
        : 2.0;

    return GlassControlTransform(
      relief: resolvedRelief,
      depth: parsedDepth.isFinite ? parsedDepth : 4.0,
      bevel: parsedBevel.isFinite ? parsedBevel : 2.0,
      isPressed: rawPressed is bool ? rawPressed : false,
    );
  }
}

