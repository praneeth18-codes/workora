import 'package:material_ui/material_ui.dart';

import '../../state/workora_controller.dart';
import '../screens/home_screen.dart';
import '../screens/learn_screen.dart';
import '../screens/quiz_screen.dart';
import '../screens/reference_screen.dart';

/// Top-level responsive Material 3 navigation shell for Workora.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.controller});

  final WorkoraController controller;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const double _wideBreakpoint = 640;
  int _selectedIndex = 0;

  static const List<_NavDestination> _destinations = [
    _NavDestination(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      tooltip: 'Workora Home',
    ),
    _NavDestination(
      label: 'Learn',
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book,
      tooltip: 'Workora Learn',
    ),
    _NavDestination(
      label: 'Quiz',
      icon: Icons.quiz_outlined,
      selectedIcon: Icons.quiz,
      tooltip: 'Workora Quiz',
    ),
    _NavDestination(
      label: 'Reference',
      icon: Icons.library_books_outlined,
      selectedIcon: Icons.library_books,
      tooltip: 'Workora Reference',
    ),
  ];

  void _onSelect(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      HomeScreen(controller: widget.controller, onNavigateTab: _onSelect),
      LearnScreen(controller: widget.controller),
      QuizScreen(controller: widget.controller),
      ReferenceScreen(controller: widget.controller),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= _wideBreakpoint;
        final currentScreen = SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: screens[_selectedIndex],
            ),
          ),
        );

        if (isWide) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _onSelect,
                  labelType: NavigationRailLabelType.all,
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Icon(
                      Icons.work_outline,
                      color: Theme.of(context).colorScheme.primary,
                      semanticLabel: 'Workora',
                    ),
                  ),
                  destinations: [
                    for (final d in _destinations)
                      NavigationRailDestination(
                        icon: Icon(d.icon, semanticLabel: d.label),
                        selectedIcon: Icon(d.selectedIcon, semanticLabel: d.label),
                        label: Text(d.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: currentScreen),
              ],
            ),
          );
        }

        return Scaffold(
          body: currentScreen,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _onSelect,
            destinations: [
              for (final d in _destinations)
                NavigationDestination(
                  icon: Icon(d.icon, semanticLabel: d.label),
                  selectedIcon: Icon(d.selectedIcon, semanticLabel: d.label),
                  label: d.label,
                  tooltip: d.tooltip,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _NavDestination {
  const _NavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.tooltip,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String tooltip;
}
