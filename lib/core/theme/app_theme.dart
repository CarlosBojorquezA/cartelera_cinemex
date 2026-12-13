import 'package:flutter/material.dart';

/// Mundo "dulcería": rojo de cubeta de palomitas como cascarón, amarillo
/// mantequilla solo para lo elegido (un elemento encendido por pantalla),
/// blanco grano / carbón cálido como fondos y títulos condensados de menú.
abstract final class AppTheme {
  static const displayFamily = 'BarlowCondensed';

  /// Números alineados en columnas (precios, horarios, distancias).
  static const tabular = [FontFeature.tabularFigures()];

  static final light = _createTheme(_lightScheme);
  static final dark = _createTheme(_darkScheme);

  static const _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFFB3121F), // rojo cubeta
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFFFDAD6),
    onPrimaryContainer: Color(0xFF410005),
    secondary: Color(0xFFF4C542), // mantequilla
    onSecondary: Color(0xFF2A1F00),
    secondaryContainer: Color(0xFFFFE9A8),
    onSecondaryContainer: Color(0xFF241A00),
    // Etiquetas en rojo legible (3D/IMAX, días para estreno).
    tertiary: Color(0xFFB3121F),
    onTertiary: Color(0xFFFFFFFF),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    surface: Color(0xFFFCF9F7), // blanco grano
    onSurface: Color(0xFF1F1A17),
    onSurfaceVariant: Color(0xFF574D47),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF6F1EE),
    surfaceContainer: Color(0xFFF0EAE6),
    surfaceContainerHigh: Color(0xFFEAE3DF),
    surfaceContainerHighest: Color(0xFFE2D9D4),
    outline: Color(0xFF8A7E77),
    outlineVariant: Color(0xFFD8CCC5),
    inverseSurface: Color(0xFF352F2B),
    onInverseSurface: Color(0xFFF8EFEA),
  );

  static const _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFC8202C),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFF5E0E14),
    onPrimaryContainer: Color(0xFFFFDAD6),
    secondary: Color(0xFFF4C542),
    onSecondary: Color(0xFF2A1F00),
    secondaryContainer: Color(0xFF4A3A0A),
    onSecondaryContainer: Color(0xFFFFE9A8),
    tertiary: Color(0xFFFF8F87),
    onTertiary: Color(0xFF410005),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    surface: Color(0xFF16110F), // carbón cálido
    onSurface: Color(0xFFF3EAE5),
    onSurfaceVariant: Color(0xFFC9BCB4),
    surfaceContainerLowest: Color(0xFF100C0A),
    surfaceContainerLow: Color(0xFF1E1815),
    surfaceContainer: Color(0xFF241D1A),
    surfaceContainerHigh: Color(0xFF2E2622),
    surfaceContainerHighest: Color(0xFF3A312C),
    outline: Color(0xFF7D716A),
    outlineVariant: Color(0xFF4A403B),
    inverseSurface: Color(0xFFF3EAE5),
    onInverseSurface: Color(0xFF352F2B),
  );

  static ThemeData _createTheme(ColorScheme scheme) {
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    TextStyle? display(TextStyle? s, {double? spacing}) => s?.copyWith(
      fontFamily: displayFamily,
      fontWeight: FontWeight.w700,
      letterSpacing: spacing,
      height: 1.05,
    );
    final text = base.textTheme.copyWith(
      displaySmall: display(base.textTheme.displaySmall),
      headlineLarge: display(base.textTheme.headlineLarge),
      headlineMedium: display(base.textTheme.headlineMedium),
      headlineSmall: display(base.textTheme.headlineSmall, spacing: 0.2),
      titleLarge: display(base.textTheme.titleLarge, spacing: 0.4),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontFamily: displayFamily,
        fontWeight: FontWeight.w600,
        fontSize: 19,
        letterSpacing: 0.6,
      ),
    );

    return base.copyWith(
      textTheme: text,
      scaffoldBackgroundColor: scheme.surface,
      // Cascarón rojo en ambos temas.
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: text.titleLarge?.copyWith(
          color: scheme.onPrimary,
          fontSize: 26,
          letterSpacing: 0.8,
        ),
      ),
      cardTheme: CardThemeData(
        clipBehavior: Clip.antiAlias,
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        selectedColor: scheme.secondary,
        side: BorderSide.none,
        shape: const StadiumBorder(),
        labelStyle: TextStyle(color: scheme.onSurface),
        secondaryLabelStyle: TextStyle(
          color: scheme.onSecondary,
          fontWeight: FontWeight.w600,
        ),
        checkmarkColor: scheme.onSecondary,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        // Indicador neutro e ícono rojo: el amarillo queda solo para lo elegido.
        indicatorColor: scheme.surfaceContainerHighest,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(
            fontFamily: displayFamily,
            fontWeight: FontWeight.w600,
            fontSize: 15,
            letterSpacing: 0.6,
            color: scheme.onSurface,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          textStyle: const TextStyle(
            fontFamily: displayFamily,
            fontWeight: FontWeight.w700,
            fontSize: 20,
            letterSpacing: 0.8,
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    );
  }
}
