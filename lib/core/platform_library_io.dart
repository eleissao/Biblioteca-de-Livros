import 'dart:io';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

import '../data/app_database.dart';
import 'app_paths.dart';
import 'file_storage_service.dart';
import 'file_storage_service_io.dart';

Future<(AppDatabase, FileStorageService)> openPlatformLibrary() async {
  if (Platform.isLinux) {
    await windowManager.ensureInitialized();
    const options = WindowOptions(
      size: Size(1180, 820),
      minimumSize: Size(420, 620),
      center: true,
      title: 'Livro',
      titleBarStyle: TitleBarStyle.normal,
    );
    await windowManager.waitUntilReadyToShow(options, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }

  final paths = await AppPaths.resolve();
  final database = AppDatabase(
    driftDatabase(
      name: 'library',
      native: DriftNativeOptions(
        databaseDirectory: () async => paths.support,
        tempDirectoryPath: () async => paths.temp.path,
      ),
    ),
  );
  return (database, NativeFileStorageService(paths));
}
