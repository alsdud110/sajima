import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/tokens.dart';
import 'core/ui/bottom_banner.dart';
import 'core/ui/motion.dart';
import 'core/ui/splash.dart';
import 'data/models.dart';
import 'features/detail/detail_screen.dart';
import 'features/favorites/favorites_screen.dart';
import 'features/home/home_screen.dart';
import 'features/map/map_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/search/search_screen.dart';
import 'features/settings/settings_screen.dart';

// go_router가 MaterialApp을 감지하지 못하면 전환 없는 페이지를 쓴다(iOS 스와이프 뒤로 가기도 사라짐).
// 쌓이는 화면은 MaterialPage로 못 박는다.
Page<void> _page(GoRouterState s, Widget child) => MaterialPage<void>(key: s.pageKey, child: child);

final appRouter = GoRouter(
  initialLocation: '/',
  // 첫 실행이면 온보딩부터
  redirect: (_, state) => !OnboardingGate.done && state.matchedLocation != '/onboarding' ? '/onboarding' : null,
  routes: [
    GoRoute(path: '/onboarding', pageBuilder: (_, s) => _page(s, const OnboardingScreen())),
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
      pageBuilder: (_, state) {
        final q = state.uri.queryParameters;
        return _page(
          state,
          SearchScreen(
            initialQuery: q['q'],
            initialFreeOnly: q['free'] == '1',
            initialSort: SearchSort.values.where((s) => s.name == q['sort']).firstOrNull,
          ),
        );
      },
    ),
    GoRoute(
      path: '/category/:id',
      pageBuilder: (_, state) => _page(
        state,
        SearchScreen(
          key: ValueKey('cat-${state.pathParameters['id']}'),
          initialCategory: state.pathParameters['id'],
        ),
      ),
    ),
    GoRoute(
      path: '/item/:id',
      pageBuilder: (_, state) => _page(
        state,
        DetailScreen(
          id: state.pathParameters['id']!,
          preview: state.extra is RentalItem ? state.extra as RentalItem : null,
        ),
      ),
    ),
  ],
  errorBuilder: (_, _) => const HomeScreen(),
);

/// 끝까지 스크롤했을 때 안드로이드 늘어남(stretch)과 iOS 튕김을 모두 끈다.
class _NoStretch extends MaterialScrollBehavior {
  const _NoStretch();

  @override
  Widget buildOverscrollIndicator(BuildContext context, Widget child, ScrollableDetails details) => child;

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) => const ClampingScrollPhysics();
}

class SajimaApp extends StatelessWidget {
  const SajimaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '사지마',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      scrollBehavior: const _NoStretch(),
      routerConfig: appRouter,
      locale: const Locale('ko', 'KR'),
      supportedLocales: const [Locale('ko', 'KR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => SplashGate(child: child ?? const SizedBox.shrink()),
    );
  }
}

const _tabs = [
  (Icons.home_outlined, Icons.home_rounded, '홈'),
  (Icons.map_outlined, Icons.map_rounded, '지도'),
  (Icons.favorite_border_rounded, Icons.favorite_rounded, '찜'),
  (Icons.settings_outlined, Icons.settings_rounded, '설정'),
];

class _Shell extends StatelessWidget {
  const _Shell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BannerInset(child: shell),
      // 네 탭이 배너 하나를 같이 쓴다
      bottomNavigationBar: Column(mainAxisSize: MainAxisSize.min, children: [
        const BottomBanner(),
        DecoratedBox(
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.line))),
          child: NavigationBar(
            selectedIndex: shell.currentIndex,
            onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
            destinations: [
              for (final (i, (off, on, label)) in _tabs.indexed)
                NavigationDestination(
                  // icon·selectedIcon 둘 다 SpringPop이라 상태가 이어져, 선택되는 순간 튀어 오른다
                  icon: SpringPop(active: false, child: Icon(off)),
                  selectedIcon: SpringPop(active: shell.currentIndex == i, child: Icon(on)),
                  label: label,
                ),
            ],
          ),
        ),
      ]),
    );
  }
}
