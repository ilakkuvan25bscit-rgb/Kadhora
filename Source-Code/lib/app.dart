import 'package:material_ui/material_ui.dart';

import 'core/app_constants.dart';
import 'providers/app_state.dart';
import 'routes/app_routes.dart';
import 'screens/home_screen.dart';
import 'screens/library_screen.dart';
import 'screens/saved_screen.dart';
import 'screens/settings_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/app_state_scope.dart';

class KadhoraApp extends StatefulWidget {
  const KadhoraApp({super.key, this.state});

  final AppState? state;

  @override
  State<KadhoraApp> createState() => _KadhoraAppState();
}

class _KadhoraAppState extends State<KadhoraApp> {
  late final AppState _appState;
  late final bool _ownsState;

  @override
  void initState() {
    super.initState();
    _ownsState = widget.state == null;
    _appState = widget.state ?? AppState();
  }

  @override
  void dispose() {
    if (_ownsState) {
      _appState.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: _appState,
      child: AnimatedBuilder(
        animation: _appState,
        builder: (context, _) {
          final strings = _appState.strings;
          const screens = <Widget>[
            HomeScreen(),
            LibraryScreen(),
            SavedScreen(),
            SettingsScreen(),
          ];

          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: _appState.themeMode,
            onGenerateRoute: AppRoutes.onGenerateRoute,
            home: Scaffold(
              body: IndexedStack(
                index: _appState.selectedTabIndex,
                children: screens,
              ),
              bottomNavigationBar: NavigationBar(
                selectedIndex: _appState.selectedTabIndex,
                onDestinationSelected: _appState.setSelectedTab,
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.home_outlined),
                    selectedIcon: const Icon(Icons.home),
                    label: strings.navHome,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.auto_stories_outlined),
                    selectedIcon: const Icon(Icons.auto_stories),
                    label: strings.navLibrary,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.bookmarks_outlined),
                    selectedIcon: const Icon(Icons.bookmarks),
                    label: strings.navSaved,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.tune_outlined),
                    selectedIcon: const Icon(Icons.tune),
                    label: strings.navSettings,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
