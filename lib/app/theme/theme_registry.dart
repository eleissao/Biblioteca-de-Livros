import 'app_tokens.dart';
import 'themes/dark.dart';
import 'themes/friends.dart';
import 'themes/greys.dart';
import 'themes/light.dart';
import 'themes/ouat.dart';

/// Registro central dos temas.
///
/// Para adicionar um tema futuro, crie a definição em `theme/themes/`, importe
/// aqui e inclua na lista. Nenhuma tela precisa mudar.
final List<AppTokens> appThemes = <AppTokens>[
  lightTokens,
  darkTokens,
  friendsTokens,
  greysTokens,
  ouatTokens,
];

AppTokens resolveTheme(String? id) {
  for (final theme in appThemes) {
    if (theme.id == id) {
      return theme;
    }
  }
  return lightTokens;
}
