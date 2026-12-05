import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

/// Desenhos de fundo e emblemas originais dos temas.
///
/// Nada aqui usa imagens, logotipos ou cenas das séries. São formas vetoriais
/// desenhadas em código, escaláveis e offline.

// ---------------------------------------------------------------------------
// Friends
// ---------------------------------------------------------------------------

class FriendsBackdrop extends CustomPainter {
  FriendsBackdrop(this.tokens);

  final AppTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = tokens.primary.withValues(alpha: 0.10);
    final ringSoft = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = tokens.secondary.withValues(alpha: 0.10);

    // Anéis de café espalhados, como marcas de xícara sobre a mesa.
    final centers = <Offset>[
      Offset(size.width * 0.86, size.height * 0.12),
      Offset(size.width * 0.08, size.height * 0.72),
      Offset(size.width * 0.72, size.height * 0.86),
    ];
    for (var i = 0; i < centers.length; i++) {
      final c = centers[i];
      final radius = size.shortestSide * (0.10 + i * 0.03);
      canvas.drawCircle(c, radius, i.isEven ? ring : ringSoft);
      canvas.drawCircle(c, radius * 0.72, i.isEven ? ringSoft : ring);
    }

    // Molduras amarelas da porta, como arcos suaves nas laterais.
    final frame = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFE8B23A).withValues(alpha: 0.20);
    final archRect = Rect.fromLTWH(
      -size.width * 0.12,
      size.height * 0.18,
      size.width * 0.5,
      size.height * 1.1,
    );
    canvas.drawArc(
      Rect.fromLTWH(
        archRect.left,
        archRect.top,
        archRect.width,
        archRect.width,
      ),
      math.pi,
      math.pi,
      false,
      frame,
    );
    canvas.drawLine(
      Offset(archRect.left, archRect.top + archRect.width / 2),
      Offset(archRect.left, archRect.bottom),
      frame,
    );
    canvas.drawLine(
      Offset(archRect.right, archRect.top + archRect.width / 2),
      Offset(archRect.right, archRect.bottom),
      frame,
    );

    // Sofá laranja simplificado ao pé da tela.
    final couch = Paint()
      ..color = const Color(0xFFC65D33).withValues(alpha: 0.12);
    final couchTop = size.height * 0.86;
    final couchWidth = math.min(size.width * 0.62, 620.0);
    final left = (size.width - couchWidth) / 2;
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, couchTop, couchWidth, size.height * 0.16),
      Radius.circular(tokens.radiusLarge),
    );
    canvas.drawRRect(body, couch);
    final armWidth = couchWidth * 0.14;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          left - armWidth * 0.5,
          couchTop - 8,
          armWidth,
          size.height * 0.18,
        ),
        Radius.circular(armWidth / 2),
      ),
      couch,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          left + couchWidth - armWidth * 0.5,
          couchTop - 8,
          armWidth,
          size.height * 0.18,
        ),
        Radius.circular(armWidth / 2),
      ),
      couch,
    );
    final cushion = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = tokens.secondary.withValues(alpha: 0.10);
    for (var i = 1; i < 3; i++) {
      final x = left + couchWidth * i / 3;
      canvas.drawLine(
        Offset(x, couchTop + 10),
        Offset(x, couchTop + size.height * 0.14),
        cushion,
      );
    }
  }

  @override
  bool shouldRepaint(covariant FriendsBackdrop oldDelegate) =>
      oldDelegate.tokens.primary != tokens.primary ||
      oldDelegate.tokens.secondary != tokens.secondary;
}

class FriendsEmblem extends CustomPainter {
  FriendsEmblem(this.tokens);

  final AppTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / 48;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2 * scale
      ..strokeCap = StrokeCap.round
      ..color = tokens.primary;
    final fill = Paint()..color = tokens.secondary.withValues(alpha: 0.9);

