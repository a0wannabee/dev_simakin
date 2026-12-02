import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/pengajuan_provider.dart';
import 'providers/presensi_provider.dart';
import 'providers/profil_siswa_provider.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

void main() async {
  // Wajib dipanggil sebelum menggunakan plugin (FlutterSecureStorage, dll)
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(
          create: (ctx) => ProfilSiswaProvider(ctx.read<AuthProvider>()),
          lazy: false,
        ),
        ChangeNotifierProvider(create: (_) => PengajuanProvider()),
        ChangeNotifierProvider(create: (_) => PresensiProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final profilProvider = Provider.of<ProfilSiswaProvider>(context, listen: false);
    final appRouter = AppRouter(authProvider, profilProvider).router;

    return MaterialApp.router(
      title: 'SimakIn — SMKN 1 Magelang',
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
      theme: AppTheme.light,
    );
  }
}