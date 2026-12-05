import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme/app_tokens.dart';
import '../../core/formatters.dart';
import '../../data/library_repository.dart';
import '../../shared/app_backdrop.dart';
import '../../shared/book_cover.dart';
import '../../shared/page_kit.dart';
import '../library/import_action.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final books = ref.watch(booksWithProgressProvider);
    final importing = ref.watch(importControllerProvider).importing;

    return ContentWidth(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
      child: books.when(
        loading: () => const Padding(
          padding: EdgeInsets.only(top: 120),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (error, stack) => Padding(
          padding: const EdgeInsets.only(top: 100),
          child: EmptyState(
            icon: Icons.storage_outlined,
            title: 'Não foi possível carregar a biblioteca',
            message:
                'Feche e abra o aplicativo novamente. Se o problema '
                'continuar, verifique o espaço livre no dispositivo.',
          ),
        ),
        data: (items) => SingleChildScrollView(
          child: _HomeContent(items: items, importing: importing),
        ),
      ),
    );
  }
}

class _HomeContent extends ConsumerWidget {
  const _HomeContent({required this.items, required this.importing});

  final List<BookWithProgress> items;
  final bool importing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();
    final greeting = greetingForHour(now.hour);

    final inProgress = items
        .where((item) => item.started && !item.finished)
        .length;
    final finished = items.where((item) => item.finished).length;

