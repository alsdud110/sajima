import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/tokens.dart';
import 'data/models.dart';
import 'features/detail/detail_screen.dart';
import 'features/favorites/favorites_screen.dart';
import 'features/home/home_screen.dart';
import 'features/map/map_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/search/search_screen.dart';
import 'features/settings/settings_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  // 첫 실행이면 온보딩부터
  redirect: (_, state) => !OnboardingGate.done && state.matchedLocation != '/onboarding' ? '/onboarding' : null,
  routes: [
    GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _Shell(shell: shell),
      branches: [
        StatefulShellBranch(routes: [GoRoute(path: '/', builder: (_, _) => const HomeScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/map', builder: (_, _) => const MapScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/favorites', builder: (_, _) => const FavoritesScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen())]),
      ],
    ),
    GoRoute(
      path: '/search',
      builder: (_, state) {
        final q = state.uri.queryParameters;
        return SearchScreen(
          initialQuery: q['q'],
          initialFreeOnly: q['free'] == '1',
          initialSort: SearchSort.values.where((s) => s.name == q['sort']).firstOrNull,
        );
      },
    ),
    GoRoute(
      path: '/category/:id',
      builder: (_, state) => SearchScreen(
        key: ValueKey('cat-${state.pathParameters['id']}'),
        initialCategory: state.pathParameters['id'],
      ),
    ),
    GoRoute(
      path: '/item/:id',
      builder: (_, state) => DetailScreen(
        id: state.pathParameters['id']!,
        preview: state.extra is RentalItem ? state.extra as RentalItem : null,
      ),
    ),
  ],
  errorBuilder: (_, _) => const HomeScreen(),
);

class SajimaApp extends StatelessWidget {
  const SajimaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '사지마',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      routerConfig: appRouter,
      locale: const Locale('ko', 'KR'),
      supportedLocales: const [Locale('ko', 'KR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}

class _Shell extends StatelessWidget {
  const _Shell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.line))),
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: '홈'),
            NavigationDestination(icon: Icon(Icons.map_outlined), selectedIcon: Icon(Icons.map_rounded), label: '지도'),
            NavigationDestination(
                icon: Icon(Icons.favorite_border_rounded), selectedIcon: Icon(Icons.favorite_rounded), label: '찜'),
            NavigationDestination(
                icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings_rounded), label: '설정'),
          ],
        ),
      ),
    );
  }
}
