import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainShell extends StatelessWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  static const _tabs = [
    (path: '/gallery', icon: Icons.photo_library_outlined, activeIcon: Icons.photo_library, label: 'Galería'),
    (path: '/albums', icon: Icons.photo_album_outlined, activeIcon: Icons.photo_album, label: 'Álbumes'),
    (path: '/search', icon: Icons.search_outlined, activeIcon: Icons.search, label: 'Buscar'),
    (path: '/settings', icon: Icons.settings_outlined, activeIcon: Icons.settings, label: 'Ajustes'),
  ];

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    for (int i = 0; i < _tabs.length; i++) {
      if (location.startsWith(_tabs[i].path)) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _currentIndex(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          context.go(_tabs[index].path);
        },
        destinations: _tabs
            .map(
              (tab) => NavigationDestination(
                icon: Icon(tab.icon),
                selectedIcon: Icon(tab.activeIcon),
                label: tab.label,
              ),
            )
            .toList(),
      ),
    );
  }
}

