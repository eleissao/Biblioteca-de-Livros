import 'package:shared_preferences/shared_preferences.dart';

/// Pequenas preferências de interface que não pertencem ao banco.
///
/// O banco guarda tema e ajustes de leitura. O SharedPreferences guarda apenas
/// a última aba aberta, usada para reabrir o aplicativo no mesmo lugar.
abstract final class UiPrefs {
  static const _lastTabKey = 'last_tab';
  static const _tabs = <String>{'/', '/library', '/themes', '/settings'};

  static Future<String> readLastTab() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.getString(_lastTabKey);
      return _tabs.contains(value) ? value! : '/';
    } catch (_) {
      // Se o armazenamento de preferências falhar, abre na página inicial.
      return '/';
    }
  }

  static Future<void> saveLastTab(String path) async {
    if (!_tabs.contains(path)) {
      return;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_lastTabKey, path);
    } catch (_) {
      // A navegação não depende de gravar a preferência.
    }
  }
}