    final current = _currentBook(items);
    final recent = items.take(10).toList();
    final importButton = FilledButton.icon(
      onPressed: importing ? null : () => startImport(context, ref),
      icon: importing
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.add_rounded, size: 20),
      label: Text(importing ? 'Importando' : 'Importar PDF'),
    );
    final greetingText = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          style: text.labelLarge?.copyWith(
            color: tokens.primary,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Sua biblioteca',
          style: text.displaySmall?.copyWith(fontFamily: tokens.displayFont),
        ),
        const SizedBox(height: 4),
        Text(
          '${formatDate(now)} · leitura offline no seu ritmo',
          style: text.bodyMedium?.copyWith(color: tokens.textSecondary),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 580) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ThemeEmblem(size: 52),
                      const SizedBox(width: 14),
                      Expanded(child: greetingText),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(width: double.infinity, child: importButton),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ThemeEmblem(size: 52),
                const SizedBox(width: 14),
                Expanded(child: greetingText),
                const SizedBox(width: 12),
                importButton,
              ],
            );
          },
        ),
        const SizedBox(height: 28),
        if (items.isEmpty)
          EmptyState(
            icon: Icons.menu_book_rounded,
            title: 'Sua estante está vazia',
            message:
                'Importe um PDF para começar. O arquivo é copiado para o '
                'armazenamento do aplicativo, então mover ou apagar o original '
                'não afeta a sua biblioteca.',
            action: FilledButton.icon(
              onPressed: importing ? null : () => startImport(context, ref),
              icon: const Icon(Icons.file_open_outlined),
              label: const Text('Escolher um PDF'),
            ),
          )
        else ...[
          if (current != null) _ContinueCard(item: current),
          const SizedBox(height: 30),
          if (recent.isNotEmpty) ...[
            SectionTitle(
              title: 'Recentes',
              trailing: TextButton(
                onPressed: () => context.go('/library'),
                child: const Text('Ver biblioteca'),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height:
                  _RecentBook.coverHeight +
                  12 +
                  MediaQuery.textScalerOf(context).scale(56),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: recent.length,
                clipBehavior: Clip.none,
                separatorBuilder: (_, _) => const SizedBox(width: 16),
                itemBuilder: (context, index) =>
                    _RecentBook(item: recent[index]),
              ),
            ),
            const SizedBox(height: 30),
          ],
          SectionTitle(title: 'Resumo'),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 620;
              final cards = [
                _StatCard(
                  value: '${items.length}',
                  label: items.length == 1 ? 'livro' : 'livros',
                  icon: Icons.auto_stories_outlined,
                ),
                _StatCard(
                  value: '$inProgress',
                  label: 'em andamento',
                  icon: Icons.bookmark_outline_rounded,
                ),
                _StatCard(
                  value: '$finished',
                  label: 'concluídos',
                  icon: Icons.task_alt_rounded,
                ),
              ];
              if (compact) {
                return Column(
                  children: [
                    for (var i = 0; i < cards.length; i++) ...[
                      if (i > 0) const SizedBox(height: 10),
                      cards[i],
                    ],
                  ],
                );
              }
              return Row(
                children: [
                  for (var i = 0; i < cards.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(child: cards[i]),
                  ],
                ],
              );
            },
          ),
        ],
      ],
    );
  }

  BookWithProgress? _currentBook(List<BookWithProgress> items) {
    if (items.isEmpty) {
      return null;
    }
    for (final item in items) {
      if (item.started && !item.finished) {
        return item;
      }
    }
    return items.first;
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.item});

  final BookWithProgress item;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final progress = item.progress;
    final started = progress != null && progress.page > 1;
    final percent = progress?.percent ?? 0;
    final page = progress?.page ?? 1;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: tokens.largeRadius,
        onTap: () => context.push('/reader/${item.book.id}'),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                tokens.primary.withValues(alpha: tokens.isDark ? 0.28 : 0.12),
                tokens.surface,
              ],
            ),
            borderRadius: tokens.largeRadius,
            border: Border.all(color: tokens.border),
          ),
          padding: const EdgeInsets.all(20),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final vertical = constraints.maxWidth < 560;
              final cover = BookCover(
                title: item.book.title,
                coverPath: item.book.coverPath,
                width: vertical ? 120 : 150,
                height: vertical ? 160 : 200,
              );
              final details = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    started ? 'CONTINUAR LENDO' : 'PRONTO PARA COMEÇAR',
                    style: text.labelSmall?.copyWith(
                      color: tokens.primary,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.headlineSmall?.copyWith(
                      fontFamily: tokens.displayFont,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    started
                        ? 'Página $page de ${item.book.pageCount} · ${formatPercent(percent)}'
                        : '${item.book.pageCount} páginas · ${formatBytes(item.book.fileSize)}',
                    style: text.bodyMedium?.copyWith(
                      color: tokens.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: percent,
                      minHeight: 7,
                      backgroundColor: tokens.surfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed: () =>
                            context.push('/reader/${item.book.id}'),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(started ? 'Continuar' : 'Começar a ler'),
                      ),
                      Text(
                        progress?.updatedAt == null
                            ? 'Adicionado em ${formatDate(item.book.importedAt)}'
                            : 'Última leitura em ${formatDate(progress!.updatedAt)}',
                        style: text.bodySmall?.copyWith(
                          color: tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              );

              if (vertical) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [cover, const SizedBox(height: 18), details],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  cover,
                  const SizedBox(width: 22),
                  Expanded(child: details),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _RecentBook extends StatelessWidget {
  const _RecentBook({required this.item});

  static const coverHeight = 178.0;

  final BookWithProgress item;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    return SizedBox(
      width: 134,
      child: InkWell(
        borderRadius: tokens.mediumRadius,
        onTap: () => context.push('/reader/${item.book.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              child: BookCover(
                title: item.book.title,
                coverPath: item.book.coverPath,
                width: 134,
                height: coverHeight,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              item.book.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.titleSmall?.copyWith(color: tokens.textPrimary),
            ),
            const SizedBox(height: 2),
            Text(
              item.finished
                  ? 'Concluído'
                  : item.started
                  ? 'Página ${item.progress!.page}'
                  : '${item.book.pageCount} páginas',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall?.copyWith(color: tokens.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        children: [
          Icon(icon, color: tokens.primary, size: 22),
          const SizedBox(width: 12),
          Text(
            value,
            style: text.headlineSmall?.copyWith(fontFamily: tokens.displayFont),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: text.bodyMedium?.copyWith(color: tokens.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
