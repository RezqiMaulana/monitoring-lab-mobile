import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/authentication/views/login_screen.dart';
import '../../features/dashboard/views/dashboard_screen.dart';
import '../../features/riwayat/views/history_screen.dart';
import '../../features/dashboard/views/main_screen.dart';
import '../../features/monitoring/views/monitoring_screen.dart';
import '../../features/profile/views/profile_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

// Import sementara auth provider langsung di sini untuk route redirection sederhana
final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    
    // ==========================================
    // ARSITEKTUR BOTTOM NAVIGATION BAR (ENTERPRISE)
    // ==========================================
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        // MainScreen akan membungkus semua halaman tab di bawah ini
        return MainScreen(navigationShell: navigationShell);
      },
      branches: [
        // Tab 0: Dashboard
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/dashboard',
              builder: (context, state) => const DashboardScreen(),
            ),
          ],
        ),
        // Tab 1: Monitor
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/monitor',
              builder: (context, state) => const MonitoringScreen(),
            ),
          ],
        ),
        // Tab 2: Riwayat
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/history',
              builder: (context, state) => const HistoryScreen(),
            ),
          ],
        ),
        // Tab 3: Profil
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);

// Widget Splash Screen yang cerdas
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthSession();
  }

  Future<void> _checkAuthSession() async {
    // Beri sedikit jeda agar animasi loading terlihat natural (1 detik)
    await Future.delayed(const Duration(seconds: 1));
    
    // Cek sesi Supabase saat ini
    final session = Supabase.instance.client.auth.currentSession;
    
    if (!mounted) return;

    if (session != null) {
      // Jika ada sesi, lempar ke Home
      context.go('/dashboard');
    } else {
      // Jika tidak ada sesi, tendang ke Login
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Memeriksa Sesi Login...', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}