import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import 'app_paths.dart';
import 'failures.dart';

class StorageUsage {
  const StorageUsage({
    required this.pdfBytes,
    required this.coverBytes,
    required this.databaseBytes,
  });

  final int pdfBytes;
  final int coverBytes;
  final int databaseBytes;

  int get total => pdfBytes + coverBytes + databaseBytes;
}

/// Gerencia os arquivos que pertencem ao aplicativo.
///
/// A exclusão só toca em caminhos dentro dos diretórios privados, nunca no
/// arquivo original que o usuário escolheu.
class FileStorageService {
  FileStorageService(this._paths);

  final AppPaths _paths;

  Future<File> storePdf(String id, File source) async {
    final target = _paths.bookFile(id);
    final partial = File('${target.path}.part');
    try {
      final sink = partial.openWrite();
      await source.openRead().pipe(sink);
      await partial.rename(target.path);
      return target;
    } on FileSystemException catch (error) {
      await _tryDelete(partial);
      if (_isNoSpace(error)) {
        throw AppFailure.noSpace;
      }
      throw AppFailure(
        FailureKind.copy,
        AppFailure.copyFailed.message,
        detail: error.toString(),
      );
    }
  }

  Future<File> writeCover(String id, Uint8List jpeg) async {
    final target = _paths.coverFile(id);
    await target.writeAsBytes(jpeg, flush: true);
    return target;
  }

  Future<void> deleteBookFiles({String? storedPath, String? coverPath}) async {
    for (final path in <String?>[storedPath, coverPath]) {
      if (path == null || path.isEmpty || !_paths.ownsPath(path)) {
        continue;
      }
      await _tryDelete(File(path));
    }
  }

  Future<StorageUsage> computeUsage() async {
    final pdfBytes = await _sumOf(_paths.books);
    final coverBytes = await _sumOf(_paths.covers);
    var databaseBytes = 0;
    await for (final entity in _paths.support.list()) {
      if (entity is File &&
          p.basename(entity.path).startsWith('library.sqlite')) {
        try {
          databaseBytes += await entity.length();
        } catch (_) {
          // Arquivo temporário do SQLite pode desaparecer durante a leitura.
        }
      }
    }
    return StorageUsage(
      pdfBytes: pdfBytes,
      coverBytes: coverBytes,
      databaseBytes: databaseBytes,
    );
  }

  Future<int> _sumOf(Directory directory) async {
    var total = 0;
    try {
      await for (final entity in directory.list(recursive: true)) {
        if (entity is File) {
          try {
            total += await entity.length();
          } catch (_) {
            // Arquivo removido durante a soma; ignora.
          }
        }
      }
    } catch (_) {
      return total;
    }
    return total;
  }

  Future<void> _tryDelete(File file) async {
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Falha ao limpar não deve mascarar o erro original.
    }
  }

  bool _isNoSpace(FileSystemException error) {
    final code = error.osError?.errorCode;
    // ENOSPC: 28 no Linux/Android.
    return code == 28 || code == 112;
  }
}
