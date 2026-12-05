import 'dart:convert';

import 'app_database.dart';

/// Preferências em JSON, com a chave como identidade.
class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  Stream<Object?> watchValue(String key) {
    return (_db.select(_db.appSettings)..where((s) => s.key.equals(key)))
        .watchSingleOrNull()
        .map((row) => row == null ? null : _decode(row.value));
  }

  Future<Object?> getValue(String key) async {
    final row = await (_db.select(
      _db.appSettings,
    )..where((s) => s.key.equals(key))).getSingleOrNull();
    return row == null ? null : _decode(row.value);
  }

  Future<void> setValue(String key, Object? value) {
    return _db
        .into(_db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            key: key,
            value: jsonEncode(value),
            updatedAt: DateTime.now(),
          ),
        );
  }

  Future<void> remove(String key) {
    return (_db.delete(_db.appSettings)..where((s) => s.key.equals(key))).go();
  }

  static Object? _decode(String raw) {
    try {
      return jsonDecode(raw);
    } on FormatException {
      // Um valor antigo ou manualmente corrompido não deve derrubar o app.
      return null;
    }
  }
}

/// Chaves conhecidas de preferências.
abstract final class SettingKeys {
  static const themeId = 'theme_id';
  static const readerSettings = 'reader_settings';
  static const lastTab = 'last_tab';
  static const libraryView = 'library_view';
}
