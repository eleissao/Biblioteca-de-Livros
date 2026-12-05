import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import 'app/app.dart';
import 'app/ui_prefs.dart';
import 'app/providers.dart';
import 'core/platform_library.dart';
import 'data/settings_repository.dart';
import 'features/reader/reader_settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await pdfrxFlutterInitialize();
    final (database, storage) = await openPlatformLibrary();
    final settings = SettingsRepository(database);
    final themeValue = await settings.getValue(SettingKeys.themeId);
    final readerValue = await settings.getValue(SettingKeys.readerSettings);

    final lastTab = await UiPrefs.readLastTab();
    runApp(
      ProviderScope(
        overrides: [
          initialLocationProvider.overrideWithValue(lastTab),
          fileStorageServiceProvider.overrideWithValue(storage),
          databaseProvider.overrideWithValue(database),
          initialThemeIdProvider.overrideWithValue(
            themeValue is String ? themeValue : 'light',
          ),
          initialReaderSettingsProvider.overrideWithValue(
            ReaderSettings.fromJson(readerValue),
          ),
        ],
        child: const LivroApp(),
      ),
    );
  } catch (error) {
    runApp(StartupFailureApp(detail: error.toString()));
  }
}

/// Tela mínima quando o banco ou os diretórios não puderam ser abertos.
class StartupFailureApp extends StatelessWidget {
  const StartupFailureApp({super.key, required this.detail});

  final String detail;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Livro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2F5D50)),
      ),
      home: Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    'Não foi possível iniciar a biblioteca',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Verifique o espaço livre no dispositivo e tente abrir o '
                    'aplicativo novamente.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  SelectableText(
                    detail,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
