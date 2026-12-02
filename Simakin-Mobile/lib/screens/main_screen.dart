import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_ui.dart';
import 'home_screen.dart';
import 'aktivitas_screen.dart';
import 'riwayat_screen.dart';
import 'chat_screen.dart';
import 'profil_screen.dart';

/// MainScreen — shell utama siswa dengan Bottom Nav Figma
/// (Home, Aktivitas, Chat [FAB], Riwayat, Profile).
/// IndexedStack menjaga state tiap tab.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  static const int tabHome = 0, tabRiwayat = 3;
  int _currentIndex = tabHome;

  void _goTab(int i) => setState(() => _currentIndex = i);

  List<Widget> get _screens => [
        HomeScreen(onNavigateTab: _goTab),
        AktivitasScreen(onNavigateTab: (i) => _goTab(i == 2 ? tabRiwayat : i)),
        const ChatScreen(),
        const RiwayatScreen(),
        const ProfilScreen(),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      extendBody: true,
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: SiswaBottomNav(currentIndex: _currentIndex, onTap: _goTab),
    );
  }
}
