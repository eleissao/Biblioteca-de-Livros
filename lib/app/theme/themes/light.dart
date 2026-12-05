import 'package:material_ui/material_ui.dart';

import '../app_tokens.dart';

/// Claro tradicional: neutro, quente e legível.
final AppTokens lightTokens = AppTokens(
  id: 'light',
  name: 'Claro tradicional',
  description: 'Neutro e claro, feito para ler por muito tempo.',
  brightness: Brightness.light,
  background: const Color(0xFFF5F2EC),
  surface: const Color(0xFFFFFFFF),
  surfaceVariant: const Color(0xFFEAE5DB),
  primary: const Color(0xFF2F5D50),
  onPrimary: const Color(0xFFFFFFFF),
  secondary: const Color(0xFFB07D3B),
  onSecondary: const Color(0xFFFFFFFF),
  textPrimary: const Color(0xFF22201C),
  textSecondary: const Color(0xFF6B665D),
  border: const Color(0xFFDCD6CA),
  success: const Color(0xFF2E7D5B),
  warning: const Color(0xFFC4882A),
  danger: const Color(0xFFB3403A),
  radiusSmall: 8,
  radiusMedium: 14,
  radiusLarge: 20,
  displayFont: 'Literata',
  bodyFont: 'Inter',
  previewPalette: const [
    Color(0xFFF5F2EC),
    Color(0xFF2F5D50),
    Color(0xFFB07D3B),
    Color(0xFFEAE5DB),
  ],
);
