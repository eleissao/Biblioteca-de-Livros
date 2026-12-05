import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:livro/core/file_storage_service_io.dart';

import 'package:livro/app/app.dart';
import 'package:livro/app/providers.dart';
import 'package:livro/app/theme/app_tokens.dart';
import 'package:livro/app/theme/theme_registry.dart';
import 'package:livro/core/app_paths.dart';
import 'package:livro/data/app_database.dart';
import 'package:livro/data/library_repository.dart';
import 'package:livro/data/settings_repository.dart';
import 'package:livro/features/home/home_page.dart';
import 'package:livro/features/library/library_page.dart';
import 'package:livro/features/reader/reader_settings.dart';
import 'package:livro/features/reader/reader_settings_panel.dart';
import 'package:livro/features/settings/settings_page.dart';
import 'package:livro/features/themes/theme_preview.dart';
import 'package:livro/shared/book_cover.dart';
import 'package:livro/shared/theme_swatch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _reader = ReaderSettings(
  mode: ReaderMode.adapted,
  fontSize: 22,
  lineHeight: 1.9,
  margins: 32,
  fontFamily: 'Nunito',
  textColor: 0xFF101010,
  backgroundColor: 0xFFF0EAD6,
);

void main() {
  testWidgets(
    'prévia e aplicação dos cinco temas em telas estreitas e largas',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 640);
      tester.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final settings = _TestSettings(db);
      final container = await _openApp(tester, settings);

      for (final theme in appThemes.reversed) {
        final before = container.read(themeControllerProvider);
        await _openPreview(tester, theme.id);
        final preview = find.byType(ThemePreview);
        final cover = find.descendant(
          of: preview,
          matching: find.byType(BookCover),
        );
        expect(tester.element(cover.first).tokens.id, theme.id);
        expect(container.read(themeControllerProvider), before);

        await tester.tap(
          find.descendant(of: preview, matching: find.text('Biblioteca')).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('2 livros'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Viagem ao centro da Terra'),
          120,
          scrollable: find.descendant(
            of: preview,
            matching: find.byType(Scrollable),
          ),
        );
        expect(find.text('180 páginas'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Aplicar tema'));
        await tester.pumpAndSettle();
        expect(preview, findsNothing);
        expect(tester.widget<ThemeSwatch>(_swatch(theme.id)).selected, isTrue);
        expect(settings.savedTheme, theme.id);

        final navigation = find.byType(NavigationBar);
        for (final (label, page) in [
          ('Início', HomePage),
          ('Biblioteca', LibraryPage),
          ('Ajustes', SettingsPage),
        ]) {
          await tester.tap(
            find.descendant(of: navigation, matching: find.text(label)),
          );
          await tester.pumpAndSettle();
          expect(tester.element(find.byType(page)).tokens.id, theme.id);
          expect(
            tester.takeException(),
            isNull,
            reason: 'Aba $label no tema ${theme.id}',
          );
        }
        final readingSample = find.descendant(
          of: find.byType(ReaderSettingsPanel),
          matching: find.textContaining('Era uma vez um leitor'),
        );
        await tester.scrollUntilVisible(
          readingSample,
          280,
          scrollable: find.descendant(
            of: find.byType(SettingsPage),
            matching: find.byType(Scrollable),
          ),
        );
        final style = tester.widget<Text>(readingSample).style!;
        expect(style.fontFamily, _reader.fontFamily);
        expect(style.fontSize, _reader.fontSize);
        expect(style.color, Color(_reader.textColor));
        expect(container.read(readerSettingsControllerProvider), same(_reader));
        expect(tester.takeException(), isNull);
        await tester.tap(
          find.descendant(of: navigation, matching: find.text('Temas')),
        );
        await tester.pumpAndSettle();
      }

      tester.view.physicalSize = const Size(1180, 820);
      await tester.pumpAndSettle();
      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.selectedIndex, 2);
      expect(tester.element(find.byType(NavigationRail)).tokens.id, 'light');

      await _openPreview(tester, 'ouat');
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(container.read(themeControllerProvider), 'light');
      expect(settings.savedTheme, 'light');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'falha na gravação mantém o tema ativo e permite tentar de novo',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final settings = _TestSettings(db);
      final container = await _openApp(tester, settings);
      await _openPreview(tester, 'dark');

      final pending = Completer<void>();
      settings.pending = pending.future;
      await tester.tap(find.text('Aplicar tema'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Cancelar'))
            .onPressed,
        isNull,
      );
      expect(container.read(themeControllerProvider), 'light');

      pending.completeError(StateError('falha de gravação'));
      await tester.pumpAndSettle();
      expect(
        find.text('Não foi possível salvar o tema. Tente novamente.'),
        findsOneWidget,
      );
      expect(container.read(themeControllerProvider), 'light');
      expect(settings.savedTheme, isNull);

      settings.pending = null;
      await tester.tap(find.text('Aplicar tema'));
      await tester.pumpAndSettle();
      expect(find.byType(ThemePreview), findsNothing);
      expect(container.read(themeControllerProvider), 'dark');
      expect(settings.savedTheme, 'dark');
      expect(tester.takeException(), isNull);
    },
  );
}

Finder _swatch(String id) => find.byWidgetPredicate(
  (widget) => widget is ThemeSwatch && widget.tokens.id == id,
);

Future<void> _openPreview(WidgetTester tester, String id) async {
  await tester.ensureVisible(_swatch(id));
  await tester.pumpAndSettle();
  await tester.tap(_swatch(id));
  await tester.pumpAndSettle();
  expect(find.byType(ThemePreview), findsOneWidget);
}

Future<ProviderContainer> _openApp(
  WidgetTester tester,
  _TestSettings settings,
) async {
  SharedPreferences.setMockInitialValues({});
  final temp = Directory.systemTemp.createTempSync('livro-temas-');
  addTearDown(() => temp.deleteSync(recursive: true));
  final books = [
    BookWithProgress(
      book: BookRow(
        id: 'book',
        title: 'O jardim secreto',
        originalFileName: 'jardim.pdf',
        storedPath: 'jardim.pdf',
        pageCount: 120,
        fileSize: 100,
        fileHash: 'book',
        importedAt: DateTime(2026),
      ),
    ),
  ];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        initialLocationProvider.overrideWithValue('/themes'),
        initialThemeIdProvider.overrideWithValue('tema-desconhecido'),
        initialReaderSettingsProvider.overrideWithValue(_reader),
        settingsRepositoryProvider.overrideWithValue(settings),
        booksWithProgressProvider.overrideWith((ref) => Stream.value(books)),
        fileStorageServiceProvider.overrideWithValue(
          NativeFileStorageService(
            AppPaths(support: temp, books: temp, covers: temp, temp: temp),
          ),
        ),
      ],
      child: const LivroApp(),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.widget<ThemeSwatch>(_swatch('light')).selected, isTrue);
  return ProviderScope.containerOf(tester.element(find.byType(LivroApp)));
}

class _TestSettings extends SettingsRepository {
  _TestSettings(super.db);

  Future<void>? pending;
  String? savedTheme;

  @override
  Future<void> setValue(String key, Object? value) async {
    expect(key, SettingKeys.themeId);
    await pending;
    savedTheme = value as String;
  }
}
