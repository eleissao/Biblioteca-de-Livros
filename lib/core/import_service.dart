import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../data/library_repository.dart';
import 'failures.dart';
import 'file_storage_service.dart';
import 'pdf_service.dart';

/// Arquivo selecionado pelo usuário, já legível localmente.
class ImportSource {
  const ImportSource({
    required this.file,
    required this.displayName,
    this.temporary = false,
  });

  final File file;
  final String displayName;
  final bool temporary;
}

/// Pipeline de importação de um PDF.
///
/// Valida assinatura e integridade, detecta duplicatas, copia para o
/// armazenamento privado, gera a capa e grava no banco. Qualquer falha limpa
/// os arquivos já criados.
class ImportService {
  ImportService({
    required LibraryRepository library,
    required FileStorageService storage,
    required PdfService pdfService,
    Uuid? uuid,
    // ignore: prefer_initializing_formals
  }) : _library = library,
       // ignore: prefer_initializing_formals
       _storage = storage,
       // ignore: prefer_initializing_formals
       _pdfService = pdfService,
       _uuid = uuid ?? const Uuid();

  final LibraryRepository _library;
  final FileStorageService _storage;
  final PdfService _pdfService;
  final Uuid _uuid;

  Future<BookRow> import(ImportSource source) async {
    try {
      return await _import(source);
    } finally {
      if (source.temporary) {
        try {
          if (await source.file.exists()) {
            await source.file.delete();
          }
        } catch (_) {
          // O arquivo temporário é recriado pelo seletor em outra importação.
        }
      }
    }
  }

  Future<BookRow> _import(ImportSource source) async {
    final file = source.file;
    if (!await file.exists()) {
      throw AppFailure.fileNotFound;
    }

    if (p.extension(source.displayName).toLowerCase() != '.pdf') {
      throw AppFailure.invalidPdf;
    }

    if (!await _hasPdfHeader(file)) {
      throw AppFailure.invalidPdf;
    }

    final hash = await _sha256(file);
    final duplicate = await _library.findByHash(hash);
    if (duplicate != null) {
      throw AppFailure(
        FailureKind.duplicate,
        'Este PDF já está na biblioteca como "${duplicate.title}".',
        bookId: duplicate.id,
      );
    }

    final probe = await _pdfService.probe(file);
    if (probe.pageCount <= 0) {
      throw AppFailure.invalidPdf;
    }

    final id = _uuid.v4();
    File? storedFile;
    String? coverPath;

    try {
      storedFile = await _storage.storePdf(id, file);

      if (probe.coverJpeg != null) {
        try {
          final cover = await _storage.writeCover(id, probe.coverJpeg!);
          coverPath = cover.path;
        } catch (_) {
          // Capa é opcional; a interface desenha uma alternativa.
          coverPath = null;
        }
      }

      final size = await file.length();
      await _library.insertBook(
        BooksCompanion.insert(
          id: id,
          title: _titleFrom(source.displayName),
          originalFileName: p.basename(source.displayName),
          storedPath: storedFile.path,
          coverPath: Value(coverPath),
          pageCount: probe.pageCount,
          fileSize: size,
          fileHash: hash,
          importedAt: DateTime.now(),
        ),
      );

      final saved = await _library.findById(id);
      if (saved == null) {
        throw AppFailure.databaseFailed;
      }
      return saved;
    } on AppFailure {
      await _storage.deleteBookFiles(
        storedPath: storedFile?.path,
        coverPath: coverPath,
      );
      rethrow;
    } catch (error) {
      await _storage.deleteBookFiles(
        storedPath: storedFile?.path,
        coverPath: coverPath,
      );
      throw AppFailure(
        FailureKind.database,
        AppFailure.databaseFailed.message,
        detail: error.toString(),
      );
    }
  }

  Future<bool> _hasPdfHeader(File file) async {
    final handle = await file.open();
    try {
      final length = await file.length();
      final bytes = await handle.read(math.min(1024, length));
      final header = latin1.decode(bytes, allowInvalid: true);
      return header.contains('%PDF-');
    } finally {
      await handle.close();
    }
  }

  Future<String> _sha256(File file) async {
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString();
  }

  String _titleFrom(String fileName) {
    var name = p.basenameWithoutExtension(fileName);
    name = name.replaceAll(RegExp(r'[_]+'), ' ');
    name = name.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (name.isEmpty) {
      return 'Documento sem título';
    }
    return name;
  }
}
