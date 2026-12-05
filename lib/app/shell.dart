import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../shared/app_backdrop.dart';
import '../shared/page_kit.dart';
import 'theme/app_tokens.dart';
import 'ui_prefs.dart';

class _Destination {
  const _Destination(this.path, this.label, this.icon, this.selectedIcon);

  final String path;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

const _destinations = <_Destination>[
  _Destination('/', 'Início', Icons.home_outlined, Icons.home_rounded),
  _Destination(
    '/library',
    'Biblioteca',
    Icons.local_library_outlined,
    Icons.local_library_rounded,
  ),
  _Destination('/themes', 'Temas', Icons.palette_outlined, Icons.palette),
  _Destination(
    '/settings',
    'Ajustes',
    Icons.settings_outlined,
    Icons.settings_rounded,
  ),
];

void _selectTab(BuildContext context, int index) {
  final path = _destinations[index].path;
  context.go(path);
  // Guarda a aba para reabrir o aplicativo no mesmo lugar.
  UiPrefs.saveLastTab(path);
}

/// Estrutura responsiva: barra inferior em telas estreitas e trilho lateral em
/// telas largas. O conteúdo é o mesmo nos dois casos.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  int get _index {
    if (location.startsWith('/library')) {
      return 1;
    }
    if (location.startsWith('/themes')) {
      return 2;
    }
    if (location.startsWith('/settings')) {
      return 3;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return AppBackdrop(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 840;
          return Scaffold(
            backgroundColor: Colors.transparent,
            body: wide
                ? Row(
                    children: [
                      _Rail(selectedIndex: _index, tokens: tokens),
                      Container(width: 1, color: tokens.border),
                      Expanded(child: SafeArea(left: false, child: child)),
                    ],
                  )
                : SafeArea(bottom: false, child: child),
            bottomNavigationBar: wide
                ? null
                : _BottomBar(selectedIndex: _index, tokens: tokens),
          );
        },
      ),
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({required this.selectedIndex, required this.tokens});

  final int selectedIndex;
  final AppTokens tokens;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: tokens.surface.withValues(alpha: 0.92),
      child: NavigationRail(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) => _selectTab(context, index),
        labelType: NavigationRailLabelType.all,
        minWidth: 92,
        backgroundColor: Colors.transparent,
        groupAlignment: -0.55,
        leading: Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 22),
          child: Column(
            children: [
              const ThemeEmblem(size: 46),
              const SizedBox(height: 8),
              Text(
                'Livro',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontFamily: tokens.displayFont,
                  color: tokens.textPrimary,
                ),
              ),
            ],
          ),
        ),
        destinations: [
          for (final destination in _destinations)
            NavigationRailDestination(
              icon: Icon(destination.icon),
              selectedIcon: Icon(destination.selectedIcon),
              label: Text(destination.label),
            ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.selectedIndex, required this.tokens});

  final int selectedIndex;
  final AppTokens tokens;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.surface,
        border: Border(top: BorderSide(color: tokens.border)),
      ),
      child: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) => _selectTab(context, index),
        destinations: [
          for (final destination in _destinations)
            NavigationDestination(
              icon: Icon(destination.icon),
              selectedIcon: Icon(destination.selectedIcon),
              label: destination.label,
            ),
        ],
      ),
    );
  }
}
