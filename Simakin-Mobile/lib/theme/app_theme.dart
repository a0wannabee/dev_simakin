import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// AppColors — design token warna SimakIn.
///
/// Nilai diambil dari Figma "SMKN-1MGL" → MOBILE — SISWA (variables).
/// Nama lama (primary, textPrimary, dst.) tetap ada supaya layar lama ikut
/// berubah otomatis ke palet Figma (Tailwind slate/blue).
class AppColors {
  AppColors._();

  // ─── Brand (bg/brand, blue/*) ───────────────────────────────────────────────
  static const Color brand = Color(0xFF2563EB); // bg/brand, icon/brand, text/brand
  static const Color brandHover = Color(0xFF1D4ED8); // blue/700
  static const Color brandDeep = Color(0xFF1E3A8A); // blue/900
  static const Color brandSubtle = Color(0xFFEFF6FF); // bg/brand-subtle, blue/50
  static const Color brandMuted = Color(0xFFDBEAFE); // bg/brand-muted, blue/100
  static const Color brandBorder = Color(0xFFBFDBFE); // blue/200, text/on-inverse-muted
  static const Color brandIdentity = Color(0xFF004AC6); // gradien kartu profil (awal)
  static const Color brandIdentityDeep = Color(0xFF003EA8); // gradien kartu profil (akhir)
  static const Color brandInk = Color(0xFF172554); // blue/950 (teks banner konfirmasi)
  static const Color dangerSolid = Color(0xFFDC2626); // red/600 (tombol destruktif)
  static const Color scrim = Color(0x800F1729); // overlay bottom sheet / dialog

  // ─── Background (bg/*) ──────────────────────────────────────────────────────
  static const Color canvas = Color(0xFFF8FAFC); // bg/canvas
  static const Color surface = Color(0xFFFFFFFF); // bg/surface
  static const Color surfaceSubtle = Color(0xFFF1F5F9); // slate/100
  static const Color surfaceMuted = Color(0xFFE2E8F0); // bg/surface-muted
  static const Color overlay = Color(0xFF0F172A); // bg/overlay

  // ─── Text (text/*) ──────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF0F172A); // text/primary
  static const Color textStrong = Color(0xFF334155); // slate/700 (deskripsi login)
  static const Color textSlate950 = Color(0xFF020617); // slate/950
  static const Color textSlate800 = Color(0xFF1E293B); // slate/800 (judul field presensi)
  static const Color textSecondary = Color(0xFF475569); // text/secondary
  static const Color neutral600 = Color(0xFF525252); // neutral/600 (nav Riwayat/Profile)
  static const Color textTertiary = Color(0xFF64748B); // text/tertiary
  static const Color textPlaceholder = Color(0xFF94A3B8); // text/placeholder
  static const Color textOnBrand = Color(0xFFFFFFFF); // text/on-brand

  // ─── Border (border/*) ──────────────────────────────────────────────────────
  static const Color border = Color(0xFFE2E8F0); // border/default
  static const Color borderSubtle = Color(0xFFF1F5F9); // border/subtle
  static const Color borderStrong = Color(0xFFCBD5E1); // border/strong
  static const Color divider = Color(0xFFF1F5F9); // border/subtle

  // ─── Icon (icon/*) ──────────────────────────────────────────────────────────
  static const Color iconDefault = Color(0xFF475569);
  static const Color iconMuted = Color(0xFF94A3B8);

  // ─── Status (status/*) ──────────────────────────────────────────────────────
  static const Color success = Color(0xFF047857); // status/success/fg
  static const Color successLight = Color(0xFFECFDF5); // status/success/bg
  static const Color successBorder = Color(0xFFA7F3D0); // status/success/border
  static const Color successMuted = Color(0xFFD1FAE5); // emerald/100
  static const Color successSolid = Color(0xFF10B981); // emerald/500
  static const Color warning = Color(0xFFA16207); // yellow/700
  static const Color warningLight = Color(0xFFFEF9C3); // yellow/100
  static const Color warningStrongBorder = Color(0xFFFDE047); // yellow/300 (chip menunggu)
  static const Color warningBorder = Color(0xFFFEF08A); // status/warning/border
  static const Color error = Color(0xFFB91C1C); // status/danger/fg
  static const Color errorLight = Color(0xFFFEF2F2); // red/50
  static const Color dangerMuted = Color(0xFFFEE2E2); // red/100 (chip Sakit)
  static const Color errorBorder = Color(0xFFFECACA); // red/200
  static const Color neutralFg = Color(0xFF475569); // status/neutral/fg
  static const Color neutralBg = Color(0xFFF1F5F9); // status/neutral/bg
  static const Color accent = Color(0xFFFACC15); // bg/accent
  static const Color accentSubtle = Color(0xFFFEFCE8); // bg/accent-subtle
  static const Color accentIcon = Color(0xFFEAB308); // icon/accent

  // ─── Alias lama (dipakai layar existing) ────────────────────────────────────
  static const Color primary = brand;
  static const Color primaryDark = brandDeep;
  static const Color primaryLight = brandSubtle;
  static const Color background = canvas;
  static const Color surfaceVariant = surfaceSubtle;
  static const Color info = brand;
  static const Color infoLight = brandSubtle;
  static const Color menuBlue = brandSubtle;
  static const Color menuYellow = accentSubtle;
  static const Color menuGreen = successLight;
  static const Color menuGray = surfaceSubtle;
}

