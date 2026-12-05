import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

/// Constrói o [ThemeData] a partir dos tokens de um tema.
///
/// Todos os temas passam por aqui, então componentes, tipografia e formas são
/// consistentes. As identidades vêm dos valores dos tokens e dos desenhos.
ThemeData buildThemeData(AppTokens t) {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: t.primary,
        brightness: t.brightness,
      ).copyWith(
        primary: t.primary,
        onPrimary: t.onPrimary,
        secondary: t.secondary,
        onSecondary: t.onSecondary,
        surface: t.surface,
        onSurface: t.textPrimary,
        error: t.danger,
        onError: t.isDark ? t.background : Colors.white,
        outline: t.border,
        outlineVariant: t.border,
        surfaceContainerHighest: t.surfaceVariant,
        surfaceContainerHigh: t.surfaceVariant,
        surfaceContainer: t.surface,
        surfaceContainerLow: t.surface,
        surfaceContainerLowest: t.background,
      );

  final textTheme = _buildTextTheme(t);

  return ThemeData(
    useMaterial3: true,
    brightness: t.brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: t.background,
    canvasColor: t.background,
    fontFamily: t.bodyFont,
    textTheme: textTheme,
    splashFactory: InkSparkle.splashFactory,
    visualDensity: VisualDensity.standard,
    extensions: <ThemeExtension<dynamic>>[t],
    appBarTheme: AppBarThemeData(
      backgroundColor: t.background,
      foregroundColor: t.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.headlineSmall?.copyWith(
        fontFamily: t.displayFont,
        color: t.textPrimary,
      ),
      iconTheme: IconThemeData(color: t.textPrimary),
    ),
    cardTheme: CardThemeData(
      color: t.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: t.largeRadius,
        side: BorderSide(color: t.border),
      ),
    ),
    dividerTheme: DividerThemeData(color: t.border, thickness: 1, space: 1),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: t.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: t.primary.withValues(alpha: 0.14),
      elevation: 0,
      height: 68,
      labelTextStyle: WidgetStatePropertyAll(
        textTheme.labelMedium?.copyWith(color: t.textSecondary),
      ),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? t.primary : t.textSecondary,
          size: 24,
        );
      }),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: t.surface,
      indicatorColor: t.primary.withValues(alpha: 0.14),
      selectedIconTheme: IconThemeData(color: t.primary),
      unselectedIconTheme: IconThemeData(color: t.textSecondary),
      selectedLabelTextStyle: textTheme.labelLarge?.copyWith(color: t.primary),
      unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
        color: t.textSecondary,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: t.primary,
        foregroundColor: t.onPrimary,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: t.mediumRadius),
        textStyle: textTheme.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: t.textPrimary,
        minimumSize: const Size(0, 48),
        side: BorderSide(color: t.border),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: t.mediumRadius),
        textStyle: textTheme.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: t.primary,
        textStyle: textTheme.labelLarge,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: t.textPrimary),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: t.surface,
      hintStyle: textTheme.bodyMedium?.copyWith(color: t.textSecondary),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: t.mediumRadius,
        borderSide: BorderSide(color: t.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: t.mediumRadius,
        borderSide: BorderSide(color: t.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: t.mediumRadius,
        borderSide: BorderSide(color: t.primary, width: 1.6),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: t.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: t.largeRadius),
      titleTextStyle: textTheme.headlineSmall?.copyWith(
        fontFamily: t.displayFont,
        color: t.textPrimary,
      ),
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: t.textSecondary),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: t.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(t.radiusLarge),
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: t.isDark ? t.surfaceVariant : t.textPrimary,
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: t.isDark ? t.textPrimary : t.surface,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: t.mediumRadius),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: t.surface,
      selectedColor: t.primary.withValues(alpha: 0.16),
      side: BorderSide(color: t.border),
      labelStyle: textTheme.labelMedium?.copyWith(color: t.textPrimary),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(t.radiusLarge),
      ),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: t.textSecondary,
      textColor: t.textPrimary,
      shape: RoundedRectangleBorder(borderRadius: t.mediumRadius),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: t.primary,
      linearTrackColor: t.surfaceVariant,
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: t.primary,
      thumbColor: t.primary,
      inactiveTrackColor: t.border,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected) ? t.onPrimary : t.surface;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected) ? t.primary : t.border;
      }),
    ),
  );
}

TextTheme _buildTextTheme(AppTokens t) {
  final display = TextStyle(
    fontFamily: t.displayFont,
    color: t.textPrimary,
    fontWeight: FontWeight.w600,
  );
  final body = TextStyle(fontFamily: t.bodyFont, color: t.textPrimary);
  return TextTheme(
    displayLarge: display.copyWith(fontSize: 52, height: 1.05),
    displayMedium: display.copyWith(fontSize: 40, height: 1.1),
    displaySmall: display.copyWith(fontSize: 32, height: 1.15),
    headlineLarge: display.copyWith(fontSize: 28, height: 1.2),
    headlineMedium: display.copyWith(fontSize: 23, height: 1.25),
    headlineSmall: display.copyWith(fontSize: 20, height: 1.3),
    titleLarge: display.copyWith(fontSize: 19, fontWeight: FontWeight.w600),
    titleMedium: body.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
    titleSmall: body.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
    bodyLarge: body.copyWith(fontSize: 16, height: 1.5),
    bodyMedium: body.copyWith(fontSize: 14, height: 1.5),
    bodySmall: body.copyWith(fontSize: 12, height: 1.45),
    labelLarge: body.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
    labelMedium: body.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.2,
    ),
    labelSmall: body.copyWith(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.3,
    ),
  );
}
