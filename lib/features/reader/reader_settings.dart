import 'package:material_ui/material_ui.dart';

/// Modo de leitura.
enum ReaderMode { original, adapted }

/// Preferências do leitor, independentes do tema do aplicativo.
///
/// O tema muda a aparência da biblioteca e das configurações; estas cores e
/// medidas controlam apenas o texto no modo adaptado.
@immutable
class ReaderSettings {
  const ReaderSettings({
    this.mode = ReaderMode.original,
    this.fontSize = 18,
    this.lineHeight = 1.65,
    this.margins = 24,
    this.fontFamily = 'Literata',
    this.textColor = 0xFF2B2B2B,
    this.backgroundColor = 0xFFFBF7EF,
  });

  final ReaderMode mode;
  final double fontSize;
  final double lineHeight;
  final double margins;
  final String fontFamily;
  final int textColor;
  final int backgroundColor;

  static const defaults = ReaderSettings();

  /// Paletas prontas para o modo adaptado.
  static const colorPresets = <ReaderColorPreset>[
    ReaderColorPreset('Papel', Color(0xFFFBF7EF), Color(0xFF2B2B2B)),
    ReaderColorPreset('Branco', Color(0xFFFFFFFF), Color(0xFF1A1A1A)),
    ReaderColorPreset('Sépia', Color(0xFFF3E7CF), Color(0xFF4A3A22)),
    ReaderColorPreset('Verde', Color(0xFFE6EFE3), Color(0xFF243024)),
    ReaderColorPreset('Escuro', Color(0xFF14161A), Color(0xFFE6E8EB)),
    ReaderColorPreset('Preto', Color(0xFF000000), Color(0xFFD8D8D8)),
  ];

  ReaderSettings copyWith({
    ReaderMode? mode,
    double? fontSize,
    double? lineHeight,
    double? margins,
    String? fontFamily,
    int? textColor,
    int? backgroundColor,
  }) {
    return ReaderSettings(
      mode: mode ?? this.mode,
      fontSize: fontSize ?? this.fontSize,
      lineHeight: lineHeight ?? this.lineHeight,
      margins: margins ?? this.margins,
      fontFamily: fontFamily ?? this.fontFamily,
      textColor: textColor ?? this.textColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'mode': mode.name,
    'fontSize': fontSize,
    'lineHeight': lineHeight,
    'margins': margins,
    'fontFamily': fontFamily,
    'textColor': textColor,
    'backgroundColor': backgroundColor,
  };

  factory ReaderSettings.fromJson(Object? json) {
    if (json is! Map) {
      return defaults;
    }
    double readDouble(String key, double fallback) {
      final value = json[key];
      return value is num ? value.toDouble() : fallback;
    }

    int readInt(String key, int fallback) {
      final value = json[key];
      return value is num ? value.toInt() : fallback;
    }

    final modeName = json['mode'];
    return ReaderSettings(
      mode: modeName == ReaderMode.adapted.name
          ? ReaderMode.adapted
          : ReaderMode.original,
      fontSize: readDouble('fontSize', defaults.fontSize).clamp(12, 34),
      lineHeight: readDouble('lineHeight', defaults.lineHeight).clamp(1.2, 2.4),
      margins: readDouble('margins', defaults.margins).clamp(8, 64),
      fontFamily: json['fontFamily'] is String
          ? json['fontFamily'] as String
          : defaults.fontFamily,
      textColor: readInt('textColor', defaults.textColor),
      backgroundColor: readInt('backgroundColor', defaults.backgroundColor),
    );
  }
}

@immutable
class ReaderColorPreset {
  const ReaderColorPreset(this.name, this.background, this.text);

  final String name;
  final Color background;
  final Color text;
}

/// Fontes disponíveis no modo adaptado. Todas são empacotadas com o app.
const readerFontOptions = <String>['Literata', 'Inter', 'Cormorant', 'Nunito'];
