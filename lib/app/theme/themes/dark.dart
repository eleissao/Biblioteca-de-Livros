import 'package:material_ui/material_ui.dart';

import '../app_tokens.dart';

/// Escuro tradicional: contraste alto, sem enfeites.
final AppTokens darkTokens = AppTokens(
  id: 'dark',
  name: 'Escuro tradicional',
  description: 'Fundo escuro e contraste alto para ambientes com pouca luz.',
  brightness: Brightness.dark,
  background: const Color(0xFF13151A),
  surface: const Color(0xFF1B1E25),
  surfaceVariant: const Color(0xFF262B34),
  primary: const Color(0xFF8EC1AE),
  onPrimary: const Color(0xFF10201A),
  secondary: const Color(0xFFD9B36B),
  onSecondary: const Color(0xFF2A1D06),
  textPrimary: const Color(0xFFECEEF1),
  textSecondary: const Color(0xFFA3ABB6),
  border: const Color(0xFF333A45),
  success: const Color(0xFF6FBF97),
  warning: const Color(0xFFE0B466),
  danger: const Color(0xFFE08A83),
  radiusSmall: 8,
  radiusMedium: 14,
  radiusLarge: 20,
  displayFont: 'Literata',
  bodyFont: 'Inter',
  previewPalette: const [
    Color(0xFF13151A),
    Color(0xFF8EC1AE),
    Color(0xFFD9B36B),
    Color(0xFF262B34),
  ],
);
