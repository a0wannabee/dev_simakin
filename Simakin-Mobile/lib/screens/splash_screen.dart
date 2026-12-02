import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_theme.dart';

/// SplashScreen — tampil saat app dibuka / sesudah login, ketika token dan
/// status profil siswa sedang dicek. GoRouter otomatis pindah ke /login,
/// /lengkapi-profil, atau /home setelah selesai.
///
/// Figma belum punya frame splash, jadi dipakai gaya brand yang sama dengan
/// Login: logo SimakIn di tengah, latar terang, indikator loading biru.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset('assets/figma/logo_mark_80.svg', width: 80, height: 80),
            const SizedBox(height: AppSpace.s12),
            Text('SimakIn', style: AppText.headingLgBold),
            const SizedBox(height: AppSpace.s2),
            Text(
              'SMK Negeri 1 Magelang',
              style: AppText.bodyCompactMedium.copyWith(color: AppColors.textTertiary),
            ),
            const SizedBox(height: AppSpace.s32),
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.brand),
            ),
          ],
        ),
      ),
    );
  }
}
