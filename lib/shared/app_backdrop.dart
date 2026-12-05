import 'package:material_ui/material_ui.dart';

import '../app/theme/app_tokens.dart';

/// Fundo comum das telas.
///
/// Aplica o gradiente suave e, quando o tema tem um desenho próprio, o pinta
/// atrás do conteúdo. Nenhuma tela precisa saber qual tema está ativo.
class AppBackdrop extends StatelessWidget {
  const AppBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final backdrop = tokens.backdrop?.call(tokens);
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  tokens.background,
                  Color.lerp(tokens.background, tokens.surfaceVariant, 0.45)!,
                ],
              ),
            ),
          ),
        ),
        if (backdrop != null)
          Positioned.fill(
            child: IgnorePointer(
              child: ClipRect(child: CustomPaint(painter: backdrop)),
            ),
          ),
        child,
      ],
    );
  }
}

/// Limita a largura do conteúdo em telas grandes e aplica margens.
class ContentWidth extends StatelessWidget {
  const ContentWidth({
    super.key,
    required this.child,
    this.maxWidth = 1180,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
