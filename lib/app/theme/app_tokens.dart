import 'package:material_ui/material_ui.dart';

/// Tokens visuais do aplicativo.
///
/// As telas nunca verificam qual tema está ativo. Elas leem cores e formas do
/// [Theme] e os campos extras daqui via `Theme.of(context).extension<AppTokens>()`.
/// Assim, um tema novo é apenas uma nova entrada no registro.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.id,
    required this.name,
    required this.description,
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.success,
    required this.warning,
    required this.danger,
    required this.radiusSmall,
    required this.radiusMedium,
    required this.radiusLarge,
    required this.displayFont,
    required this.bodyFont,
    required this.previewPalette,
    this.backdrop,
    this.emblem,
  });

  final String id;
  final String name;
  final String description;
  final Brightness brightness;

  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color onSecondary;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color success;
  final Color warning;
  final Color danger;

  final double radiusSmall;
  final double radiusMedium;
  final double radiusLarge;

  final String displayFont;
  final String bodyFont;

  final List<Color> previewPalette;

  /// Desenho de fundo específico do tema. Nulo nos temas tradicionais.
  final CustomPainter Function(AppTokens tokens)? backdrop;

  /// Pequeno emblema do tema, usado no cabeçalho e na galeria.
  final CustomPainter Function(AppTokens tokens)? emblem;

  bool get isDark => brightness == Brightness.dark;

  BorderRadius get smallRadius => BorderRadius.circular(radiusSmall);
  BorderRadius get mediumRadius => BorderRadius.circular(radiusMedium);
  BorderRadius get largeRadius => BorderRadius.circular(radiusLarge);

  @override
  AppTokens copyWith({
    String? id,
    String? name,
    String? description,
    Brightness? brightness,
    Color? background,
    Color? surface,
    Color? surfaceVariant,
    Color? primary,
    Color? onPrimary,
    Color? secondary,
    Color? onSecondary,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? success,
    Color? warning,
    Color? danger,
    double? radiusSmall,
    double? radiusMedium,
    double? radiusLarge,
    String? displayFont,
    String? bodyFont,
    List<Color>? previewPalette,
    CustomPainter Function(AppTokens tokens)? backdrop,
    CustomPainter Function(AppTokens tokens)? emblem,
  }) {
    return AppTokens(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      brightness: brightness ?? this.brightness,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      radiusSmall: radiusSmall ?? this.radiusSmall,
      radiusMedium: radiusMedium ?? this.radiusMedium,
      radiusLarge: radiusLarge ?? this.radiusLarge,
      displayFont: displayFont ?? this.displayFont,
      bodyFont: bodyFont ?? this.bodyFont,
      previewPalette: previewPalette ?? this.previewPalette,
      backdrop: backdrop ?? this.backdrop,
      emblem: emblem ?? this.emblem,
    );
  }

  @override
  AppTokens lerp(ThemeExtension<AppTokens>? other, double t) {
    if (other is! AppTokens) {
      return this;
    }
    return AppTokens(
      id: t < 0.5 ? id : other.id,
      name: t < 0.5 ? name : other.name,
      description: t < 0.5 ? description : other.description,
      brightness: t < 0.5 ? brightness : other.brightness,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      onSecondary: Color.lerp(onSecondary, other.onSecondary, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      radiusSmall: lerpDouble(radiusSmall, other.radiusSmall, t),
      radiusMedium: lerpDouble(radiusMedium, other.radiusMedium, t),
      radiusLarge: lerpDouble(radiusLarge, other.radiusLarge, t),
      displayFont: t < 0.5 ? displayFont : other.displayFont,
      bodyFont: t < 0.5 ? bodyFont : other.bodyFont,
      previewPalette: t < 0.5 ? previewPalette : other.previewPalette,
      backdrop: t < 0.5 ? backdrop : other.backdrop,
      emblem: t < 0.5 ? emblem : other.emblem,
    );
  }

  static double lerpDouble(double a, double b, double t) => a + (b - a) * t;
}

extension AppTokensContext on BuildContext {
  AppTokens get tokens => Theme.of(this).extension<AppTokens>()!;
}
