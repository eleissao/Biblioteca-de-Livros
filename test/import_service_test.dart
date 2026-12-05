import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:livro/core/app_paths.dart';
import 'package:livro/core/failures.dart';
import 'package:livro/core/file_storage_service_io.dart';
import 'package:livro/core/import_service.dart';
import 'package:livro/core/pdf_service.dart';
import 'package:livro/data/app_database.dart';
import 'package:livro/data/library_repository.dart';
import 'package:path/path.dart' as p;

class _FakePdfService extends PdfService {
  _FakePdfService({this.cover});

  final Uint8List? cover;

  @override
  Future<PdfProbe> probe(String location, {int coverWidth = 560}) async {
    return PdfProbe(pageCount: 4, coverJpeg: cover);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;
  late AppPaths paths;
  late AppDatabase db;
  late LibraryRepository library;
  late NativeFileStorageService storage;
  late ImportService importer;
  late Uint8List coverJpeg;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('livro_test_');
    final support = Directory(p.join(root.path, 'support'));
    final books = Directory(p.join(support.path, 'books'));
    final covers = Directory(p.join(support.path, 'covers'));
    final temp = Directory(p.join(root.path, 'temp'));
    for (final dir in [support, books, covers, temp]) {
      await dir.create(recursive: true);
    }
    paths = AppPaths(
      support: support,
      books: books,
      covers: covers,
      temp: temp,
    );
    db = AppDatabase(NativeDatabase.memory());
    library = LibraryRepository(db);
    storage = NativeFileStorageService(paths);
    coverJpeg = img.encodeJpg(img.Image(width: 2, height: 3));
    importer = ImportService(
      library: library,
      storage: storage,
      pdfService: _FakePdfService(cover: coverJpeg),
    );
  });

  tearDown(() async {
    await db.close();
    if (await root.exists()) {
      await root.delete(recursive: true);
    }
  });

  Future<File> sourceFile(String name) async {
    final file = File(p.join(root.path, name));
    await file.writeAsBytes(
      Uint8List.fromList('%PDF-1.7\nconteúdo de teste\n'.codeUnits),
    );
    return file;
  }

  test('importa, copia o PDF, grava capa e persiste o livro', () async {
    final source = await sourceFile('meu_livro.pdf');
    final book = await importer.import(
      storage.sourceFromFile(source, displayName: source.path),
    );

    expect(book.title, 'meu livro');
    expect(book.pageCount, 4);
    expect(book.fileSize, await source.length());
    expect(File(book.storedPath).existsSync(), isTrue);
    expect(book.coverPath, isNotNull);
    expect(File(book.coverPath!).existsSync(), isTrue);

    // O arquivo original continua onde estava.
    expect(source.existsSync(), isTrue);

    final restored = await library.findById(book.id);
    expect(restored, isNotNull);
    expect(restored!.id, book.id);
  });

  test('detecta duplicata pelo hash e informa o livro existente', () async {
    final source = await sourceFile('unico.pdf');
    final first = await importer.import(
      storage.sourceFromFile(source, displayName: source.path),
    );

    await expectLater(
      importer.import(storage.sourceFromFile(source, displayName: source.path)),
      throwsA(
        isA<AppFailure>()
            .having((f) => f.kind, 'kind', FailureKind.duplicate)
            .having((f) => f.bookId, 'bookId', first.id),
      ),
    );
    expect(await library.allBooks(), hasLength(1));
  });

  test('rejeita arquivo sem assinatura PDF', () async {
    final file = File(p.join(root.path, 'falso.pdf'));
    await file.writeAsString('não é um pdf');
    await expectLater(
      importer.import(storage.sourceFromFile(file, displayName: file.path)),
      throwsA(
        isA<AppFailure>().having((f) => f.kind, 'kind', FailureKind.invalidPdf),
      ),
    );
  });

  test('rejeita extensão diferente de PDF', () async {
    final file = await sourceFile('arquivo.txt');
    await expectLater(
      importer.import(storage.sourceFromFile(file, displayName: file.path)),
      throwsA(
        isA<AppFailure>().having((f) => f.kind, 'kind', FailureKind.invalidPdf),
      ),
    );
  });

  test('falha de capa não impede a importação', () async {
    importer = ImportService(
      library: library,
      storage: storage,
      pdfService: _FakePdfService(),
    );
    final source = await sourceFile('sem_capa.pdf');
    final book = await importer.import(
      storage.sourceFromFile(source, displayName: source.path),
    );
    expect(book.coverPath, isNull);
    expect(File(book.storedPath).existsSync(), isTrue);
  });

  test('excluir apaga só arquivos internos do aplicativo', () async {
    final source = await sourceFile('apagar.pdf');
    final book = await importer.import(
      storage.sourceFromFile(source, displayName: source.path),
    );
    final outside = File(p.join(root.path, 'fora.pdf'));
    await outside.writeAsString('intocável');

    await storage.deleteBookFiles(
      storedPath: book.storedPath,
      coverPath: book.coverPath,
    );
    await library.deleteBook(book.id);

    expect(File(book.storedPath).existsSync(), isFalse);
    expect(File(book.coverPath!).existsSync(), isFalse);
    expect(source.existsSync(), isTrue);
    expect(outside.existsSync(), isTrue);

    // Mesmo que um caminho externo chegue ao serviço, ele não é apagado.
    await storage.deleteBookFiles(storedPath: outside.path);
    expect(outside.existsSync(), isTrue);
  });

  test('importação temporária remove o arquivo intermediário', () async {
    final tempFile = await sourceFile('intermediario.pdf');
    await importer.import(
      storage.sourceFromFile(
        tempFile,
        displayName: tempFile.path,
        temporary: true,
      ),
    );
    expect(tempFile.existsSync(), isFalse);
  });

  test('progresso é salvo e lido por livro', () async {
    final source = await sourceFile('progresso.pdf');
    final book = await importer.import(
      storage.sourceFromFile(source, displayName: source.path),
    );
    await library.saveProgress(bookId: book.id, page: 3, totalPages: 4);

    final progress = await library.getProgress(book.id);
    expect(progress, isNotNull);
    expect(progress!.page, 3);
    expect(progress.totalPages, 4);
    expect(progress.percent, closeTo(2 / 3, 0.001));
  });
}
