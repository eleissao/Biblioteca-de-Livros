import 'package:material_ui/material_ui.dart';

import '../app_tokens.dart';
import '../motifs.dart';

/// Grey's Anatomy: azul acinzentado, verde cirúrgico, linhas finas e um
/// traçado de eletrocardiograma.
final AppTokens greysTokens = AppTokens(
  id: 'greys',
  name: "Grey's Anatomy",
  description: 'Azul do hospital, verde cirúrgico e linhas precisas.',
  brightness: Brightness.light,
  background: const Color(0xFFEDF1F4),
  surface: const Color(0xFFFFFFFF),
  surfaceVariant: const Color(0xFFE0E7ED),
  primary: const Color(0xFF35566F),
  onPrimary: const Color(0xFFFFFFFF),
  secondary: const Color(0xFF4F938C),
  onSecondary: const Color(0xFFFFFFFF),
  textPrimary: const Color(0xFF1E2933),
  textSecondary: const Color(0xFF5E6E7A),
  border: const Color(0xFFCFDAE2),
  success: const Color(0xFF3E8E88),
  warning: const Color(0xFFCDA23A),
  danger: const Color(0xFFB64D4D),
  radiusSmall: 2,
  radiusMedium: 8,
  radiusLarge: 12,
  displayFont: 'Inter',
  bodyFont: 'Inter',
  previewPalette: const [
    Color(0xFFEDF1F4),
    Color(0xFF35566F),
    Color(0xFF4F938C),
    Color(0xFFE0E7ED),
  ],
  backdrop: (tokens) => GreysBackdrop(tokens),
  emblem: (tokens) => GreysEmblem(tokens),
);
