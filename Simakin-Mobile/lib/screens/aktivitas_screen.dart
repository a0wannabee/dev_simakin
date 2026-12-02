import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_theme.dart';
import '../widgets/figma_ui.dart';
import 'presensi_screen.dart';

/// AktivitasScreen — Tab Aktivitas (Figma "06 - Aktivitas", node 458:42596).
///
/// - Kartu sapaan: chip tanggal hari ini + "Aktivitas Hari Ini"
/// - Kartu Presensi Harian dengan tombol "Isi Presensi Sekarang"
/// - Kartu Jurnal Kegiatan dengan tombol "Tulis Jurnal Hari Ini" (API jurnal belum ada)
/// - Akses Cepat Riwayat: Riwayat Presensi & Riwayat Jurnal → tab Riwayat
class AktivitasScreen extends StatelessWidget {
  /// Pindah tab dari dalam AktivitasScreen (2 = Riwayat, dipetakan di MainScreen).
  final void Function(int tabIndex)? onNavigateTab;

  const AktivitasScreen({super.key, this.onNavigateTab});

  static String _tanggalHariIni() {
    const hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    const bulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'];
    final n = DateTime.now();
    return '${hari[n.weekday - 1]}, ${n.day} ${bulan[n.month - 1]} ${n.year}';
  }

  static const _cardShadow = [BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 2)];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          const SimakinHeaderBar(showBell: false),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppSpace.s16, AppSpace.s16, AppSpace.s16, 112),
              children: [
                _buildSapaan(),
                const SizedBox(height: AppSpace.s16),
                _buildKartuAksi(
                  icon: LucideIcons.clock,
                  bubbleSolid: true,
                  judul: 'Presensi Harian',
                  deskripsi: 'Catat kehadiran harian PKL dengan verifikasi radius GPS dan kamera selfie secara akurat.',
                  tombol: _TombolBesar(
                    label: 'Isi Presensi Sekarang',
                    icon: LucideIcons.shieldCheck,
                    outline: false,
                    onTap: () =>
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PresensiScreen())),
                  ),
                ),
                const SizedBox(height: AppSpace.s16),
                _buildKartuAksi(
                  icon: LucideIcons.fileText,
                  bubbleSolid: false,
                  judul: 'Jurnal Kegiatan',
                  deskripsi: 'Laporkan rincian pekerjaan dan tugas kejuruan kegiatan harian PKL industri.',
                  tombol: _TombolBesar(
                    label: 'Tulis Jurnal Hari Ini',
                    icon: LucideIcons.pencil,
                    outline: true,
                    onTap: () => ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(content: Text('Fitur Jurnal Kegiatan segera hadir.'))),
                  ),
                ),
                const SizedBox(height: AppSpace.s20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                  child: Text(
                    'Akses Cepat Riwayat',
                    style: AppText.labelMdSemibold.copyWith(color: AppColors.textStrong),
                  ),
                ),
                const SizedBox(height: AppSpace.s8),
                Row(
                  children: [
                    Expanded(
                      child: _AksesCepat(
                        icon: LucideIcons.history,
                        iconSize: 14,
                        judul: 'Riwayat Presensi',
                        sub: 'Daftar presensi',
                        onTap: () => onNavigateTab?.call(2),
                      ),
                    ),
                    const SizedBox(width: AppSpace.s10),
                    Expanded(
                      child: _AksesCepat(
                        icon: LucideIcons.folderOpen,
                        iconSize: 16,
                        judul: 'Riwayat Jurnal',
                        sub: 'Semua logbook PKL',
                        onTap: () => onNavigateTab?.call(2),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSapaan() {
    return Container(
      padding: const EdgeInsets.all(AppSpace.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.borderSubtle),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: const [BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 1)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s10, vertical: AppSpace.s4),
            decoration: BoxDecoration(
              color: AppColors.brandSubtle,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(LucideIcons.calendarDays, size: 16, color: AppColors.brandHover),
                const SizedBox(width: AppSpace.s6),
                Text(_tanggalHariIni(), style: AppText.captionSemibold.copyWith(color: AppColors.brandHover)),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.s10),
          Text('Aktivitas Hari Ini', style: AppText.titleMdBold),
          const SizedBox(height: AppSpace.s6),
          Text(
            'Yuk catat kehadiran dan laporan kegiatan PKL-mu tepat waktu!',
            style: AppText.bodySm.copyWith(color: AppColors.textTertiary),
          ),
        ],
      ),
    );
  }

  Widget _buildKartuAksi({
    required IconData icon,
    required bool bubbleSolid,
    required String judul,
    required String deskripsi,
    required Widget tombol,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.borderSubtle),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: _cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: bubbleSolid ? AppColors.brand : AppColors.brandSubtle,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Icon(icon, size: 24, color: bubbleSolid ? AppColors.textOnBrand : AppColors.brand),
              ),
              const SizedBox(width: AppSpace.s12),
              Expanded(child: Text(judul, style: AppText.titleMdBold.copyWith(letterSpacing: -0.32))),
            ],
          ),
          const SizedBox(height: 14),
          Text(deskripsi, style: AppText.bodySm),
          const SizedBox(height: 14),
          tombol,
        ],
      ),
    );
  }
}

/// Siswa/Button Large: solid biru atau garis biru (Figma).
class _TombolBesar extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool outline;
  final VoidCallback onTap;
  const _TombolBesar({required this.label, required this.icon, required this.outline, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg = outline ? AppColors.brand : AppColors.textOnBrand;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: const [
          BoxShadow(color: Color(0x1A000000), offset: Offset(0, 4), blurRadius: 6, spreadRadius: -1),
          BoxShadow(color: Color(0x1A000000), offset: Offset(0, 2), blurRadius: 4, spreadRadius: -2),
        ],
      ),
      child: Material(
        color: outline ? AppColors.brandSubtle : AppColors.brand,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: outline ? const BorderSide(color: AppColors.brand) : BorderSide.none,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s16, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label, style: AppText.bodyMdSemibold.copyWith(color: fg)),
                const SizedBox(width: AppSpace.s8),
                Icon(icon, size: 20, color: fg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AksesCepat extends StatelessWidget {
  final IconData icon;
  final double iconSize;
  final String judul;
  final String sub;
  final VoidCallback onTap;
  const _AksesCepat({
    required this.icon,
    required this.iconSize,
    required this.judul,
    required this.sub,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: AppColors.border.withValues(alpha: 0.8)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.s12),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.brandSubtle,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, size: iconSize, color: AppColors.brand),
              ),
              const SizedBox(width: AppSpace.s10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      judul,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.labelMdSemibold.copyWith(color: AppColors.textSlate800),
                    ),
                    Text(
                      sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.labelSmBold.copyWith(
                        fontWeight: FontWeight.w400,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
