import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'providers.dart';
import 'router.dart';
import 'theme/theme_builder.dart';
import 'theme/theme_registry.dart';

class LivroApp extends ConsumerWidget {
  const LivroApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeId = ref.watch(themeControllerProvider);
    final tokens = resolveTheme(themeId);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Livro',
      debugShowCheckedModeBanner: false,
      theme: buildThemeData(tokens),
      routerConfig: router,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR'), Locale('pt'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        // Limita o fator de texto do sistema para não quebrar a interface de
        // leitura, mas ainda respeita quem aumenta a fonte.
        return MediaQuery(
          data: media.copyWith(
            textScaler: media.textScaler.clamp(
              minScaleFactor: 0.9,
              maxScaleFactor: 1.4,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
