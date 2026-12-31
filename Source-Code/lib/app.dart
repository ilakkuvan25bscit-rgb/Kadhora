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
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late final AppState _appState;
  late final bool _ownsState;
  late bool _showingSplash;
  bool _wasAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _ownsState = widget.state == null;
    _appState = widget.state ?? AppState();
    _showingSplash = widget.showSplash;
    _wasAuthenticated = _appState.isAuthenticated;
    _appState.addListener(_onAppStateChanged);
  }

  void _onAppStateChanged() {
    final nowAuth = _appState.isAuthenticated;
    if (_wasAuthenticated && !nowAuth) {
      // Clear any pushed reader/quiz/collections routes on logout so no stale
      // screen remains above AuthScreen.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigatorKey.currentState?.popUntil((route) => route.isFirst);
      });
    }
    _wasAuthenticated = nowAuth;
  }

  @override
  void dispose() {
    _appState.removeListener(_onAppStateChanged);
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
            navigatorKey: _navigatorKey,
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
                        return PopScope(
                          canPop: _appState.selectedTabIndex == 0,
                          onPopInvokedWithResult: (didPop, _) {
                            if (!didPop && _appState.selectedTabIndex != 0) {
                              _appState.setSelectedTab(0);
                            }
                          },
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final useRail = constraints.maxWidth >= 840;
                              final primaryAccent = isDark
                                  ? KadhoraColors.marigoldGold
                                  : KadhoraColors.templeCrimson;
                              final muted = isDark
                                  ? KadhoraColors.darkMuted
                                  : KadhoraColors.mutedTaupe;
                              final surfaceBg = isDark
                                  ? KadhoraColors.darkSurface
                                  : KadhoraColors.cardWhite;

                              final activeBody = AnimatedSwitcher(
                                duration: const Duration(milliseconds: 240),
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                transitionBuilder: (child, animation) =>
                                    FadeTransition(
                                        opacity: animation, child: child),
                                child: screens[_appState.selectedTabIndex],
                              );

                              if (useRail) {
                                return Scaffold(
                                  body: Row(
                                    children: [
                                      NavigationRail(
                                        backgroundColor: surfaceBg,
                                        selectedIndex: _appState.selectedTabIndex,
                                        onDestinationSelected:
                                            _appState.setSelectedTab,
                                        labelType: NavigationRailLabelType.all,
                                        indicatorColor: isDark
                                            ? const Color(0xFF423124)
                                            : KadhoraColors.parchment,
                                        selectedIconTheme: IconThemeData(
                                          color: primaryAccent,
                                        ),
                                        unselectedIconTheme: IconThemeData(
                                          color: muted,
                                        ),
                                        selectedLabelTextStyle: TextStyle(
                                          color: primaryAccent,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 11.5,
                                        ),
                                        unselectedLabelTextStyle: TextStyle(
                                          color: muted,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 11.5,
                                        ),
                                        destinations: [
                                          NavigationRailDestination(
                                            icon: const Icon(Icons.home_outlined),
                                            selectedIcon:
                                                const Icon(Icons.home_rounded),
                                            label: Text(strings.navHome),
                                          ),
                                          NavigationRailDestination(
                                            icon: const Icon(
                                                Icons.auto_stories_outlined),
                                            selectedIcon: const Icon(
                                                Icons.auto_stories_rounded),
                                            label: Text(strings.navLibrary),
                                          ),
                                          NavigationRailDestination(
                                            icon: const Icon(
                                                Icons.bookmarks_outlined),
                                            selectedIcon: const Icon(
                                                Icons.bookmarks_rounded),
                                            label: Text(strings.navSaved),
                                          ),
                                          NavigationRailDestination(
                                            icon: const Icon(Icons.tune_outlined),
                                            selectedIcon:
                                                const Icon(Icons.tune_rounded),
                                            label: Text(strings.navSettings),
                                          ),
                                        ],
                                      ),
                                      VerticalDivider(
                                        width: 1,
                                        thickness: 1,
                                        color: borderColor,
                                      ),
                                      Expanded(child: activeBody),
                                    ],
                                  ),
                                );
                              }

                              return Scaffold(
                                body: activeBody,
                                bottomNavigationBar: Container(
                                  decoration: BoxDecoration(
                                    border:
                                        Border(top: BorderSide(color: borderColor)),
                                  ),
                                  child: NavigationBar(
                                    selectedIndex: _appState.selectedTabIndex,
                                    onDestinationSelected:
                                        _appState.setSelectedTab,
                                    destinations: [
                                      NavigationDestination(
                                        icon: const Icon(Icons.home_outlined),
                                        selectedIcon:
                                            const Icon(Icons.home_rounded),
                                        label: strings.navHome,
                                      ),
                                      NavigationDestination(
                                        icon: const Icon(
                                            Icons.auto_stories_outlined),
                                        selectedIcon: const Icon(
                                            Icons.auto_stories_rounded),
                                        label: strings.navLibrary,
                                      ),
                                      NavigationDestination(
                                        icon:
                                            const Icon(Icons.bookmarks_outlined),
                                        selectedIcon:
                                            const Icon(Icons.bookmarks_rounded),
                                        label: strings.navSaved,
                                      ),
                                      NavigationDestination(
                                        icon: const Icon(Icons.tune_outlined),
                                        selectedIcon:
                                            const Icon(Icons.tune_rounded),
                                        label: strings.navSettings,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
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
