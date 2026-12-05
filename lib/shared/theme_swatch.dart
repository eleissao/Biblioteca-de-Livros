import 'package:material_ui/material_ui.dart';

import '../app/theme/app_tokens.dart';

/// Prévia de um tema. Desenha uma miniatura de tela usando os tokens do tema,
/// sem precisar de imagens.
class ThemeSwatch extends StatelessWidget {
  const ThemeSwatch({
    super.key,
    required this.tokens,
    required this.selected,
    required this.onTap,
  });

  final AppTokens tokens;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final current = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Tema ${tokens.name}',
      child: InkWell(
        borderRadius: current.largeRadius,
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: current.surface.withValues(alpha: 0.9),
            borderRadius: current.largeRadius,
            border: Border.all(
              color: selected ? current.primary : current.border,
              width: selected ? 2 : 1,
            ),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Preview(tokens: tokens),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      tokens.name,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(color: current.textPrimary),
                    ),
                  ),
                  if (selected) ...[
                    const SizedBox(width: 8),
                    Tooltip(
                      message: 'Tema atual',
                      child: Icon(
                        Icons.check_circle_rounded,
                        size: 20,
                        color: current.primary,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                tokens.description,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: current.textSecondary),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final color in tokens.previewPalette)
                    Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(color: current.border, width: 1),
                      ),
                    ),
                  Icon(
                    tokens.isDark
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                    size: 16,
                    color: current.textSecondary,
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

class _Preview extends StatelessWidget {
  const _Preview({required this.tokens});

  final AppTokens tokens;

  @override
  Widget build(BuildContext context) {
    final emblem = tokens.emblem?.call(tokens);
    return AspectRatio(
      aspectRatio: 16 / 10,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      tokens.background,
                      Color.lerp(
                        tokens.background,
                        tokens.surfaceVariant,
                        0.6,
                      )!,
                    ],
                  ),
                ),
              ),
            ),
            if (tokens.backdrop != null)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: tokens.backdrop!(tokens)),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 34,
                        height: 34,
                        child: emblem != null
                            ? CustomPaint(painter: emblem)
                            : Icon(
                                tokens.isDark
                                    ? Icons.dark_mode_outlined
                                    : Icons.light_mode_outlined,
                                color: tokens.primary,
                              ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 46,
                        height: 6,
                        decoration: BoxDecoration(
                          color: tokens.textPrimary.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        width: 22,
                        height: 12,
                        decoration: BoxDecoration(
                          color: tokens.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    width: 90,
                    height: 7,
                    decoration: BoxDecoration(
                      color: tokens.textPrimary.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    width: 66,
                    height: 5,
                    decoration: BoxDecoration(
                      color: tokens.textSecondary.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Container(
                          height: 24,
                          decoration: BoxDecoration(
                            color: tokens.surface.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(color: tokens.border),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Container(
                          height: 24,
                          decoration: BoxDecoration(
                            color: tokens.secondary,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