    final cup = RRect.fromRectAndRadius(
      Rect.fromLTWH(10 * scale, 20 * scale, 20 * scale, 16 * scale),
      Radius.circular(5 * scale),
    );
    canvas.drawRRect(cup, fill);
    canvas.drawRRect(cup, stroke);
    // Alça.
    canvas.drawArc(
      Rect.fromLTWH(29 * scale, 23 * scale, 10 * scale, 10 * scale),
      -math.pi / 2,
      math.pi,
      false,
      stroke,
    );
    // Pires.
    canvas.drawLine(
      Offset(7 * scale, 38 * scale),
      Offset(35 * scale, 38 * scale),
      stroke,
    );
    // Vapor.
    final steam = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8 * scale
      ..strokeCap = StrokeCap.round
      ..color = tokens.primary.withValues(alpha: 0.7);
    for (var i = 0; i < 3; i++) {
      final x = (16 + i * 5) * scale;
      final path = Path()
        ..moveTo(x, 16 * scale)
        ..quadraticBezierTo(x - 3 * scale, 11 * scale, x, 6 * scale);
      canvas.drawPath(path, steam);
    }
  }

  @override
  bool shouldRepaint(covariant FriendsEmblem oldDelegate) =>
      oldDelegate.tokens.primary != tokens.primary ||
      oldDelegate.tokens.secondary != tokens.secondary;
}

// ---------------------------------------------------------------------------
// Grey's Anatomy
// ---------------------------------------------------------------------------

class GreysBackdrop extends CustomPainter {
  GreysBackdrop(this.tokens);

  final AppTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = tokens.primary.withValues(alpha: 0.05);
    const spacing = 46.0;
    for (var x = 0.0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    // Traçado de eletrocardiograma atravessando a tela.
    final wave = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round
      ..color = tokens.secondary.withValues(alpha: 0.16);
    final mid = size.height * 0.28;
    final path = Path()..moveTo(0, mid);
    final step = size.width / 9;
    for (var i = 0; i < 9; i++) {
      final x = step * i;
      path
        ..lineTo(x + step * 0.35, mid)
        ..lineTo(x + step * 0.44, mid + 26)
        ..lineTo(x + step * 0.5, mid - 70)
        ..lineTo(x + step * 0.58, mid + 34)
        ..lineTo(x + step * 0.66, mid)
        ..lineTo(x + step, mid);
    }
    canvas.drawPath(path, wave);

    // Cruz médica discreta.
    final cross = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..color = tokens.primary.withValues(alpha: 0.05);
    final c = Offset(size.width * 0.9, size.height * 0.82);
    final arm = size.shortestSide * 0.05;
    canvas.drawLine(c.translate(-arm, 0), c.translate(arm, 0), cross);
    canvas.drawLine(c.translate(0, -arm), c.translate(0, arm), cross);
  }

  @override
  bool shouldRepaint(covariant GreysBackdrop oldDelegate) =>
      oldDelegate.tokens.primary != tokens.primary ||
      oldDelegate.tokens.secondary != tokens.secondary;
}

class GreysEmblem extends CustomPainter {
  GreysEmblem(this.tokens);

  final AppTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / 48;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4 * scale
      ..color = tokens.primary;
    final accent = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4 * scale
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = tokens.secondary;
    canvas.drawCircle(Offset(24 * scale, 24 * scale), 17 * scale, ring);
    final path = Path()
      ..moveTo(9 * scale, 24 * scale)
      ..lineTo(17 * scale, 24 * scale)
      ..lineTo(20 * scale, 31 * scale)
      ..lineTo(25 * scale, 14 * scale)
      ..lineTo(29 * scale, 24 * scale)
      ..lineTo(39 * scale, 24 * scale);
    canvas.drawPath(path, accent);
  }

  @override
  bool shouldRepaint(covariant GreysEmblem oldDelegate) =>
      oldDelegate.tokens.primary != tokens.primary ||
      oldDelegate.tokens.secondary != tokens.secondary;
}

// ---------------------------------------------------------------------------
// Once Upon a Time
// ---------------------------------------------------------------------------

class OuatBackdrop extends CustomPainter {
  OuatBackdrop(this.tokens);

  final AppTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    // Estrelas e pontos de luz.
    final star = Paint()..color = tokens.secondary.withValues(alpha: 0.22);
    final random = math.Random(7);
    for (var i = 0; i < 42; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height * 0.5;
      canvas.drawCircle(Offset(x, y), random.nextDouble() * 1.4 + 0.4, star);
    }

    final forest = Paint()..color = tokens.primary.withValues(alpha: 0.07);
    final forestDeep = Paint()..color = tokens.primary.withValues(alpha: 0.10);

    // Floresta de pinheiros no rodapé.
    final baseY = size.height;
    final treeWidth = math.max(size.width / 26, 26.0);
    for (
      var x = -treeWidth;
      x < size.width + treeWidth;
      x += treeWidth * 0.82
    ) {
      final height = treeWidth * (1.6 + (x.hashCode % 5) * 0.12);
      _pine(canvas, Offset(x, baseY), treeWidth, height, forest);
    }

