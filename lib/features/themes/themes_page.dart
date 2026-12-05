import 'dart:developer' as developer;
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme/app_tokens.dart';
import '../../app/theme/theme_registry.dart';
import '../../shared/app_backdrop.dart';
import '../../shared/page_kit.dart';
import '../../shared/theme_swatch.dart';
import 'theme_preview.dart';

class ThemesPage extends ConsumerWidget {
  const ThemesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(themeControllerProvider);

    return ContentWidth(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
      child: ListView(
        children: [
          const PageHeader(
            title: 'Temas',
            subtitle:
                'Escolha um tema para ver a prévia. As preferências de leitura '
                'ficam em Ajustes.',
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 18.0;
              final columns = math.max(
                1,
                ((constraints.maxWidth + spacing) / (240 + spacing)).floor(),
              );
              final width =
                  (constraints.maxWidth - (columns - 1) * spacing) / columns;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final theme in appThemes)
                    SizedBox(
                      width: width,
                      child: ThemeSwatch(
                        tokens: theme,
                        selected: theme.id == selected,
                        onTap: () => showDialog<void>(
                          context: context,
                          barrierDismissible: false,
                          builder: (context) => _ThemeDialog(theme: theme),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ThemeDialog extends ConsumerStatefulWidget {
  const _ThemeDialog({required this.theme});

  final AppTokens theme;

  @override
  ConsumerState<_ThemeDialog> createState() => _ThemeDialogState();
}

class _ThemeDialogState extends ConsumerState<_ThemeDialog> {
  bool _saving = false;
  bool _failed = false;

  Future<void> _apply() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await ref.read(themeControllerProvider.notifier).select(widget.theme.id);
      if (mounted) Navigator.of(context).pop();
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao salvar o tema',
        name: 'livro.temas',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) return;
      setState(() {
        _saving = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_saving,
      child: Dialog(
        insetPadding: const EdgeInsets.all(12),
        child: SizedBox(
          width: 560,
          height: 640,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Text(
                  'Prévia de ${widget.theme.name}',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(child: ThemePreview(tokens: widget.theme)),
              if (_failed)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      'Não foi possível salvar o tema. Tente novamente.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: OverflowBar(
                  alignment: MainAxisAlignment.end,
                  spacing: 8,
                  overflowSpacing: 4,
                  children: [
                    TextButton(
                      onPressed: _saving
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: const Text('Cancelar'),
                    ),
                    FilledButton(
                      onPressed: _saving ? null : _apply,
                      child: Text(_saving ? 'Salvando…' : 'Aplicar tema'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
