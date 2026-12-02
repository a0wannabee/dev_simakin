import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../models/presensi_model.dart';
import '../providers/profil_siswa_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_ui.dart';

/// DetailPresensiScreen — Figma 10A Hadir, 10B Izin, 10C Sakit, 10D Libur.
///
/// Kartu ringkasan (status, tanggal, shift, instansi, jam terkirim) lalu
/// bukti sesuai status: foto selfie (hadir), surat (izin/sakit), lokasi (libur).
class DetailPresensiScreen extends StatelessWidget {
  final PresensiModel presensi;
  const DetailPresensiScreen({super.key, required this.presensi});

  static const _bulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'];
  static const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];

  String get _tanggal {
    final d = DateTime.tryParse(presensi.tanggal);
    if (d == null) return presensi.tanggal;
    return '${_hari[d.weekday - 1]}, ${d.day} ${_bulan[d.month - 1]} ${d.year}';
  }

  /// URL berkas dari API bisa relatif (/storage/...) → gabungkan dengan host API.
  static String? _urlBerkas(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http')) return path;
    final host = AppConfig.baseUrl.replaceFirst(RegExp(r'/api/?$'), '');
    return path.startsWith('/') ? '$host$path' : '$host/$path';
  }

  @override
  Widget build(BuildContext context) {
    final instansi = context.watch<ProfilSiswaProvider>().lokasiAktif?['perusahaan'] ?? '-';
    final s = presensi.statusKehadiran;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: const PageAppBar(title: 'Detail Presensi'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.s16, AppSpace.s16, AppSpace.s16, AppSpace.s32),
        children: [
          _buildRingkasan(instansi),
          const SizedBox(height: AppSpace.s16),
          if (s == 'hadir') _buildFoto(),
          if (s == 'izin' || s == 'sakit') _buildSurat(context),
          if (s == 'libur') _buildLokasi(),
          if ((presensi.keterangan ?? '').isNotEmpty) ...[
            const SizedBox(height: AppSpace.s16),
            _Kartu(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s == 'sakit' ? 'Keluhan Sakit / Diagnosis' : 'Keterangan',
                    style: AppText.bodyMdSemibold.copyWith(color: AppColors.textSlate800),
                  ),
                  const SizedBox(height: AppSpace.s8),
                  Text(presensi.keterangan!, style: AppText.bodyMd.copyWith(color: AppColors.textStrong)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRingkasan(String instansi) {
    final s = presensi.statusKehadiran;
    final (Color bg, Color border, Color fg, String label) = switch (s) {
      'hadir' => (AppColors.successLight, AppColors.successBorder, AppColors.success, 'Hadir'),
      'izin' => (AppColors.warningLight, AppColors.warningStrongBorder, AppColors.warning, 'Izin'),
      'sakit' => (AppColors.dangerMuted, AppColors.dangerMuted, AppColors.error, 'Sakit'),
      _ => (AppColors.border, AppColors.border, AppColors.textSecondary, 'Libur'),
    };
    return _Kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const _Tile(icon: LucideIcons.calendar),
              const SizedBox(width: AppSpace.s10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Detail Presensi', style: AppText.titleMdBold.copyWith(letterSpacing: -0.32)),
                    Text(
                      'Data kehadiran shift harian',
                      style: AppText.caption.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s10, vertical: 3),
                decoration: BoxDecoration(
                  color: bg,
                  border: Border.all(color: border),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: AppSpace.s6),
                    Text(label, style: AppText.captionSemibold.copyWith(color: fg)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _Field(icon: LucideIcons.calendarDays, label: 'Tanggal', value: _tanggal),
              ),
              const SizedBox(width: AppSpace.s12),
              Expanded(
                child: _Field(
                  icon: LucideIcons.clock,
                  label: 'Shift Kerja',
                  value: presensi.shiftKerja ?? '-',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s12),
          _Field(icon: LucideIcons.building2, label: 'Instansi / Industri Mitra', value: instansi),
          const SizedBox(height: AppSpace.s12),
          _Field(
            icon: LucideIcons.circleCheck,
            iconColor: AppColors.success,
            label: 'Presensi Terkirim',
            value: presensi.dikirimPada ?? (presensi.jamMasuk != null ? '${presensi.jamMasuk} WIB' : '-'),
          ),
        ],
      ),
    );
  }

  Widget _judulKartu(IconData icon, String judul, String sub) => Row(
    children: [
      _Tile(icon: icon),
      const SizedBox(width: AppSpace.s10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(judul, style: AppText.titleMdBold.copyWith(letterSpacing: -0.32)),
            Text(sub, style: AppText.labelMd.copyWith(color: AppColors.textTertiary)),
          ],
        ),
      ),
    ],
  );

  // 10A — foto selfie + jam di pojok
  Widget _buildFoto() {
    final url = _urlBerkas(presensi.fotoSelfie);
    return _Kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _judulKartu(LucideIcons.camera, 'Foto Presensi', 'Selfie kehadiran berbiometrik'),
          const SizedBox(height: 14),
          AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  url == null
                      ? Container(
                          color: AppColors.surfaceSubtle,
                          child: const Icon(LucideIcons.imageOff, size: 32, color: AppColors.textPlaceholder),
                        )
                      : Image.network(
                          url,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            color: AppColors.surfaceSubtle,
                            child: const Icon(
                              LucideIcons.imageOff,
                              size: 32,
                              color: AppColors.textPlaceholder,
                            ),
                          ),
                        ),
                  if (presensi.jamMasuk != null)
                    Positioned(
                      left: AppSpace.s10,
                      bottom: AppSpace.s10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s8, vertical: AppSpace.s4),
                        decoration: BoxDecoration(
                          color: AppColors.overlay.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text(
                          '${presensi.jamMasuk} WIB',
                          style: AppText.captionSemibold.copyWith(color: AppColors.textOnBrand),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (presensi.latitude != null && presensi.longitude != null) ...[
            const SizedBox(height: AppSpace.s12),
            _Field(
              icon: LucideIcons.mapPin,
              label: 'Lokasi Presensi',
              value:
                  presensi.alamatLokasi ??
                  '${presensi.latitude!.toStringAsFixed(6)}, ${presensi.longitude!.toStringAsFixed(6)}',
            ),
          ],
        ],
      ),
    );
  }

  // 10B / 10C — surat izin / sakit
  Widget _buildSurat(BuildContext context) {
    final sakit = presensi.statusKehadiran == 'sakit';
    final url = _urlBerkas(presensi.suratFile);
    final gambar = url != null && RegExp(r'\.(png|jpe?g|webp)$', caseSensitive: false).hasMatch(url);
    return _Kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _judulKartu(
            LucideIcons.fileText,
            sakit ? 'Surat Keterangan Sakit' : 'Surat Keterangan / Izin PKL',
            sakit
                ? 'Bukti kondisi fisik atau surat istirahat dokter'
                : 'Bukti dispensasi atau surat izin resmi dari pihak terkait',
          ),
          const SizedBox(height: 14),
          if (url == null)
            Container(
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Center(child: Text('Surat tidak dilampirkan', style: AppText.bodySm)),
            )
          else if (gambar)
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: Image.network(url, fit: BoxFit.contain),
            )
          else
            OutlinedButton(
              onPressed: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(LucideIcons.fileDown, size: 18, color: AppColors.brand),
                  const SizedBox(width: AppSpace.s8),
                  Text('Buka Surat (PDF)', style: AppText.bodyMdSemibold.copyWith(color: AppColors.brand)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // 10D — lokasi presensi libur
  Widget _buildLokasi() {
    final ada = presensi.latitude != null && presensi.longitude != null;
    return _Kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _judulKartu(LucideIcons.mapPin, 'Lokasi Presensi', 'Titik perusahaan & radius presensi'),
          const SizedBox(height: 14),
          Container(
            height: 150,
            decoration: BoxDecoration(
              color: AppColors.brandSubtle,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Center(
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.brand.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(color: AppColors.brand, shape: BoxShape.circle),
                    child: const Icon(LucideIcons.locateFixed, size: 18, color: AppColors.textOnBrand),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.s12),
          _Field(
            icon: LucideIcons.mapPin,
            label: 'Lokasi Terkirim',
            value: ada
                ? '${presensi.latitude!.toStringAsFixed(4)}, ${presensi.longitude!.toStringAsFixed(4)}'
                : 'Tidak ada data lokasi',
          ),
        ],
      ),
    );
  }
}

class _Kartu extends StatelessWidget {
  final Widget child;
  const _Kartu({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.borderSubtle),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: const [BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 1)],
      ),
      child: child,
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  const _Tile({required this.icon});

  @override
  Widget build(BuildContext context) => Container(
    width: 32,
    height: 32,
    decoration: BoxDecoration(
      color: AppColors.brandSubtle,
      borderRadius: BorderRadius.circular(AppRadius.lg),
    ),
    child: Icon(icon, size: 16, color: AppColors.brand),
  );
}

class _Field extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  const _Field({
    required this.icon,
    required this.label,
    required this.value,
    this.iconColor = AppColors.textTertiary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: iconColor),
              const SizedBox(width: AppSpace.s4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.captionMedium.copyWith(color: AppColors.textTertiary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s4),
          Text(value, style: AppText.bodySmSemibold),
        ],
      ),
    );
  }
}
