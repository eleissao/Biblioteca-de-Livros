import 'package:material_ui/material_ui.dart';

import '../app/theme/app_tokens.dart';

/// Cabeçalho de página com título, descrição e ações.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.eyebrow,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final String? eyebrow;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (eyebrow != null) ...[
            Text(
              eyebrow!.toUpperCase(),
              style: text.labelMedium?.copyWith(
                color: tokens.primary,
                letterSpacing: 2.4,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
          ],
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 12,
            children: [
              Text(
                title,
                style: text.displaySmall?.copyWith(
                  fontFamily: tokens.displayFont,
                  color: tokens.textPrimary,
                ),
              ),
              if (actions.isNotEmpty) ...actions,
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Text(
                subtitle!,
                style: text.bodyLarge?.copyWith(color: tokens.textSecondary),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Título de seção, menor que o cabeçalho da página.
class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: tokens.textPrimary),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Estado vazio com ícone, texto e ação opcional.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 44),
      decoration: BoxDecoration(
        color: tokens.surface.withValues(alpha: 0.7),
        borderRadius: tokens.largeRadius,
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: tokens.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: tokens.primary, size: 30),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            textAlign: TextAlign.center,
            style: text.titleLarge?.copyWith(color: tokens.textPrimary),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: tokens.textSecondary),
            ),
          ),
          if (action != null) ...[const SizedBox(height: 20), action!],
        ],
      ),
    );
  }
}

/// Emblema do tema em um círculo suave.
class ThemeEmblem extends StatelessWidget {
  const ThemeEmblem({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final emblem = tokens.emblem?.call(tokens);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tokens.primary.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      padding: EdgeInsets.all(size * 0.2),
      child: emblem == null
          ? Icon(Icons.menu_book_outlined, color: tokens.primary)
          : CustomPaint(painter: emblem),
    );
  }
}

/// Cartão translúcido usado nas seções.
class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: tokens.surface.withValues(alpha: 0.92),
        borderRadius: tokens.largeRadius,
        border: Border.all(color: tokens.border),
      ),
      child: child,
    );
    if (onTap == null) {
      return content;
    }
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: tokens.largeRadius,
        onTap: onTap,
        child: content,
      ),
    );
  }
}
