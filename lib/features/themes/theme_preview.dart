import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/theme/theme_builder.dart';
import '../../shared/app_backdrop.dart';
import '../../shared/book_cover.dart';
import '../../shared/page_kit.dart';

/// Usa os componentes da interface com dados de demonstração locais.
class ThemePreview extends StatefulWidget {
  const ThemePreview({super.key, required this.tokens});

  final AppTokens tokens;

  @override
  State<ThemePreview> createState() => _ThemePreviewState();
}

class _ThemePreviewState extends State<ThemePreview> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: buildThemeData(widget.tokens),
      child: AppBackdrop(
        child: Material(
          color: Colors.transparent,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  key: ValueKey(_selected),
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  children: _selected == 0
                      ? [
                          const Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: ThemeEmblem(),
                          ),
                          const PageHeader(
                            title: 'Sua biblioteca',
                            subtitle: 'Continue de onde parou.',
                          ),
                          const SizedBox(height: 8),
                          const _PreviewBook(
                            title: 'O jardim secreto',
                            subtitle: 'Página 24 de 120',
                            progress: 0.2,
                          ),
                          const SizedBox(height: 12),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: FilledButton.icon(
                              onPressed: () => setState(() => _selected = 1),
                              icon: const Icon(Icons.local_library_outlined),
                              label: const Text('Ver biblioteca'),
                            ),
                          ),
                        ]
                      : const [
                          PageHeader(title: 'Biblioteca', subtitle: '2 livros'),
                          SizedBox(height: 8),
                          _PreviewBook(
                            title: 'O jardim secreto',
                            subtitle: 'Página 24 de 120',
                            progress: 0.2,
                          ),
                          SizedBox(height: 12),
                          _PreviewBook(
                            title: 'Viagem ao centro da Terra',
                            subtitle: '180 páginas',
                          ),
                        ],
                ),
              ),
              NavigationBar(
                selectedIndex: _selected,
                onDestinationSelected: (index) =>
                    setState(() => _selected = index),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: 'Início',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.local_library_outlined),
                    selectedIcon: Icon(Icons.local_library_rounded),
                    label: 'Biblioteca',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewBook extends StatelessWidget {
  const _PreviewBook({
    required this.title,
    required this.subtitle,
    this.progress,
  });

  final String title;
  final String subtitle;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SoftCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          BookCover(title: title, coverPath: null, width: 78, height: 104),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.titleSmall),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: text.bodySmall?.copyWith(
                    color: context.tokens.textSecondary,
                  ),
                ),
                if (progress != null) ...[
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: progress),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
