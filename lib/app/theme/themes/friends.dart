import 'package:material_ui/material_ui.dart';

import '../app_tokens.dart';
import '../motifs.dart';

/// Friends: creme de cafeteria, laranja do sofá, amarelo da porta e azul
/// esverdeado, com formas arredondadas e motivos de xícara.
final AppTokens friendsTokens = AppTokens(
  id: 'friends',
  name: 'Friends',
  description: 'Aconchego de cafeteria, sofá laranja e tardes com amigos.',
  brightness: Brightness.light,
  background: const Color(0xFFFBF3E4),
  surface: const Color(0xFFFFFAF0),
  surfaceVariant: const Color(0xFFF2E3C8),
  primary: const Color(0xFFC65D33),
  onPrimary: const Color(0xFFFFFFFF),
  secondary: const Color(0xFF3F7C7A),
  onSecondary: const Color(0xFFFFFFFF),
  textPrimary: const Color(0xFF3A2E24),
  textSecondary: const Color(0xFF7C6B56),
  border: const Color(0xFFE5D3B5),
  success: const Color(0xFF4E8B5B),
  warning: const Color(0xFFD89B2B),
  danger: const Color(0xFFB3453B),
  radiusSmall: 12,
  radiusMedium: 20,
  radiusLarge: 28,
  displayFont: 'Nunito',
  bodyFont: 'Nunito',
  previewPalette: const [
    Color(0xFFFBF3E4),
    Color(0xFFC65D33),
    Color(0xFFE8B23A),
    Color(0xFF3F7C7A),
  ],
  backdrop: (tokens) => FriendsBackdrop(tokens),
  emblem: (tokens) => FriendsEmblem(tokens),
);
