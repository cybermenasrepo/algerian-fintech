import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/auth/presentation/bloc/auth_state.dart';
import '../features/auth/presentation/pages/splash_page.dart';
import '../features/auth/presentation/pages/onboarding_page.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/otp_page.dart';
import '../features/wallet/presentation/pages/home_page.dart';
import '../features/wallet/presentation/cubit/wallet_cubit.dart';
import '../injection_container.dart' as di;

final GlobalKey<NavigatorState> _rootKey = GlobalKey<NavigatorState>();

GoRouter createRouter(AuthBloc authBloc) {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/splash',
    debugLogDiagnostics: true,
    refreshListenable: _AuthStateNotifier(authBloc),
    redirect: (context, state) {
      final authState = authBloc.state;
      final location = state.matchedLocation;

      final isOnSplash = location == '/splash';
      final isOnAuth = location.startsWith('/auth');

      if (authState is AuthInitial || authState is AuthLoading) {
        // Let splash handle the loading state
        return isOnSplash ? null : '/splash';
      }

      if (authState is AuthAuthenticated) {
        // Redirect away from auth screens
        if (isOnAuth || isOnSplash) return '/home';
        return null;
      }

      if (authState is AuthUnauthenticated || authState is AuthError) {
        // Redirect to onboarding if trying to access protected routes
        if (!isOnAuth && !isOnSplash) return '/auth/onboarding';
        return null;
      }

      return null;
    },
    routes: [
      // Splash
      GoRoute(
        path: '/splash',
        builder: (_, __) => const SplashPage(),
      ),

      // Auth flow
      GoRoute(
        path: '/auth/onboarding',
        builder: (_, __) => const OnboardingPage(),
      ),
      GoRoute(
        path: '/auth/login',
        builder: (_, __) => const LoginPage(),
      ),
      GoRoute(
        path: '/auth/otp',
        builder: (context, state) {
          final phone = state.extra as String? ?? '';
          return OtpPage(phone: phone);
        },
      ),

      // Main app — ShellRoute for bottom nav
      ShellRoute(
        builder: (context, state, child) => BlocProvider<WalletCubit>(
          create: (_) => di.sl<WalletCubit>(),
          child: MainScaffold(child: child),
        ),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (_, state) => _noTransition(
              state,
              child: const HomePage(),
            ),
          ),
          // Additional main routes will be added in subsequent phases:
          // /send, /qr, /bills, /history
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      backgroundColor: const Color(0xFF07101E),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '404',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            Text(
              state.error?.message ?? 'Page introuvable',
              style: const TextStyle(color: Color(0xFF7A8799)),
            ),
          ],
        ),
      ),
    ),
  );
}

CustomTransitionPage<void> _noTransition(
  GoRouterState state, {
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (_, __, ___, c) => c,
  );
}

// ── AuthStateNotifier — makes GoRouter react to BLoC state changes ────────────
class _AuthStateNotifier extends ChangeNotifier {
  _AuthStateNotifier(this._authBloc) {
    _subscription = _authBloc.stream.listen((_) => notifyListeners());
  }

  final AuthBloc _authBloc;
  late final dynamic _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

// ── MainScaffold — bottom navigation shell ────────────────────────────────────
class MainScaffold extends StatelessWidget {
  const MainScaffold({super.key, required this.child});
  final Widget child;

  static const _tabs = [
    _TabItem(path: '/home', icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Accueil'),
    _TabItem(path: '/send', icon: Icons.send_outlined, activeIcon: Icons.send_rounded, label: 'Envoyer'),
    _TabItem(path: '/qr', icon: Icons.qr_code_2, activeIcon: Icons.qr_code_2, label: 'QR Pay', isFeatured: true),
    _TabItem(path: '/bills', icon: Icons.grid_view_outlined, activeIcon: Icons.grid_view_rounded, label: 'Services'),
    _TabItem(path: '/history', icon: Icons.access_time_outlined, activeIcon: Icons.access_time_filled_rounded, label: 'Historique'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF07101E),
      body: child,
      bottomNavigationBar: _SelekBottomNav(tabs: _tabs),
    );
  }
}

class _TabItem {
  const _TabItem({
    required this.path,
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.isFeatured = false,
  });

  final String path;
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isFeatured;
}

class _SelekBottomNav extends StatelessWidget {
  const _SelekBottomNav({required this.tabs});
  final List<_TabItem> tabs;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF07101E),
        border: Border(
          top: BorderSide(color: Color(0x12FFFFFF), width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(
            children: tabs.map((tab) {
              final isActive = location.startsWith(tab.path);
              return Expanded(
                child: tab.isFeatured
                    ? _FeaturedTab(tab: tab, onTap: () => context.go(tab.path))
                    : _RegularTab(
                        tab: tab,
                        isActive: isActive,
                        onTap: () => context.go(tab.path),
                      ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _RegularTab extends StatelessWidget {
  const _RegularTab({
    required this.tab,
    required this.isActive,
    required this.onTap,
  });
  final _TabItem tab;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isActive ? tab.activeIcon : tab.icon,
            color: isActive ? const Color(0xFF00D97E) : const Color(0xFF28394D),
            size: 22,
          ),
          const SizedBox(height: 4),
          Text(
            tab.label,
            style: TextStyle(
              fontSize: 9,
              color: isActive ? const Color(0xFF00D97E) : const Color(0xFF7A8799),
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedTab extends StatelessWidget {
  const _FeaturedTab({required this.tab, required this.onTap});
  final _TabItem tab;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Transform.translate(
            offset: const Offset(0, -8),
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFF00D97E),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(tab.activeIcon, color: Colors.black, size: 24),
            ),
          ),
          const Text(
            'QR Pay',
            style: TextStyle(
              fontSize: 9,
              color: Color(0xFF00D97E),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
