import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../core/app_paths.dart';
import '../core/failures.dart';
import '../core/file_storage_service.dart';
import '../core/import_service.dart';
import '../core/pdf_service.dart';
import '../data/app_database.dart';
import '../data/library_repository.dart';
import '../data/settings_repository.dart';
import '../features/reader/reader_settings.dart';
import 'theme/theme_registry.dart';

/// Preenchidos no `main()` após resolver diretórios e abrir o banco.
final appPathsProvider = Provider<AppPaths>(
  (ref) => throw UnimplementedError('appPathsProvider precisa de override'),
);

final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider precisa de override'),
);

final initialThemeIdProvider = Provider<String>((ref) => 'light');

final initialLocationProvider = Provider<String>((ref) => '/');

final initialReaderSettingsProvider = Provider<ReaderSettings>(
  (ref) => ReaderSettings.defaults,
);

final libraryRepositoryProvider = Provider<LibraryRepository>(
  (ref) => LibraryRepository(ref.watch(databaseProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

final fileStorageServiceProvider = Provider<FileStorageService>(
  (ref) => FileStorageService(ref.watch(appPathsProvider)),
);

final pdfServiceProvider = Provider<PdfService>((ref) => const PdfService());

final importServiceProvider = Provider<ImportService>((ref) {
  return ImportService(
    library: ref.watch(libraryRepositoryProvider),
    storage: ref.watch(fileStorageServiceProvider),
    pdfService: ref.watch(pdfServiceProvider),
  );
});

// ---------------------------------------------------------------------------
// Consultas
// ---------------------------------------------------------------------------

final booksProvider = StreamProvider<List<BookRow>>(
  (ref) => ref.watch(libraryRepositoryProvider).watchBooks(),
);

final booksWithProgressProvider = StreamProvider<List<BookWithProgress>>(
  (ref) => ref.watch(libraryRepositoryProvider).watchBooksWithProgress(),
);

final recentBooksProvider = StreamProvider<List<BookRow>>(
  (ref) => ref.watch(libraryRepositoryProvider).watchRecentBooks(),
);

final bookByIdProvider = FutureProvider.family<BookRow?, String>((ref, id) {
  return ref.watch(libraryRepositoryProvider).findById(id);
});

final progressProvider = StreamProvider.family<ProgressRow?, String>((
  ref,
  bookId,
) {
  return ref.watch(libraryRepositoryProvider).watchProgress(bookId);
});

// ---------------------------------------------------------------------------
// Tema
// ---------------------------------------------------------------------------

class ThemeController extends Notifier<String> {
  @override
  String build() => resolveTheme(ref.watch(initialThemeIdProvider)).id;

  Future<void> select(String id) async {
    final themeId = resolveTheme(id).id;
    if (state == themeId) {
      return;
    }
    await ref
        .read(settingsRepositoryProvider)
        .setValue(SettingKeys.themeId, themeId);
    if (ref.mounted) {
      state = themeId;
    }
  }
}

final themeControllerProvider = NotifierProvider<ThemeController, String>(
  ThemeController.new,
);

// ---------------------------------------------------------------------------
// Preferências de leitura
// ---------------------------------------------------------------------------

class ReaderSettingsController extends Notifier<ReaderSettings> {
  Timer? _saveTimer;
  ReaderSettings? _pending;

  @override
  ReaderSettings build() {
    ref.onDispose(() {
      _saveTimer?.cancel();
      final pending = _pending;
      if (pending != null) {
        // Grava o último ajuste mesmo se a tela for fechada na hora.
        unawaited(
          ref
              .read(settingsRepositoryProvider)
              .setValue(SettingKeys.readerSettings, pending.toJson()),
        );
      }
    });
    return ref.watch(initialReaderSettingsProvider);
  }

  /// Atualiza a interface na hora e grava no banco após uma pequena pausa,
  /// para arrastar um controle não gerar dezenas de escritas.
  void update(ReaderSettings settings) {
    state = settings;
    _pending = settings;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 300), () {
      final value = _pending;
      _pending = null;
      if (value != null) {
        unawaited(
          ref
              .read(settingsRepositoryProvider)
              .setValue(SettingKeys.readerSettings, value.toJson()),
        );
      }
    });
  }

  void setMode(ReaderMode mode) => update(state.copyWith(mode: mode));
}

final readerSettingsControllerProvider =
    NotifierProvider<ReaderSettingsController, ReaderSettings>(
      ReaderSettingsController.new,
    );

// ---------------------------------------------------------------------------
// Importação
// ---------------------------------------------------------------------------

class ImportState {
  const ImportState({this.importing = false, this.failure, this.lastImported});

  final bool importing;
  final AppFailure? failure;
  final BookRow? lastImported;

  ImportState copyWith({
    bool? importing,
    AppFailure? failure,
    BookRow? lastImported,
    bool clearFailure = false,
  }) {
    return ImportState(
      importing: importing ?? this.importing,
      failure: clearFailure ? null : (failure ?? this.failure),
      lastImported: lastImported ?? this.lastImported,
    );
  }
}

class ImportController extends Notifier<ImportState> {
  @override
  ImportState build() => const ImportState();

  Future<BookRow?> pickAndImport() async {
    final picked = await FilePicker.pickFile(
      dialogTitle: 'Escolher um PDF',
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (picked == null) {
      return null;
    }
    return importPicked(picked);
  }

  Future<BookRow?> importPicked(PlatformFile picked) async {
    state = const ImportState(importing: true);
    try {
      final source = await _materialize(picked);
      final book = await ref.read(importServiceProvider).import(source);
      state = ImportState(lastImported: book);
      return book;
    } on AppFailure catch (failure) {
      state = ImportState(failure: failure);
      return null;
    } catch (error) {
      state = ImportState(
        failure: AppFailure(
          FailureKind.unknown,
          'Não foi possível importar o PDF.',
          detail: '$error',
        ),
      );
      return null;
    }
  }

  Future<ImportSource> _materialize(PlatformFile picked) async {
    final directPath = picked.path;
    if (directPath != null) {
      return ImportSource(file: File(directPath), displayName: picked.name);
    }
    final paths = ref.read(appPathsProvider);
    final temp = File(
      p.join(paths.temp.path, 'import_${const Uuid().v4()}.pdf'),
    );
    final sink = temp.openWrite();
    await sink.addStream(picked.readAsByteStream());
    await sink.close();
    return ImportSource(file: temp, displayName: picked.name, temporary: true);
  }

  void clearFailure() {
    if (state.failure != null) {
      state = state.copyWith(clearFailure: true);
    }
  }
}

final importControllerProvider =
    NotifierProvider<ImportController, ImportState>(ImportController.new);

// ---------------------------------------------------------------------------
// Ações da biblioteca
// ---------------------------------------------------------------------------

class LibraryActions {
  LibraryActions(this._ref);

  final Ref _ref;

  Future<void> deleteBook(BookRow book) async {
    await _ref.read(libraryRepositoryProvider).deleteBook(book.id);
    await _ref
        .read(fileStorageServiceProvider)
        .deleteBookFiles(
          storedPath: book.storedPath,
          coverPath: book.coverPath,
        );
  }

  Future<void> touchBook(String id) {
    return _ref.read(libraryRepositoryProvider).touchBook(id, DateTime.now());
  }
}

final libraryActionsProvider = Provider<LibraryActions>(
  (ref) => LibraryActions(ref),
);