    // Castelo ao centro.
    final castleCenter = size.width / 2;
    final castleWidth = math.min(size.width * 0.34, 300.0);
    final castleHeight = castleWidth * 0.42;
    _castle(
      canvas,
      Rect.fromLTWH(
        castleCenter - castleWidth / 2,
        baseY - castleHeight,
        castleWidth,
        castleHeight,
      ),
      forestDeep,
    );
  }

  void _pine(
    Canvas canvas,
    Offset base,
    double width,
    double height,
    Paint paint,
  ) {
    final path = Path()
      ..moveTo(base.dx, base.dy - height)
      ..lineTo(base.dx - width / 2, base.dy)
      ..lineTo(base.dx + width / 2, base.dy)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _castle(Canvas canvas, Rect rect, Paint paint) {
    final path = Path();
    final battlement = rect.width / 12;
    path
      ..moveTo(rect.left, rect.bottom)
      ..lineTo(rect.left, rect.top + rect.height * 0.42)
      ..lineTo(rect.left + battlement, rect.top + rect.height * 0.42)
      ..lineTo(rect.left + battlement, rect.top + rect.height * 0.3)
      ..lineTo(rect.left + battlement * 2, rect.top + rect.height * 0.3)
      ..lineTo(rect.left + battlement * 2, rect.top + rect.height * 0.42)
      ..lineTo(rect.left + battlement * 4, rect.top + rect.height * 0.42)
      ..lineTo(rect.left + battlement * 4, rect.top + rect.height * 0.2)
      ..lineTo(rect.left + battlement * 5, rect.top + rect.height * 0.1)
      ..lineTo(rect.left + battlement * 6, rect.top + rect.height * 0.2)
      ..lineTo(rect.left + battlement * 6, rect.top + rect.height * 0.42)
      ..lineTo(rect.left + battlement * 8, rect.top + rect.height * 0.42)
      ..lineTo(rect.left + battlement * 8, rect.top + rect.height * 0.3)
      ..lineTo(rect.left + battlement * 9, rect.top + rect.height * 0.3)
      ..lineTo(rect.left + battlement * 9, rect.top + rect.height * 0.42)
      ..lineTo(rect.left + battlement * 10, rect.top + rect.height * 0.42)
      ..lineTo(rect.right, rect.top + rect.height * 0.42)
      ..lineTo(rect.right, rect.bottom)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant OuatBackdrop oldDelegate) =>
      oldDelegate.tokens.primary != tokens.primary ||
      oldDelegate.tokens.secondary != tokens.secondary;
}

class OuatEmblem extends CustomPainter {
  OuatEmblem(this.tokens);

  final AppTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / 48;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * scale
      ..strokeJoin = StrokeJoin.round
      ..color = tokens.primary;
    final gold = Paint()
      ..style = PaintingStyle.fill
      ..color = tokens.secondary;

    // Coroa.
    final crown = Path()
      ..moveTo(12 * scale, 24 * scale)
      ..lineTo(11 * scale, 13 * scale)
      ..lineTo(18 * scale, 19 * scale)
      ..lineTo(24 * scale, 10 * scale)
      ..lineTo(30 * scale, 19 * scale)
      ..lineTo(37 * scale, 13 * scale)
      ..lineTo(36 * scale, 24 * scale)
      ..close();
    canvas.drawPath(crown, gold);
    canvas.drawPath(crown, stroke);
    // Base da coroa.
    canvas.drawLine(
      Offset(13 * scale, 28 * scale),
      Offset(35 * scale, 28 * scale),
      stroke,
    );
    // Torre central.
    final tower = Path()
      ..moveTo(20 * scale, 38 * scale)
      ..lineTo(20 * scale, 31 * scale)
      ..lineTo(24 * scale, 27 * scale)
      ..lineTo(28 * scale, 31 * scale)
      ..lineTo(28 * scale, 38 * scale)
      ..close();
    canvas.drawPath(tower, stroke);
  }

  @override
  bool shouldRepaint(covariant OuatEmblem oldDelegate) =>
      oldDelegate.tokens.primary != tokens.primary ||
      oldDelegate.tokens.secondary != tokens.secondary;
}
