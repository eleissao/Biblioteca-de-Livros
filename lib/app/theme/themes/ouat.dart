import 'package:material_ui/material_ui.dart';

import '../app_tokens.dart';
import '../motifs.dart';

/// Once Upon a Time: verde de floresta, dourado envelhecido, papel e uma
/// silhueta de castelo entre pinheiros.
final AppTokens ouatTokens = AppTokens(
  id: 'ouat',
  name: 'Once Upon a Time',
  description: 'Floresta, castelo e dourado sobre papel envelhecido.',
  brightness: Brightness.light,
  background: const Color(0xFFF3E8D2),
  surface: const Color(0xFFFBF4E3),
  surfaceVariant: const Color(0xFFE7D7B6),
  primary: const Color(0xFF22412E),
  onPrimary: const Color(0xFFF6EEDB),
  secondary: const Color(0xFFA5781F),
  onSecondary: const Color(0xFF170F03),
  textPrimary: const Color(0xFF2B2519),
  textSecondary: const Color(0xFF6F5C3B),
  border: const Color(0xFFD8C39A),
  success: const Color(0xFF476B44),
  warning: const Color(0xFFC79A34),
  danger: const Color(0xFF9C4034),
  radiusSmall: 2,
  radiusMedium: 6,
  radiusLarge: 10,
  displayFont: 'Cormorant',
  bodyFont: 'Literata',
  previewPalette: const [
    Color(0xFFF3E8D2),
    Color(0xFF22412E),
    Color(0xFFA5781F),
    Color(0xFFE7D7B6),
  ],
  backdrop: (tokens) => OuatBackdrop(tokens),
  emblem: (tokens) => OuatEmblem(tokens),
);
