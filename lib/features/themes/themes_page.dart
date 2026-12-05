import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme/app_tokens.dart';
import '../../app/theme/theme_builder.dart';
import '../../app/theme/theme_registry.dart';
import '../../shared/app_backdrop.dart';
import '../../shared/page_kit.dart';
import '../../shared/theme_swatch.dart';

class ThemesPage extends ConsumerWidget {
  const ThemesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(themeControllerProvider);
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;

    return ContentWidth(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
      child: ListView(
        children: [
          const PageHeader(
            eyebrow: 'Aparência',
            title: 'Temas',
            subtitle:
                'Cada tema muda cores, formas, tipografia e desenhos de '
                'fundo. A escolha vale para toda a biblioteca e para os '
                'ajustes, mas não altera as cores do modo de leitura adaptado.',
          ),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 300,
              mainAxisSpacing: 18,
              crossAxisSpacing: 18,
              mainAxisExtent: 300,
            ),
            itemCount: appThemes.length,
            itemBuilder: (context, index) {
              final theme = appThemes[index];
              return ThemeSwatch(
                tokens: theme,
                selected: theme.id == selected,
                onTap: () async {
                  final apply = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text('Prévia: ${theme.name}'),
                      content: SizedBox(
                        width: 320,
                        height: 300,
                        child: Theme(
                          data: buildThemeData(theme),
                          child: AppBackdrop(
                            child: Material(
                              color: Colors.transparent,
                              child: ListView(
                                padding: const EdgeInsets.all(12),
                                children: [
                                  const PageHeader(
                                    eyebrow: 'Sua biblioteca',
                                    title: 'Uma boa leitura',
                                    subtitle:
                                        'Prévia da aparência do aplicativo',
                                  ),
                                  const SizedBox(height: 16),
                                  SoftCard(
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.auto_stories,
                                          color: theme.primary,
                                        ),
                                        const SizedBox(width: 12),
                                        const Expanded(
                                          child: Text(
                                            'Seus livros e progresso',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  FilledButton(
                                    onPressed: () {},
                                    child: const Text('Continuar leitura'),
                                  ),
                                  const SizedBox(height: 12),
                                  NavigationBar(
                                    selectedIndex: 0,
                                    destinations: const [
                                      NavigationDestination(
                                        icon: Icon(Icons.home),
                                        label: 'Início',
                                      ),
                                      NavigationDestination(
                                        icon: Icon(Icons.local_library),
                                        label: 'Biblioteca',
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancelar'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Aplicar tema'),
                        ),
                      ],
                    ),
                  );
                  if (apply == true) {
                    await ref
                        .read(themeControllerProvider.notifier)
                        .select(theme.id);
                  }
                },
              );
            },
          ),
          const SizedBox(height: 26),
          SoftCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.brush_outlined, color: tokens.primary),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Desenhos originais', style: text.titleMedium),
                      const SizedBox(height: 6),
                      Text(
                        'As ilustrações de fundo dos temas Friends, Grey\'s '
                        'Anatomy e Once Upon a Time são formas vetoriais '
                        'desenhadas no próprio aplicativo. Não há imagens, '
                        'logotipos ou cenas das séries, e tudo funciona sem '
                        'internet.',
                        style: text.bodyMedium?.copyWith(
                          color: tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SoftCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.format_size_rounded, color: tokens.primary),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Leitura separada do tema', style: text.titleMedium),
                      const SizedBox(height: 6),
                      Text(
                        'Tamanho da fonte, entrelinha, margens e cores do modo '
                        'adaptado ficam em Ajustes, na seção Leitura. Assim, '
                        'trocar o tema não muda o conforto do texto.',
                        style: text.bodyMedium?.copyWith(
                          color: tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
