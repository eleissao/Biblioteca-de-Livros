import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme/app_tokens.dart';
import '../../core/file_storage_service.dart';
import '../../core/formatters.dart';
import '../../shared/app_backdrop.dart';
import '../../shared/page_kit.dart';
import '../reader/reader_settings_panel.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;

    return ContentWidth(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
      child: ListView(
        children: [
          const PageHeader(
            eyebrow: 'Preferências',
            title: 'Ajustes',
            subtitle:
                'Aparência, conforto de leitura, armazenamento e '
                'informações do aplicativo.',
          ),
          const SizedBox(height: 18),
          SectionTitle(title: 'Aparência'),
          const SizedBox(height: 12),
          SoftCard(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final details = Row(
                  children: [
                    const ThemeEmblem(size: 52),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tokens.name, style: text.titleLarge),
                          const SizedBox(height: 4),
                          Text(
                            tokens.description,
                            style: text.bodyMedium?.copyWith(
                              color: tokens.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
                final action = OutlinedButton(
                  onPressed: () => context.go('/themes'),
                  child: const Text(
                    'Explorar temas',
                    textAlign: TextAlign.center,
                  ),
                );
                if (constraints.maxWidth < 640) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [details, const SizedBox(height: 12), action],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: details),
                    const SizedBox(width: 12),
                    action,
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 26),
          SectionTitle(title: 'Leitura'),
          const SizedBox(height: 12),
          const SoftCard(child: ReaderSettingsPanel()),
          const SizedBox(height: 26),
          const SectionTitle(title: 'Armazenamento'),
          const SizedBox(height: 12),
          const _StorageCard(),
          const SizedBox(height: 26),
          const SectionTitle(title: 'Sobre'),
          const SizedBox(height: 12),
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_stories_rounded, color: tokens.primary),
                    const SizedBox(width: 12),
                    Expanded(child: Text('Livro', style: text.titleLarge)),
                    Text(
                      'versão 1.0.1',
                      style: text.bodySmall?.copyWith(
                        color: tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Biblioteca digital e leitor de PDF que funciona sem internet. '
                  'Os livros e as capas ficam em uma pasta privada do '
                  'aplicativo.',
                  style: text.bodyMedium?.copyWith(color: tokens.textSecondary),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _showAdaptedInfo(context),
                      icon: const Icon(Icons.info_outline_rounded),
                      label: const Text('Sobre o modo adaptado'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _showLicenses(context),
                      icon: const Icon(Icons.font_download_outlined),
                      label: const Text('Fontes e licenças'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _showPrivacy(context),
                      icon: const Icon(Icons.lock_outline_rounded),
                      label: const Text('Privacidade'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAdaptedInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modo adaptado'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'O modo adaptado extrai o texto do PDF e o reorganiza para '
                'facilitar a leitura no celular ou em telas estreitas.',
              ),
              SizedBox(height: 12),
              Text('O que funciona bem:'),
              SizedBox(height: 4),
              Text(
                '• Livros com texto selecionável, em uma coluna.\n'
                '• Ajuste de fonte, entrelinha, margens e cores.\n'
                '• Navegação página a página com o progresso salvo.',
              ),
              SizedBox(height: 12),
              Text('Limitações:'),
              SizedBox(height: 4),
              Text(
                '• Duas ou mais colunas podem ser lidas fora de ordem.\n'
                '• Tabelas, fórmulas e notas de rodapé perdem a posição.\n'
                '• Imagens e gráficos não aparecem no texto extraído.\n'
                '• Digitalizações sem camada de texto ficam vazias.',
              ),
              SizedBox(height: 12),
              Text(
                'Reconhecimento de texto por OCR não faz parte desta versão. '
                'Quando o texto não é extraído, use o modo original.',
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendi'),
          ),
        ],
      ),
    );
  }

  void _showLicenses(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Fontes e licenças'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'O aplicativo inclui Inter, Literata, Nunito e Cormorant '
                'Garamond. As quatro famílias são distribuídas sob a SIL Open '
                'Font License 1.1, que permite usar, estudar, modificar e '
                'redistribuir as fontes, inclusive em aplicativos.',
              ),
              SizedBox(height: 12),
              Text(
                'Os textos completos das licenças acompanham o aplicativo na '
                'pasta assets/fonts.',
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  void _showPrivacy(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacidade'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Nenhum dado sai do dispositivo. O aplicativo não usa contas, '
                'anúncios, análise de uso nem conexão com servidores.',
              ),
              SizedBox(height: 12),
              Text(
                'Os PDFs são copiados para o armazenamento privado do '
                'aplicativo. Ao excluir um livro, apenas esses arquivos '
                'internos e a capa são removidos; o PDF original escolhido por '
                'você permanece onde estava.',
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }
}

class _StorageCard extends ConsumerStatefulWidget {
  const _StorageCard();

  @override
  ConsumerState<_StorageCard> createState() => _StorageCardState();
}

class _StorageCardState extends ConsumerState<_StorageCard> {
  late Future<StorageUsage> _usage;

  @override
  void initState() {
    super.initState();
    _usage = ref.read(fileStorageServiceProvider).computeUsage();
  }

  void _refresh() {
    setState(() {
      _usage = ref.read(fileStorageServiceProvider).computeUsage();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    return SoftCard(
      child: FutureBuilder<StorageUsage>(
        future: _usage,
        builder: (context, snapshot) {
          final usage = snapshot.data;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.sd_storage_outlined, color: tokens.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      usage == null
                          ? 'Calculando uso…'
                          : '${formatBytes(usage.total)} em uso',
                      style: text.titleMedium,
                    ),
                  ),
                  IconButton(
                    onPressed: _refresh,
                    icon: const Icon(Icons.refresh_rounded),
                    tooltip: 'Recalcular',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (usage != null) ...[
                _StorageRow(label: 'PDFs', value: formatBytes(usage.pdfBytes)),
                _StorageRow(
                  label: 'Capas',
                  value: formatBytes(usage.coverBytes),
                ),
                if (usage.databaseBytes case final bytes?)
                  _StorageRow(
                    label: 'Banco de dados',
                    value: formatBytes(bytes),
                  ),
                const SizedBox(height: 8),
                Text(
                  'O espaço é liberado ao excluir livros na biblioteca.',
                  style: text.bodySmall?.copyWith(color: tokens.textSecondary),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _StorageRow extends StatelessWidget {
  const _StorageRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: tokens.textSecondary),
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: tokens.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
