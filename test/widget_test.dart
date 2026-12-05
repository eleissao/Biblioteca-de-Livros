import 'package:flutter_test/flutter_test.dart';
import 'package:livro/app/theme/theme_registry.dart';
import 'package:livro/features/reader/reader_settings.dart';

void main() {
  group('registro de temas', () {
    test('tem exatamente os cinco temas previstos', () {
      expect(appThemes, hasLength(5));
      expect(
        appThemes.map((theme) => theme.id),
        containsAll(<String>['light', 'dark', 'friends', 'greys', 'ouat']),
      );
    });

    test('resolve um id desconhecido para o tema claro', () {
      expect(resolveTheme('inexistente').id, 'light');
      expect(resolveTheme(null).id, 'light');
      expect(resolveTheme('dark').id, 'dark');
    });

    test('cada tema tem paleta de prévia e fontes definidas', () {
      for (final theme in appThemes) {
        expect(theme.previewPalette, isNotEmpty);
        expect(theme.displayFont, isNotEmpty);
        expect(theme.bodyFont, isNotEmpty);
      }
    });
  });

  group('preferências de leitura', () {
    test('ida e volta pelo JSON preserva os valores', () {
      const settings = ReaderSettings(
        mode: ReaderMode.adapted,
        fontSize: 22,
        lineHeight: 1.9,
        margins: 32,
        fontFamily: 'Nunito',
        textColor: 0xFF101010,
        backgroundColor: 0xFFF0EAD6,
      );
      final restored = ReaderSettings.fromJson(settings.toJson());
      expect(restored.mode, ReaderMode.adapted);
      expect(restored.fontSize, 22);
      expect(restored.lineHeight, 1.9);
      expect(restored.margins, 32);
      expect(restored.fontFamily, 'Nunito');
      expect(restored.textColor, 0xFF101010);
      expect(restored.backgroundColor, 0xFFF0EAD6);
    });

    test('JSON inválido cai nos padrões', () {
      expect(ReaderSettings.fromJson(null).mode, ReaderMode.original);
      expect(ReaderSettings.fromJson('quebrado').fontSize, 18);
    });

    test('valores fora da faixa são limitados', () {
      final settings = ReaderSettings.fromJson(<String, Object?>{
        'fontSize': 200,
        'lineHeight': 0.1,
        'margins': -5,
      });
      expect(settings.fontSize, lessThanOrEqualTo(34));
      expect(settings.lineHeight, greaterThanOrEqualTo(1.2));
      expect(settings.margins, greaterThanOrEqualTo(8));
    });
  });
}
