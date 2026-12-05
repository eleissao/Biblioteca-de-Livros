import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:livro/app/providers.dart';
import 'package:livro/app/theme/theme_registry.dart';
import 'package:livro/data/app_database.dart';
import 'package:livro/data/library_repository.dart';
import 'package:livro/data/settings_repository.dart';
import 'package:livro/features/reader/reader_settings.dart';

void main() {
  test(
    'reabrir o SQLite restaura o tema e as preferências do leitor',
    () async {
      final dir = await Directory.systemTemp.createTemp(
        'livro_theme_persistence',
      );
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/library.sqlite');
      const reader = ReaderSettings.defaults;
      final db = AppDatabase(NativeDatabase(file));
      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      try {
        final settings = container.read(settingsRepositoryProvider);
        await settings.setValue(SettingKeys.readerSettings, reader.toJson());
        for (final theme in appThemes.reversed) {
          await container
              .read(themeControllerProvider.notifier)
              .select(theme.id);
          expect(await settings.getValue(SettingKeys.themeId), theme.id);
        }
        await container.read(themeControllerProvider.notifier).select('ouat');
      } finally {
        container.dispose();
        await db.close();
      }

      final reopened = AppDatabase(NativeDatabase(file));
      addTearDown(reopened.close);
      final settings = SettingsRepository(reopened);
      final savedTheme = await settings.getValue(SettingKeys.themeId) as String;
      final restarted = ProviderContainer(
        overrides: [initialThemeIdProvider.overrideWithValue(savedTheme)],
      );
      addTearDown(restarted.dispose);
      expect(restarted.read(themeControllerProvider), 'ouat');
      expect(
        await settings.getValue(SettingKeys.readerSettings),
        reader.toJson(),
      );
    },
  );

  test(
    'reabrir SQLite preserva livros e progresso; excluir remove em cascata',
    () async {
      final dir = await Directory.systemTemp.createTemp('livro_persistence');
      final file = File('${dir.path}/library.sqlite');
      var db = AppDatabase(NativeDatabase(file));
      try {
        var library = LibraryRepository(db);
        for (final id in ['a', 'b']) {
          await library.insertBook(
            BooksCompanion.insert(
              id: id,
              title: id,
              originalFileName: '$id.pdf',
              storedPath: '$id.pdf',
              pageCount: 100,
              fileSize: 10,
              fileHash: id,
              importedAt: DateTime.now(),
            ),
          );
        }
        await library.saveProgress(
          bookId: 'a',
          page: 45,
          totalPages: 100,
          pageOffset: 123,
        );
        await library.saveProgress(bookId: 'b', page: 8, totalPages: 100);
        await db.close();
        db = AppDatabase(NativeDatabase(file));
        library = LibraryRepository(db);
        expect(await library.allBooks(), hasLength(2));
        expect((await library.getProgress('a'))?.page, 45);
        expect((await library.getProgress('a'))?.pageOffset, 123);
        expect((await library.getProgress('b'))?.page, 8);
        await library.deleteBook('a');
        expect(await library.getProgress('a'), isNull);
        expect(await library.findById('b'), isNotNull);
      } finally {
        await db.close();
        await dir.delete(recursive: true);
      }
    },
  );
}