/// Radius (radius/*)
class AppRadius {
  AppRadius._();
  static const double md = 8;
  static const double lg = 12;
  static const double xl = 16;
  static const double xxl = 24; // radius/2xl
  static const double full = 999;
}

/// Spacing (space/*) — grid 4/8
class AppSpace {
  AppSpace._();
  static const double s2 = 2, s4 = 4, s6 = 6, s8 = 8, s10 = 10, s12 = 12;
  static const double s16 = 16, s20 = 20, s24 = 24, s32 = 32, s64 = 64;
}

/// Shadow/XS dari Figma: #0F172A0D, offset (0,1), blur 2
class AppShadow {
  AppShadow._();
  static const List<BoxShadow> xs = [
    BoxShadow(color: Color(0x0D0F172A), offset: Offset(0, 1), blurRadius: 2),
  ];
}

/// Tipografi Poppins sesuai text style Figma.
class AppText {
  AppText._();

  static TextStyle _p(double size, FontWeight w, double lh, [Color c = AppColors.textPrimary]) =>
      GoogleFonts.poppins(fontSize: size, fontWeight: w, height: lh / size, color: c);

  static TextStyle get headingLgBold =>
      _p(30, FontWeight.w700, 38, AppColors.brand).copyWith(letterSpacing: -0.6); // Heading/LG/Bold
  static TextStyle get headingSmBold =>
      _p(20, FontWeight.w700, 30).copyWith(letterSpacing: -0.4); // Heading/SM/Bold
  static TextStyle get headingMdBold =>
      _p(24, FontWeight.w700, 32).copyWith(letterSpacing: -0.48); // Heading/MD/Bold
  static TextStyle get headingSmSemibold =>
      _p(20, FontWeight.w600, 30).copyWith(letterSpacing: -0.4); // Heading/SM/Semibold
  static TextStyle get bodyMdMedium => _p(14, FontWeight.w500, 20); // Body/MD/Medium
  static TextStyle get bodyCompact =>
      _p(13, FontWeight.w400, 20, AppColors.textTertiary); // Body/Compact/Regular
  static TextStyle get bodySmMedium => _p(12, FontWeight.w500, 18); // Body/SM/Medium
  static TextStyle get labelSmBold => _p(10, FontWeight.w700, 14); // Label/SM/Bold
  static TextStyle get labelLgMedium => _p(14, FontWeight.w500, 20); // Label/LG/Medium
  static TextStyle get titleLg => _p(18, FontWeight.w600, 26); // Title/LG/Semibold
  static TextStyle get titleMdBold => _p(16, FontWeight.w700, 24); // Title/MD/Bold
  static TextStyle get titleMd => _p(16, FontWeight.w600, 24); // Title/MD/Semibold
  static TextStyle get bodyLg => _p(16, FontWeight.w400, 24); // Body/LG/Regular
  static TextStyle get bodyMd => _p(14, FontWeight.w400, 20); // Body/MD/Regular
  static TextStyle get bodyMdSemibold => _p(14, FontWeight.w600, 20); // Body/MD/Semibold
  static TextStyle get bodyCompactMedium => _p(13, FontWeight.w500, 20); // Body/Compact/Medium
  static TextStyle get bodyCompactSemibold => _p(13, FontWeight.w600, 20);
  static TextStyle get bodySm => _p(12, FontWeight.w400, 18, AppColors.textSecondary); // Body/SM/Regular
  static TextStyle get bodySmSemibold => _p(12, FontWeight.w600, 18);
  static TextStyle get labelMd => _p(12, FontWeight.w400, 16, AppColors.textSecondary); // Label/MD/Regular
  static TextStyle get labelMdMedium => _p(12, FontWeight.w500, 16);
  static TextStyle get labelMdSemibold => _p(12, FontWeight.w600, 16);
  static TextStyle get labelLgSemibold => _p(14, FontWeight.w600, 20);
  static TextStyle get caption => _p(11, FontWeight.w400, 14, AppColors.textTertiary); // Caption/Regular
  static TextStyle get captionMedium => _p(11, FontWeight.w500, 14);
  static TextStyle get captionSemibold => _p(11, FontWeight.w600, 14);
  static TextStyle get captionBold => _p(11, FontWeight.w700, 14);
}

/// ThemeData global aplikasi (dipakai di main.dart).
class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.brand,
        primary: AppColors.brand,
        surface: AppColors.surface,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: AppColors.canvas,
    );
    return base.copyWith(
      textTheme: GoogleFonts.poppinsTextTheme(base.textTheme)
          .apply(bodyColor: AppColors.textPrimary, displayColor: AppColors.textPrimary),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: AppText.titleLg,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.borderSubtle, thickness: 1),
      // Input: editable = putih + border/strong 1px, radius 12, tinggi 48
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: GoogleFonts.poppins(fontSize: 13, color: AppColors.textPlaceholder),
        labelStyle: GoogleFonts.poppins(fontSize: 13, color: AppColors.textTertiary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: AppColors.borderStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: AppColors.borderStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: AppColors.brand, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
      // Button Large: tinggi 48, radius 12, brand
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brand,
          foregroundColor: AppColors.textOnBrand,
          minimumSize: const Size.fromHeight(48),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
          textStyle: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.brand,
          minimumSize: const Size.fromHeight(48),
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
          textStyle: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        contentTextStyle: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      ),
    );
  }
}
