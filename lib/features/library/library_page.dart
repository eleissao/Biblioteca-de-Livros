import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme/app_tokens.dart';
import '../../data/app_database.dart';
import '../../data/library_repository.dart';
import '../../shared/app_backdrop.dart';
import '../../shared/book_cover.dart';
import '../../shared/page_kit.dart';
import 'import_action.dart';

class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final books = ref.watch(booksWithProgressProvider);
    final importing = ref.watch(importControllerProvider).importing;

    return ContentWidth(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      child: books.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: EmptyState(
            icon: Icons.storage_outlined,
            title: 'Não foi possível abrir a biblioteca',
            message: 'Feche e abra o aplicativo novamente para tentar de novo.',
          ),
        ),
        data: (items) {
          final filtered = _filter(items);
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: PageHeader(
                  eyebrow: 'Estante',
                  title: 'Biblioteca',
                  subtitle: items.isEmpty
                      ? 'Seus PDFs ficam aqui, disponíveis mesmo sem internet.'
                      : '${items.length} ${items.length == 1 ? 'livro' : 'livros'} no armazenamento do aplicativo.',
                  actions: [
                    FilledButton.icon(
                      onPressed: importing
                          ? null
                          : () => startImport(context, ref),
                      icon: importing
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.add_rounded, size: 20),
                      label: Text(importing ? 'Importando' : 'Importar PDF'),
                    ),
                  ],
                ),
              ),
              if (items.isNotEmpty) ...[
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
                SliverToBoxAdapter(
                  child: _SearchField(
                    controller: _search,
                    onChanged: (value) => setState(() => _query = value),
                    onClear: () {
                      _search.clear();
                      setState(() => _query = '');
                    },
                  ),
                ),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 20)),
              if (items.isEmpty)
                SliverToBoxAdapter(
                  child: EmptyState(
                    icon: Icons.library_books_outlined,
                    title: 'Nenhum PDF importado',
                    message:
                        'Escolha um PDF no dispositivo. A importação valida '
                        'o arquivo, gera a capa da primeira página e guarda tudo '
                        'em uma pasta privada do aplicativo.',
                    action: FilledButton.icon(
                      onPressed: importing
                          ? null
                          : () => startImport(context, ref),
                      icon: const Icon(Icons.file_open_outlined),
                      label: const Text('Escolher um PDF'),
                    ),
                  ),
                )
              else if (filtered.isEmpty)
                SliverToBoxAdapter(
                  child: EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'Nada encontrado',
                    message: 'Nenhum livro tem "$_query" no título.',
                    action: OutlinedButton(
                      onPressed: () {
                        _search.clear();
                        setState(() => _query = '');
                      },
                      child: const Text('Limpar busca'),
                    ),
                  ),
                )
              else
                SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 186,
                    mainAxisSpacing: 22,
                    crossAxisSpacing: 18,
                    childAspectRatio: 0.52,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) =>
                      _BookTile(item: filtered[index]),
                ),
            ],
          );
        },
      ),
    );
  }

  List<BookWithProgress> _filter(List<BookWithProgress> items) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) {
      return items;
    }
    return items
        .where((item) => item.book.title.toLowerCase().contains(query))
        .toList();
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Buscar por título',
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  onPressed: onClear,
                  icon: const Icon(Icons.close_rounded),
                  tooltip: 'Limpar busca',
                ),
        ),
      ),
    );
  }
}

class _BookTile extends ConsumerWidget {
  const _BookTile({required this.item});

  final BookWithProgress item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final book = item.book;
    final progress = item.progress;

    final subtitle = item.finished
        ? 'Concluído'
        : item.started
        ? 'Página ${progress!.page} de ${book.pageCount}'
        : '${book.pageCount} páginas';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: InkWell(
                  borderRadius: tokens.mediumRadius,
                  onTap: () => context.push('/reader/${book.id}'),
                  child: BookCover(
                    title: book.title,
                    coverPath: book.coverPath,
                  ),
                ),
              ),
              Positioned(top: 6, right: 6, child: _BookMenu(book: book)),
              if (item.started && !item.finished)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(tokens.radiusMedium),
                    ),
                    child: LinearProgressIndicator(
                      value: progress!.percent,
                      minHeight: 4,
                      backgroundColor: Colors.black26,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        InkWell(
          onTap: () => context.push('/reader/${book.id}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                book.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.titleSmall?.copyWith(color: tokens.textPrimary),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: text.bodySmall?.copyWith(color: tokens.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BookMenu extends ConsumerWidget {
  const _BookMenu({required this.book});

  final BookRow book;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    return Material(
      color: tokens.surface.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: PopupMenuButton<String>(
        tooltip: 'Opções do livro',
        icon: Icon(
          Icons.more_vert_rounded,
          size: 18,
          color: tokens.textPrimary,
        ),
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 160),
        onSelected: (value) {
          if (value == 'open') {
            context.push('/reader/${book.id}');
          } else if (value == 'delete') {
            _confirmDelete(context, ref);
          }
        },
        itemBuilder: (context) => const [
          PopupMenuItem(
            value: 'open',
            child: ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.menu_book_outlined),
              title: Text('Abrir'),
            ),
          ),
          PopupMenuItem(
            value: 'delete',
            child: ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.delete_outline_rounded),
              title: Text('Excluir'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir livro'),
        content: Text(
          '"${book.title}" será removido da biblioteca junto com o PDF e a '
          'capa guardados pelo aplicativo. O arquivo original que você '
          'importou não é tocado.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    await ref.read(libraryActionsProvider).deleteBook(book);
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('"${book.title}" foi excluído.')));
    }
  }
}
