import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme/app_tokens.dart';
import 'reader_settings.dart';

/// Controles do modo adaptado. Usado tanto nos Ajustes quanto no leitor.
class ReaderSettingsPanel extends ConsumerWidget {
  const ReaderSettingsPanel({super.key, this.showMode = true});

  final bool showMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(readerSettingsControllerProvider);
    final controller = ref.read(readerSettingsControllerProvider.notifier);
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showMode) ...[
          Text('Modo de abertura', style: text.titleMedium),
          const SizedBox(height: 4),
          Text(
            'O modo original mantém o layout do PDF. O adaptado extrai o texto '
            'e permite ajustar fonte, espaçamento e cores.',
            style: text.bodySmall?.copyWith(color: tokens.textSecondary),
          ),
          const SizedBox(height: 12),
          SegmentedButton<ReaderMode>(
            segments: const [
              ButtonSegment(
                value: ReaderMode.original,
                icon: Icon(Icons.picture_as_pdf_outlined),
                label: Text('Original'),
              ),
              ButtonSegment(
                value: ReaderMode.adapted,
                icon: Icon(Icons.format_align_left_rounded),
                label: Text('Adaptado'),
              ),
            ],
            selected: {settings.mode},
            onSelectionChanged: (selection) =>
                controller.setMode(selection.first),
          ),
          const SizedBox(height: 24),
        ],
        Text('Fonte', style: text.titleMedium),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final family in readerFontOptions)
              ChoiceChip(
                label: Text(
                  _fontLabel(family),
                  style: TextStyle(fontFamily: family),
                ),
                selected: settings.fontFamily == family,
                onSelected: (_) =>
                    controller.update(settings.copyWith(fontFamily: family)),
              ),
          ],
        ),
        const SizedBox(height: 22),
        _SliderRow(
          label: 'Tamanho do texto',
          valueLabel: '${settings.fontSize.round()} pt',
          value: settings.fontSize,
          min: 12,
          max: 34,
          divisions: 22,
          onChanged: (value) => controller.update(
            settings.copyWith(fontSize: value.roundToDouble()),
          ),
        ),
        _SliderRow(
          label: 'Entrelinha',
          valueLabel: settings.lineHeight.toStringAsFixed(2),
          value: settings.lineHeight,
          min: 1.2,
          max: 2.4,
          divisions: 12,
          onChanged: (value) =>
              controller.update(settings.copyWith(lineHeight: value)),
        ),
        _SliderRow(
          label: 'Margens',
          valueLabel: '${settings.margins.round()} px',
          value: settings.margins,
          min: 8,
          max: 64,
          divisions: 14,
          onChanged: (value) =>
              controller.update(settings.copyWith(margins: value)),
        ),
        const SizedBox(height: 8),
        Text('Cores do texto', style: text.titleMedium),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final preset in ReaderSettings.colorPresets)
              _ColorChoice(
                preset: preset,
                selected:
                    settings.backgroundColor == preset.background.toARGB32() &&
                    settings.textColor == preset.text.toARGB32(),
                onTap: () => controller.update(
                  settings.copyWith(
                    backgroundColor: preset.background.toARGB32(),
                    textColor: preset.text.toARGB32(),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 22),
        _TextPreview(settings: settings),
      ],
    );
  }

  static String _fontLabel(String family) {
    return switch (family) {
      'Cormorant' => 'Cormorant',
      'Literata' => 'Literata',
      'Nunito' => 'Nunito',
      _ => 'Inter',
    };
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Text(
              valueLabel,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: tokens.textSecondary),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          label: valueLabel,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    required this.preset,
    required this.selected,
    required this.onTap,
  });

  final ReaderColorPreset preset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Cores ${preset.name}',
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: 76,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? tokens.primary : tokens.border,
              width: selected ? 2 : 1,
            ),
            color: preset.background,
          ),
          child: Column(
            children: [
              Text(
                'Aa',
                style: TextStyle(
                  fontFamily: 'Literata',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: preset.text,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                preset.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  color: preset.text.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TextPreview extends StatelessWidget {
  const _TextPreview({required this.settings});

  final ReaderSettings settings;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return ClipRRect(
      borderRadius: tokens.mediumRadius,
      child: Container(
        width: double.infinity,
        color: Color(settings.backgroundColor),
        padding: EdgeInsets.all(settings.margins.clamp(8, 40)),
        child: Text(
          'Era uma vez um leitor que ajustava o texto ao seu jeito. '
          'Aqui você vê como a fonte, a entrelinha e as margens ficam '
          'antes de abrir um livro.',
          textAlign: TextAlign.justify,
          style: TextStyle(
            fontFamily: settings.fontFamily,
            fontSize: settings.fontSize,
            height: settings.lineHeight,
            color: Color(settings.textColor),
          ),
        ),
      ),
    );
  }
}

/// Abre os controles de leitura como painel deslizante.
Future<void> showReaderSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: const ReaderSettingsPanel(showMode: false),
          ),
        ),
      ),
    ),
  );
}
