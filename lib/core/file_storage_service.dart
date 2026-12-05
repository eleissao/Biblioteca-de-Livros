import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// Uma origem temporária selecionada pelo usuário.
class ImportSource {
  const ImportSource({
    required this.location,
    required this.displayName,
    required this.length,
    required this.openRead,
    this.cleanup,
  });

  final String location;
  final String displayName;
  final Future<int> Function() length;
  final Stream<List<int>> Function() openRead;
  final Future<void> Function()? cleanup;
}

/// Localização de um PDF aberto, válida até o leitor ser fechado.
class StoredPdf {
  const StoredPdf(this.location, {this.release});

  final String location;
  final void Function()? release;
}

class StorageUsage {
  const StorageUsage({
    required this.pdfBytes,
    required this.coverBytes,
    required this.databaseBytes,
  });

  final int pdfBytes;
  final int coverBytes;
  final int? databaseBytes;

  int get total => pdfBytes + coverBytes + (databaseBytes ?? 0);
}

abstract interface class FileStorageService {
  Future<ImportSource> prepareImport(PlatformFile picked);
  Future<String> storePdf(String id, ImportSource source);
  Future<String> writeCover(String id, Uint8List jpeg);
  Future<StoredPdf?> openPdf(String path);
  Future<Uint8List?> readCover(String path);
  Future<void> deleteBookFiles({String? storedPath, String? coverPath});
  Future<StorageUsage> computeUsage();
}
