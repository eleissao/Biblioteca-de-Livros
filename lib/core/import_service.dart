import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../data/library_repository.dart';
import 'failures.dart';
import 'file_storage_service.dart';
import 'pdf_service.dart';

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
      await source.cleanup?.call();
    }
  }

  Future<BookRow> _import(ImportSource source) async {
    final size = await source.length();
    if (p.extension(source.displayName).toLowerCase() != '.pdf') {
      throw AppFailure.invalidPdf;
    }

    if (!await _hasPdfHeader(source)) {
      throw AppFailure.invalidPdf;
    }

    final hash = await _sha256(source);
    final duplicate = await _library.findByHash(hash);
    if (duplicate != null) {
      throw AppFailure(
        FailureKind.duplicate,
        'Este PDF já está na biblioteca como "${duplicate.title}".',
        bookId: duplicate.id,
      );
    }

    final probe = await _pdfService.probe(source.location);
    if (probe.pageCount <= 0) {
      throw AppFailure.invalidPdf;
    }

    final id = _uuid.v4();
    String? storedPath;
    String? coverPath;

    try {
      storedPath = await _storage.storePdf(id, source);

      if (probe.coverJpeg != null) {
        try {
          coverPath = await _storage.writeCover(id, probe.coverJpeg!);
        } catch (_) {
          // Capa é opcional; a interface desenha uma alternativa.
          coverPath = null;
        }
      }

      await _library.insertBook(
        BooksCompanion.insert(
          id: id,
          title: _titleFrom(source.displayName),
          originalFileName: p.basename(source.displayName),
          storedPath: storedPath,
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
        storedPath: storedPath,
        coverPath: coverPath,
      );
      rethrow;
    } catch (error) {
      await _storage.deleteBookFiles(
        storedPath: storedPath,
        coverPath: coverPath,
      );
      throw AppFailure(
        FailureKind.database,
        AppFailure.databaseFailed.message,
        detail: error.toString(),
      );
    }
  }

  Future<bool> _hasPdfHeader(ImportSource source) async {
    const limit = 1024;
    final header = BytesBuilder();
    await for (final bytes in source.openRead()) {
      final remaining = limit - header.length;
      header.add(
        bytes.length > remaining ? bytes.sublist(0, remaining) : bytes,
      );
      if (header.length == limit) break;
    }
    return latin1.decode(header.takeBytes()).contains('%PDF-');
  }

  Future<String> _sha256(ImportSource file) async {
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
