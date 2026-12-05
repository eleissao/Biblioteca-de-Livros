import 'package:drift/wasm.dart';

import '../data/app_database.dart';
import 'file_storage_service.dart';
import 'file_storage_service_web.dart';

Future<(AppDatabase, FileStorageService)> openPlatformLibrary() async {
  final storage = await WebFileStorageService.open();
  final database = await WasmDatabase.open(
    databaseName: 'library',
    sqlite3Uri: Uri.base.resolve('sqlite3.wasm'),
    driftWorkerUri: Uri.base.resolve('drift_worker.js'),
  );
  if (database.chosenImplementation == WasmStorageImplementation.inMemory) {
    await database.resolvedExecutor.close();
    throw StateError(
      'O navegador não disponibilizou armazenamento persistente.',
    );
  }
  return (AppDatabase(database.resolvedExecutor), storage);
}
