import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../providers/profil_siswa_provider.dart';
import '../screens/lengkapi_profil_screen.dart';
import '../screens/main_screen.dart';
import '../screens/login_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/pengajuan_screen.dart';

/// AppRouter — Konfigurasi routing GoRouter dengan route guard berbasis auth.
///
/// Route guard memantau [AuthProvider] via refreshListenable sehingga
/// navigasi terjadi otomatis tanpa manual push.
class AppRouter {
  final AuthProvider authProvider;
  final ProfilSiswaProvider profilProvider;

  AppRouter(this.authProvider, this.profilProvider);

  late final GoRouter router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: Listenable.merge([authProvider, profilProvider]),

    // ─── ROUTE GUARD ──────────────────────────────────────────────────────────
    redirect: (BuildContext context, GoRouterState state) {
      if (!authProvider.isInitialized) return '/splash';

      final bool isLoggedIn = authProvider.isAuthenticated;
      final String currentPath = state.matchedLocation;

      final bool isOnSplash = currentPath == '/splash';
      final bool isOnLogin = currentPath == '/login';

      if (!isLoggedIn && !isOnLogin) return '/login';
      if (!isLoggedIn) return null;

      // Siswa: tunggu status profil, lalu wajib lengkapi & konfirmasi profil
      // (API menolak pengajuan/presensi jika profil belum dikonfirmasi).
      final bool isOnProfil = currentPath == '/lengkapi-profil';
      if (profilProvider.sedangMemuat) return isOnSplash ? null : '/splash';
      if (profilProvider.perluKonfirmasi) return isOnProfil ? null : '/lengkapi-profil';
      if (isOnLogin || isOnSplash || isOnProfil) return '/home';

      return null;
    },

    // ─── ROUTES ───────────────────────────────────────────────────────────────
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const MainScreen(),
      ),
      GoRoute(
        path: '/lengkapi-profil',
        name: 'lengkapi-profil',
        builder: (context, state) => const LengkapiProfilScreen(),
      ),
      // API hanya menerima pengajuan ke perusahaan yang terdaftar
      // (perusahaan_id + gelombang_id), jadi form bebas diarahkan ke daftar perusahaan.
      GoRoute(
        path: '/pengajuan',
        name: 'pengajuan',
        redirect: (context, state) => '/pengajuan/status?tab=0',
      ),
      GoRoute(
        path: '/pengajuan/status',
        name: 'status-pengajuan',
        builder: (context, state) {
          // Dukung ?tab=0 (Daftar Perusahaan) atau ?tab=1 (Status Pengajuan)
          final tabParam = state.uri.queryParameters['tab'];
          final tabIndex = int.tryParse(tabParam ?? '') ?? 0;
          return StatusPengajuanScreen(initialTabIndex: tabIndex);
        },
      ),
    ],

    // ─── ERROR PAGE ────────────────────────────────────────────────────────────
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(LucideIcons.circleAlert, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Halaman tidak ditemukan',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(state.error.toString()),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/home'),
              child: const Text('Kembali ke Home'),
            ),
          ],
        ),
      ),
    ),
  );
}