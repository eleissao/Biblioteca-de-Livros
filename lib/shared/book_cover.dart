import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/providers.dart';

import 'package:material_ui/material_ui.dart';

import '../app/theme/app_tokens.dart';

/// Capa de um livro.
///
/// Usa a imagem gerada na importação quando ela existe. Se a capa falhou, ou o
/// arquivo sumiu, desenha uma alternativa com as iniciais e o emblema do tema.
/// A importação nunca é bloqueada por falta de capa.
class BookCover extends ConsumerWidget {
  const BookCover({
    super.key,
    required this.title,
    required this.coverPath,
    this.width,
    this.height,
    this.radius,
    this.showShadow = true,
  });

  final String title;
  final String? coverPath;
  final double? width;
  final double? height;
  final double? radius;
  final bool showShadow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final borderRadius = BorderRadius.circular(radius ?? tokens.radiusMedium);
    final path = coverPath;
    final bytes = path == null || path.isEmpty
        ? null
        : ref.watch(coverBytesProvider(path)).value;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: tokens.isDark ? 0.34 : 0.14,
                  ),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: bytes == null
            ? _Placeholder(title: title)
            : Image.memory(
                bytes,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
                errorBuilder: (context, error, stack) =>
                    _Placeholder(title: title),
              ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final initials = _initials(title);
    final emblem = tokens.emblem?.call(tokens);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            tokens.surfaceVariant,
            Color.lerp(tokens.surfaceVariant, tokens.surface, 0.75)!,
          ],
        ),
        border: Border.all(color: tokens.border),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 8,
            child: ColoredBox(color: tokens.primary.withValues(alpha: 0.55)),
          ),
          if (emblem != null)
            Positioned(
              right: 10,
              top: 10,
              width: 26,
              height: 26,
              child: Opacity(opacity: 0.5, child: CustomPaint(painter: emblem)),
            ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                initials,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: tokens.displayFont,
                  fontWeight: FontWeight.w600,
                  fontSize: 40,
                  color: tokens.primary.withValues(alpha: 0.8),
                ),
              ),
            ),
          ),
          Positioned(
            left: 18,
            right: 12,
            bottom: 10,
            child: Text(
              'PDF',
              style: TextStyle(
                fontFamily: tokens.bodyFont,
                fontSize: 10,
                letterSpacing: 2,
                fontWeight: FontWeight.w600,
                color: tokens.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _initials(String title) {
    final words = title
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.isEmpty) {
      return '?';
    }
    if (words.length == 1) {
      final word = words.first;
      return word.length >= 2
          ? word.substring(0, 2).toUpperCase()
          : word.toUpperCase();
    }
    return (words[0][0] + words[1][0]).toUpperCase();
  }
}
