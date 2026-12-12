import 'package:material_ui/material_ui.dart';

import '../controllers/app_controller.dart';
import '../idiomas/app_strings.dart';
import '../screens/categories_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/home_screen.dart';
import '../screens/settings_screen.dart';
import '../services/news_api_service.dart';
import '../theme/app_theme.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.controller, required this.service});

  final AppController controller;
  final NewsApiService service;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  void _selectTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) => _buildShell(context),
    );
  }

  Widget _buildShell(BuildContext context) {
    final strings = AppStrings(widget.controller.locale);
    final pages = [
      HomeScreen(
        controller: widget.controller,
        service: widget.service,
        onSelectTab: _selectTab,
      ),
      CategoriesScreen(controller: widget.controller),
      FavoritesScreen(controller: widget.controller),
      SettingsScreen(controller: widget.controller),
    ];

    final destinations = [
      NavigationDestination(
        icon: const Icon(Icons.home_outlined),
        selectedIcon: const Icon(Icons.home),
        label: strings.navHome,
      ),
      NavigationDestination(
        icon: const Icon(Icons.grid_view_outlined),
        selectedIcon: const Icon(Icons.grid_view_rounded),
        label: strings.navCategories,
      ),
      NavigationDestination(
        icon: const Icon(Icons.bookmark_outline),
        selectedIcon: const Icon(Icons.bookmark),
        label: strings.navFavorites,
      ),
      NavigationDestination(
        icon: const Icon(Icons.settings_outlined),
        selectedIcon: const Icon(Icons.settings),
        label: strings.navSettings,
      ),
    ];

    return OrientationBuilder(
      builder: (context, orientation) {
        final landscape = orientation == Orientation.landscape;
        return PopScope(
          canPop: _selectedIndex == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _selectTab(0);
          },
          child: Scaffold(
            body: Row(
              children: [
                if (landscape) ...[
                  NavigationRail(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: _selectTab,
                    backgroundColor: AppTheme.surface,
                    indicatorColor: AppTheme.primaryContainer,
                    labelType: NavigationRailLabelType.all,
                    scrollable: true,
                    destinations: destinations
                        .map(
                          (d) => NavigationRailDestination(
                            icon: d.icon,
                            selectedIcon: d.selectedIcon,
                            label: Text(d.label),
                          ),
                        )
                        .toList(growable: false),
                  ),
                  const VerticalDivider(
                    width: 1,
                    color: AppTheme.surfaceVariant,
                  ),
                ],
                Expanded(
                  key: const ValueKey('app-pages'),
                  child: IndexedStack(index: _selectedIndex, children: pages),
                ),
              ],
            ),
            bottomNavigationBar: landscape
                ? null
                : Container(
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: AppTheme.surfaceVariant,
                          width: 1,
                        ),
                      ),
                    ),
                    child: NavigationBar(
                      selectedIndex: _selectedIndex,
                      onDestinationSelected: _selectTab,
                      destinations: destinations,
                    ),
                  ),
          ),
        );
      },
    );
  }
}
