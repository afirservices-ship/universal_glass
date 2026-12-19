# Changelog
## 2.2.2

### Corrections et améliorations

- Amélioration du positionnement vertical et du dimensionnement du texte dans les champs de saisie.
- Harmonisation de la taille du texte indicatif (hint) du champ téléphone avec celle du texte saisi.
- Correction de l'exécution du callback `onPressed` lors de la sélection d'un élément du menu latéral.
- Amélioration du calcul des espacements verticaux en fonction de la taille du texte et du facteur d'échelle.

## 2.2.1

### Maintenance
- Suppression des logs de débogage et d'exécution inutiles.
- Nettoyage des sorties console sans modification du comportement des composants.
- Conservation de la logique existante et des traitements fonctionnels.

## 2.2.0

### ✨ New Components

- Added `GenericCard` and `GenericCardDetail` with customizable effects, metadata, actions, and detail layouts.
- Added reusable card effects presets and centralized effects resolution.
- Added `GenericCarousel` and enhanced carousel components with responsive layouts, animations, indicators, and parallax effects.
- Added `GlassMenu`, `GlassPopupMenu`, and `GlassSidebarMenu` with reusable menu items and controllers.
- Added `GlassLuminousSeparator` for luminous visual separation.
- Added `GlassResultState` for reusable result and feedback states.
- Expanded the reusable component collection with new actions, controls, and interface elements.

### 🚀 Improvements

- Refactored the public component architecture and expanded the package exports.
- Improved `GlassScaffold`, `UniversalAppBar`, and mobile navigation menus.
- Refactored `GlassSurfaceContainer` with dedicated rendering, layers, styles, and effects resolution.
- Improved `GlassButton`, `GlassDialog`, `GlassTooltip`, and `GlassToggle`.
- Expanded form components with reusable headers, sections, bodies, footers, and actions.
- Enhanced input components with date pickers, dropdowns, autocomplete, rich text, suggestions, and phone input improvements.
- Improved modal and modal wizard components with reusable controllers, headers, footers, and steppers.
- Enhanced sliders with ticks, tooltips, track customization, and value input.
- Improved grid components and responsive layout handling.
- Enhanced toast management, visual presentation, and controller architecture.
- Improved card metadata, bubble actions, and component customization.
- Improved theme, appearance, and layout integration across reusable components.

### 📱 Example Application

- Expanded the example application with new component demonstrations and previews.
- Added article browsing and filtering features.
- Added favorites management.
- Added real estate and villa demonstration features.
- Improved appearance settings and component playgrounds.
- Added supporting assets and demonstration data.

### 🧪 Tests and Stability

- Updated component and controller tests.
- Added tests for gradient presets.
- Improved test coverage and consistency across the package.

## 2.1.2

### ✨ Improvements

- Added customizable input font size through `GlassInputStyle`.
- Added centralized input font size defaults through `AppConstants`.
- Improved input appearance customization with configurable field height, padding, border radius, blur, background opacity, borders, shadows, and hover effects.
- Improved the separation between global appearance settings and component-specific settings.
- Improved the public package API and package architecture.
- Improved documentation for glass inputs and appearance customization.
- Updated package documentation and examples for the new `2.1.2` release.

### 🐛 Fixes

- Fixed input appearance configuration inconsistencies.
- Improved handling of input style defaults.
- Improved consistency between Universal Glass input styling and appearance configuration.

## 2.1.1

### ✨ Improvements

- Refined the appearance and theme system for greater flexibility and consistency.
- Added independent appearance profiles for Aqua, Classic, Light, and Dark modes.
- Improved theme persistence and migration from previous configuration formats.
- Enhanced glass surfaces, gradients, borders, shadows, glow, and hover effects.
- Improved reusable dialogs, modals, forms, inputs, toasts, and tooltips.
- Enhanced phone input support with country and operator data management.
- Improved the public API and overall package organization.
- Updated the example application and appearance settings experience.

### 🐛 Fixes

- Fixed several appearance and theme persistence issues.
- Fixed gradient density and related configuration handling.
- Improved UI consistency across glass components and settings.
- Improved package stability and test coverage.

## 2.1.0

### ✨ Improvements

- Prepared the package for pub.dev publication.
- Added GitHub homepage and repository metadata.
- Improved package structure and reusable glassmorphism components.
- Updated package metadata and versioning.

## 1.0.0

### 🎉 Initial Release

- Introduced the reusable Universal Glass Flutter UI component library.
- Added glassmorphism effects and reusable glass components.
- Added `UniversalAppBar` and tab support.
- Added `GlassButton` and `UniversalGlassButton`.
- Added `GlassThemeProvider` with theme persistence.
- Added reusable glass toggles and physical controls.
- Added Flutter and Riverpod integration.