import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/pengajuan_provider.dart';
import '../providers/profil_siswa_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_ui.dart';

/// ProfilScreen — Tab Profile (Figma "13 - Profil", node 458:43930).
///
/// Kartu identitas biru + grup menu (Data Diri, Data Orang Tua, Informasi PKL,
/// Pengaturan) + tombol Keluar Akun. Halaman detail (Figma 14/15/16/25) belum
/// dibuat, jadi baris menu menampilkan pesan "segera hadir".
class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  void _segeraHadir(BuildContext context, String fitur) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$fitur segera hadir.')));
  }

  Future<void> _konfirmasiKeluar(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.scrim,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
        title: Text('Keluar dari akun?', style: AppText.titleMd),
        content: Text(
          'Kamu perlu login lagi dengan NIS dan kata sandi untuk masuk ke SimakIn.',
          style: AppText.bodyMd.copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Batal', style: AppText.bodyMdSemibold.copyWith(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Keluar', style: AppText.bodyMdSemibold.copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    context.read<PengajuanProvider>().reset(); // agar data tidak bocor ke sesi berikutnya
    await context.read<AuthProvider>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final profilProv = context.watch<ProfilSiswaProvider>();
    final profil = profilProv.profil;
    final lokasi = profilProv.lokasiAktif;
    final nama = profil?.name ?? auth.currentUser?.name ?? 'Siswa';
    final nis = profil?.nis ?? '-';
    final kelas = profil?.kelas;
    final prodi = profil?.jurusan == null
        ? null
        : '${profil!.jurusan!.nama}${(profil.jurusan!.kode ?? '').isNotEmpty ? ' (${profil.jurusan!.kode})' : ''}';
    final aktifPkl = lokasi != null;
    final perusahaan = lokasi?['perusahaan'];
    final subPkl = perusahaan == null ? 'Belum ada penempatan PKL' : '$perusahaan, Pembimbing DU/DI';

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          const SimakinHeaderBar(showBell: false),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppSpace.s16, 0, AppSpace.s16, 112),
              children: [
                const SizedBox(height: AppSpace.s16),
                _KartuIdentitas(
                  nama: nama,
                  nisKelas: kelas == null || kelas.isEmpty ? 'NIS: $nis' : 'NIS: $nis • $kelas',
                  aktifPkl: aktifPkl,
                  prodi: prodi,
                ),
                const SizedBox(height: AppSpace.s12),
                _GrupMenu(
                  label: 'DATA DIRI',
                  icon: LucideIcons.userRound,
                  judul: 'Data Pribadi Siswa',
                  sub: 'NIK, NISN, TTL, Kontak & Alamat',
                  onTap: () => _segeraHadir(context, 'Detail data pribadi'),
                ),
                _GrupMenu(
                  label: 'DATA ORANG TUA',
                  icon: LucideIcons.usersRound,
                  judul: 'Data Orang Tua / Wali',
                  sub: 'Nama, nomor HP & alamat wali',
                  onTap: () => _segeraHadir(context, 'Detail data orang tua'),
                ),
                _GrupMenu(
                  label: 'INFORMASI PKL',
                  icon: LucideIcons.building2,
                  judul: 'Informasi PKL & Mitra Industri',
                  sub: subPkl,
                  onTap: () => _segeraHadir(context, 'Detail informasi PKL'),
                ),
                _GrupMenu(
                  label: 'PENGATURAN',
                  icon: LucideIcons.shieldUser,
                  bubbleAbu: true,
                  judul: 'Pengaturan Akun',
                  sub: 'Kata sandi & notifikasi',
                  onTap: () => _segeraHadir(context, 'Pengaturan akun'),
                ),
                const SizedBox(height: AppSpace.s20),
                _TombolKeluar(loading: auth.isLoading, onTap: () => _konfirmasiKeluar(context)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu identitas biru (Figma 458:44012).
class _KartuIdentitas extends StatelessWidget {
  final String nama;
  final String nisKelas;
  final bool aktifPkl;
  final String? prodi;
  const _KartuIdentitas({
    required this.nama,
    required this.nisKelas,
    required this.aktifPkl,
    required this.prodi,
  });

  @override
  Widget build(BuildContext context) {
    final putih = AppColors.textOnBrand;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.brandIdentity, AppColors.brand, AppColors.brandIdentityDeep],
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x52004AC6), offset: Offset(0, 12), blurRadius: 28, spreadRadius: -6),
        ],
      ),
      child: Stack(
        children: [
          Positioned(right: -40, bottom: -40, child: _Blob(size: 176, color: putih.withValues(alpha: 0.1))),
          Positioned(left: -24, top: -24, child: _Blob(size: 128, color: putih.withValues(alpha: 0.1))),
          // Dekorasi kartu identitas (Figma: ilustrasi id-card transparan di kanan atas).
          Positioned(
            right: 12,
            top: 24,
            child: Icon(LucideIcons.idCard, size: 84, color: putih.withValues(alpha: 0.12)),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpace.s16),
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: putih.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: putih.withValues(alpha: 0.6), width: 2),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1A000000),
                        offset: Offset(0, 4),
                        blurRadius: 6,
                        spreadRadius: -1,
                      ),
                    ],
                  ),
                  child: Icon(LucideIcons.userRound, size: 40, color: putih),
                ),
                const SizedBox(height: AppSpace.s8),
                Text(
                  nama,
                  textAlign: TextAlign.center,
                  style: AppText.headingSmBold.copyWith(color: putih),
                ),
                const SizedBox(height: AppSpace.s2),
                Text(nisKelas, style: AppText.bodyMd.copyWith(color: putih.withValues(alpha: 0.8))),
                const SizedBox(height: AppSpace.s10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
                  decoration: BoxDecoration(
                    color: putih.withValues(alpha: 0.15),
                    border: Border.all(color: putih.withValues(alpha: 0.2)),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: aktifPkl ? AppColors.successBorder : AppColors.warningStrongBorder,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: AppSpace.s6),
                      Text(
                        aktifPkl ? 'Status: Aktif PKL' : 'Status: Belum PKL',
                        style: AppText.labelLgMedium.copyWith(color: putih),
                      ),
                    ],
                  ),
                ),
                if (prodi != null) ...[
                  const SizedBox(height: AppSpace.s20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                    decoration: BoxDecoration(
                      color: putih.withValues(alpha: 0.1),
                      border: Border.all(color: putih.withValues(alpha: 0.15)),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Row(
                      children: [
                        Icon(LucideIcons.graduationCap, size: 18, color: putih),
                        const SizedBox(width: AppSpace.s8),
                        Expanded(
                          child: Text(
                            prodi!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.bodyMd.copyWith(color: putih.withValues(alpha: 0.95)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  final double size;
  final Color color;
  const _Blob({required this.size, required this.color});

  @override
  // Figma: lingkaran dekorasi diburamkan (blur 12–20).
  Widget build(BuildContext context) => ImageFiltered(
    imageFilter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );
}

/// Label grup + kartu menu (Figma 458:43934 dst).
class _GrupMenu extends StatelessWidget {
  final String label;
  final IconData icon;
  final String judul;
  final String sub;
  final bool bubbleAbu;
  final VoidCallback onTap;
  const _GrupMenu({
    required this.label,
    required this.icon,
    required this.judul,
    required this.sub,
    required this.onTap,
    this.bubbleAbu = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s4, AppSpace.s4, 10),
            child: Text(label, style: AppText.captionSemibold.copyWith(color: AppColors.textTertiary)),
          ),
          Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            shadowColor: const Color(0x0D000000),
            elevation: 1,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              child: Padding(
                padding: const EdgeInsets.all(AppSpace.s16),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: bubbleAbu ? AppColors.surfaceMuted : AppColors.brandSubtle,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      child: Icon(
                        icon,
                        size: 20,
                        color: bubbleAbu ? AppColors.textSecondary : AppColors.brand,
                      ),
                    ),
                    const SizedBox(width: AppSpace.s8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            judul,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.labelLgSemibold,
                          ),
                          Text(
                            sub,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.labelMd.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const Icon(LucideIcons.chevronRight, size: 16, color: AppColors.textSecondary),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tombol "Keluar Akun" (Figma 458:44008): latar red/100, teks red/700.
class _TombolKeluar extends StatelessWidget {
  final bool loading;
  final VoidCallback onTap;
  const _TombolKeluar({required this.loading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: const [
          BoxShadow(color: Color(0x1A000000), offset: Offset(0, 4), blurRadius: 6, spreadRadius: -1),
          BoxShadow(color: Color(0x1A000000), offset: Offset(0, 2), blurRadius: 4, spreadRadius: -2),
        ],
      ),
      child: Material(
        color: AppColors.dangerMuted,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          onTap: loading ? null : onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s16, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  loading ? 'Keluar...' : 'Keluar Akun',
                  style: AppText.bodyMdSemibold.copyWith(color: AppColors.error),
                ),
                const SizedBox(width: AppSpace.s8),
                loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.error),
                      )
                    : const Icon(LucideIcons.logOut, size: 20, color: AppColors.error),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
