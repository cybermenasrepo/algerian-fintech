import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/home/presentation/pages/simple_home_page.dart';
import '../features/send/presentation/pages/simple_send_page.dart';
import '../features/bills/presentation/pages/simple_bills_page.dart';
import '../features/history/presentation/pages/simple_history_page.dart';
import '../core/constants/rural_theme.dart';

final simpleRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    ShellRoute(
      builder: (context, state, child) => _SimpleShell(child: child),
      routes: [
        GoRoute(path: '/home',    builder: (_, __) => const SimpleHomePage()),
        GoRoute(path: '/bills',   builder: (_, __) => const SimpleBillsPage()),
        GoRoute(path: '/history', builder: (_, __) => const SimpleHistoryPage()),
      ],
    ),
    // Send is a full-screen flow — no bottom nav
    GoRoute(path: '/send', builder: (_, __) => const SimpleSendPage()),
  ],
);

/// 3-tab bottom nav — simplified from 5 tabs.
/// Rural research shows 3 options is the cognitive limit for
/// low-literacy users. Beyond 3, users cannot remember which tab does what.
class _SimpleShell extends StatelessWidget {
  const _SimpleShell({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final tabIndex = switch (location) {
      '/home'    => 0,
      '/bills'   => 1,
      '/history' => 2,
      _          => 0,
    };

    return Scaffold(
      backgroundColor: RC.bg,
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: RC.bg,
          border: Border(top: BorderSide(color: RC.border, width: 1)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 72,
            child: Row(
              children: [
                _Tab(
                  icon: Icons.home_rounded,
                  label: 'Accueil',
                  arabic: 'الرئيسية',
                  active: tabIndex == 0,
                  onTap: () => context.go('/home'),
                ),
                _Tab(
                  icon: Icons.receipt_long_rounded,
                  label: 'Payer',
                  arabic: 'دفع',
                  active: tabIndex == 1,
                  onTap: () => context.go('/bills'),
                ),
                _Tab(
                  icon: Icons.access_time_rounded,
                  label: 'Historique',
                  arabic: 'السجل',
                  active: tabIndex == 2,
                  onTap: () => context.go('/history'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.icon,
    required this.label,
    required this.arabic,
    required this.active,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final String arabic;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 48, height: 48,
              decoration: BoxDecoration(
                color: active ? RC.greenDim : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon,
                  color: active ? RC.green : RC.textSecond,
                  size: 26),
            ),
            const SizedBox(height: 2),
            Text(
              '$label · $arabic',
              style: TextStyle(
                fontSize: 10,
                color: active ? RC.green : RC.textSecond,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
