import 'package:material_ui/material_ui.dart';

import 'core/app_constants.dart';
import 'providers/app_state.dart';
import 'routes/app_routes.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'screens/library_screen.dart';
import 'screens/saved_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/app_state_scope.dart';

class KadhoraApp extends StatefulWidget {
  const KadhoraApp({
    super.key,
    this.state,
    this.showSplash = true,
    this.requireAuth = true,
  });

  final AppState? state;
  final bool showSplash;
  final bool requireAuth;

  @override
  State<KadhoraApp> createState() => _KadhoraAppState();
}

class _KadhoraAppState extends State<KadhoraApp> {
  late final AppState _appState;
  late final bool _ownsState;
  late bool _showingSplash;

  @override
  void initState() {
    super.initState();
    _ownsState = widget.state == null;
    _appState = widget.state ?? AppState();
    _showingSplash = widget.showSplash;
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
            HomeScreen(key: ValueKey('tab_home')),
            LibraryScreen(key: ValueKey('tab_library')),
            SavedScreen(key: ValueKey('tab_saved')),
            SettingsScreen(key: ValueKey('tab_settings')),
          ];

          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: _appState.themeMode,
            onGenerateRoute: AppRoutes.onGenerateRoute,
            home: AnimatedSwitcher(
              duration: const Duration(milliseconds: 420),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) =>
                  FadeTransition(opacity: animation, child: child),
              child: _showingSplash
                  ? SplashScreen(
                      key: const ValueKey('splash'),
                      onFinished: () => setState(() => _showingSplash = false),
                    )
                  : (widget.requireAuth && !_appState.isAuthenticated)
                      ? const AuthScreen(key: ValueKey('auth'))
                      : Builder(
                      key: const ValueKey('shell'),
                      builder: (context) {
                        final isDark =
                            Theme.of(context).brightness == Brightness.dark;
                        final borderColor = isDark
                            ? KadhoraColors.darkBorder
                            : KadhoraColors.borderParchment;
                        return Scaffold(
                          body: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 240),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            transitionBuilder: (child, animation) =>
                                FadeTransition(opacity: animation, child: child),
                            child: screens[_appState.selectedTabIndex],
                          ),
                          bottomNavigationBar: Container(
                            decoration: BoxDecoration(
                              border: Border(top: BorderSide(color: borderColor)),
                            ),
                            child: NavigationBar(
                              selectedIndex: _appState.selectedTabIndex,
                              onDestinationSelected: _appState.setSelectedTab,
                              destinations: [
                                NavigationDestination(
                                  icon: const Icon(Icons.home_outlined),
                                  selectedIcon: const Icon(Icons.home_rounded),
                                  label: strings.navHome,
                                ),
                                NavigationDestination(
                                  icon: const Icon(Icons.auto_stories_outlined),
                                  selectedIcon:
                                      const Icon(Icons.auto_stories_rounded),
                                  label: strings.navLibrary,
                                ),
                                NavigationDestination(
                                  icon: const Icon(Icons.bookmarks_outlined),
                                  selectedIcon:
                                      const Icon(Icons.bookmarks_rounded),
                                  label: strings.navSaved,
                                ),
                                NavigationDestination(
                                  icon: const Icon(Icons.tune_outlined),
                                  selectedIcon: const Icon(Icons.tune_rounded),
                                  label: strings.navSettings,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          );
        },
      ),
    );
  }
}
