import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/presensi_model.dart';
import '../providers/presensi_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_ui.dart';
import 'detail_presensi_screen.dart';

/// RiwayatScreen — Tab Riwayat (Figma 09A Presensi, 09B Jurnal, 09C Penilaian).
///
/// - Tab Presensi: filter Tanggal + Status Kehadiran (bottom sheet) + Reset,
///   kartu riwayat dengan "Detail >" ke halaman Detail Presensi.
/// - Tab Jurnal & Penilaian: API belum ada → state kosong.
class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  int _tab = 0; // 0 Presensi, 1 Jurnal, 2 Penilaian
  DateTime? _filterTanggal;
  String? _filterStatus; // null = semua

  static const _statusOpsi = <String?, String>{
    null: 'Semua Status',
    'hadir': 'Hadir',
    'izin': 'Izin',
    'sakit': 'Sakit',
    'libur': 'Libur',
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PresensiProvider>().loadPresensi();
    });
  }

  static const _bulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'];
  static const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];

  static String _fmtTanggal(DateTime d) => '${d.day} ${_bulan[d.month - 1]} ${d.year}';
  static String _fmtHariTanggal(String iso) {
    final d = DateTime.tryParse(iso);
    if (d == null) return iso;
    return '${_hari[d.weekday - 1]}, ${d.day} ${_bulan[d.month - 1]} ${d.year}';
  }

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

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
                _buildTabBar(),
                const SizedBox(height: AppSpace.s16),
                if (_tab == 0) ..._buildPresensiTab(),
                if (_tab == 1)
                  const _KosongRiwayat(
                    icon: LucideIcons.bookOpen,
                    judul: 'Belum ada riwayat jurnal',
                    pesan: 'Jurnal kegiatan harian akan tampil di sini setelah fitur jurnal tersedia.',
                  ),
                if (_tab == 2)
                  const _KosongRiwayat(
                    icon: LucideIcons.clipboardCheck,
                    judul: 'Belum ada penilaian',
                    pesan: 'Rata-rata nilai bulanan dari pembimbing akan tampil di sini.',
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Segmented tab Presensi | Jurnal | Penilaian ──────────────────────────
  Widget _buildTabBar() {
    Widget item(int i, IconData icon, String label) {
      final sel = _tab == i;
      final fg = sel ? AppColors.textOnBrand : AppColors.textSecondary;
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _tab = i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: AppSpace.s8),
            decoration: BoxDecoration(
              color: sel ? AppColors.brand : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.md),
              boxShadow: sel
                  ? const [BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 1)]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: AppSpace.s6),
                Text(label, style: AppText.labelMdSemibold.copyWith(color: fg)),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpace.s4),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: const [BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 1)],
      ),
      child: Row(
        children: [
          item(0, LucideIcons.userRoundCheck, 'Presensi'),
          item(1, LucideIcons.bookOpen, 'Jurnal'),
          item(2, LucideIcons.bookOpen, 'Penilaian'),
        ],
      ),
    );
  }

  // ─── Tab Presensi ─────────────────────────────────────────────────────────
  List<Widget> _buildPresensiTab() {
    final provider = context.watch<PresensiProvider>();
    if (provider.isLoading) {
      return const [
        Padding(
          padding: EdgeInsets.only(top: 48),
          child: Center(child: CircularProgressIndicator(color: AppColors.brand)),
        ),
      ];
    }
    final semua = [
      if (provider.presensiHariIni != null) provider.presensiHariIni!,
      ...provider.riwayatPresensi,
    ];
    final list = semua.where((p) {
      final okTanggal = _filterTanggal == null || p.tanggal == _iso(_filterTanggal!);
      final okStatus = _filterStatus == null || p.statusKehadiran == _filterStatus;
      return okTanggal && okStatus;
    }).toList();
    final adaFilter = _filterTanggal != null || _filterStatus != null;

    return [
      _buildFilterBar(),
      const SizedBox(height: AppSpace.s16),
      Padding(
        padding: const EdgeInsets.only(top: AppSpace.s4),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.brandSubtle,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                boxShadow: const [BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 1)],
              ),
              child: const Icon(LucideIcons.clipboardCheck, size: 20, color: AppColors.brand),
            ),
            const SizedBox(width: AppSpace.s10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Riwayat Presensi', style: AppText.titleLg),
                Text('Presensi Harian Terverifikasi', style: AppText.bodySm),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpace.s16),
      if (list.isEmpty)
        _KosongRiwayat(
          icon: adaFilter ? LucideIcons.searchX : LucideIcons.history,
          judul: adaFilter ? 'Tidak ada presensi yang cocok' : 'Belum ada riwayat',
          pesan: adaFilter
              ? 'Coba ubah tanggal atau status kehadiran, atau reset filter.'
              : 'Riwayat presensi harian akan tampil di sini setelah kamu melakukan presensi.',
          tombol: adaFilter ? 'Reset Filter' : null,
          onTombol: adaFilter ? _resetFilter : null,
        )
      else
        for (final p in list) ...[_buildKartu(p), const SizedBox(height: AppSpace.s12)],
    ];
  }

  void _resetFilter() => setState(() {
    _filterTanggal = null;
    _filterStatus = null;
  });

  Widget _buildFilterBar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(LucideIcons.funnel, size: 13, color: AppColors.textSecondary),
            const SizedBox(width: AppSpace.s6),
            Text('FILTER RIWAYAT', style: AppText.captionSemibold.copyWith(color: AppColors.textSecondary)),
            const Spacer(),
            GestureDetector(
              onTap: _resetFilter,
              child: Text('Reset Filter', style: AppText.captionMedium.copyWith(color: AppColors.brandHover)),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.s8),
        Row(
          children: [
            Expanded(
              child: _FilterBox(
                label: 'Tanggal',
                icon: LucideIcons.calendarDays,
                value: _filterTanggal == null ? 'Semua Tanggal' : _fmtTanggal(_filterTanggal!),
                onTap: _pilihTanggal,
              ),
            ),
            const SizedBox(width: AppSpace.s8),
            Expanded(
              child: _FilterBox(
                label: 'Status Kehadiran',
                icon: LucideIcons.userRoundCheck,
                value: _statusOpsi[_filterStatus]!,
                onTap: _pilihStatus,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _pilihTanggal() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _filterTanggal ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
      helpText: 'Pilih Tanggal',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (d != null) setState(() => _filterTanggal = d);
  }

  Future<void> _pilihStatus() async {
    final hasil = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.scrim,
      builder: (ctx) => _SheetStatus(opsi: _statusOpsi, terpilih: _filterStatus),
    );
    if (hasil == null) return;
    setState(() => _filterStatus = hasil == 'semua' ? null : hasil);
  }

  // ─── Kartu riwayat presensi (Figma 458:42180) ─────────────────────────────
  Widget _buildKartu(PresensiModel p) {
    final s = p.statusKehadiran;
    final (Color bg, Color border, Color fg) = switch (s) {
      'hadir' => (AppColors.successLight, AppColors.successBorder, AppColors.success),
      'izin' => (AppColors.warningLight, AppColors.warningStrongBorder, AppColors.warning),
      'sakit' => (AppColors.dangerMuted, AppColors.dangerMuted, AppColors.error),
      _ => (AppColors.border, AppColors.border, AppColors.textSecondary),
    };
    final label = _statusOpsi[s] ?? s;
    final (IconData baris, String teks) = switch (s) {
      'hadir' => (
        LucideIcons.briefcase,
        p.shiftKerja ?? (p.jamMasuk != null ? 'Masuk ${p.jamMasuk} WIB' : '-'),
      ),
      'izin' => (LucideIcons.fileText, 'Izin'),
      'sakit' => (LucideIcons.activity, 'Sakit'),
      _ => (LucideIcons.calendarX, 'Libur'),
    };

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        side: BorderSide(color: AppColors.borderStrong.withValues(alpha: 0.3)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailPresensiScreen(presensi: p))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s16, AppSpace.s16, AppSpace.s16, AppSpace.s10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _fmtHariTanggal(p.tanggal),
                          style: AppText.titleMd.copyWith(letterSpacing: 0),
                        ),
                      ),
                      Container(
                        height: 21,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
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
                            Text(label, style: AppText.labelMdSemibold.copyWith(color: fg)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.s10),
                  Row(
                    children: [
                      Icon(baris, size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: AppSpace.s8),
                      Text(teks, style: AppText.labelMdMedium),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              color: AppColors.surfaceSubtle.withValues(alpha: 0.5),
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s16, vertical: AppSpace.s10),
              child: Row(
                children: [
                  const Icon(LucideIcons.clock, size: 13, color: AppColors.textSecondary),
                  const SizedBox(width: AppSpace.s4),
                  Text(
                    'Dikirim: ${p.dikirimPada ?? '-'}',
                    style: AppText.captionSemibold.copyWith(color: AppColors.textSecondary),
                  ),
                  const Spacer(),
                  Text('Detail', style: AppText.captionMedium.copyWith(color: AppColors.brandHover)),
                  const SizedBox(width: AppSpace.s4),
                  const Icon(LucideIcons.chevronRight, size: 12, color: AppColors.brandHover),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterBox extends StatelessWidget {
  final String label;
  final IconData icon;
  final String value;
  final VoidCallback onTap;
  const _FilterBox({required this.label, required this.icon, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: AppColors.borderStrong.withValues(alpha: 0.3)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: const EdgeInsets.all(11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppText.caption.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: AppSpace.s6),
              Row(
                children: [
                  Icon(icon, size: 15, color: AppColors.brand),
                  const SizedBox(width: AppSpace.s6),
                  Expanded(
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.labelMdSemibold,
                    ),
                  ),
                  const Icon(LucideIcons.chevronDown, size: 14, color: AppColors.textSecondary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sheet "Pilih Status Kehadiran" (Figma 1029:34610).
class _SheetStatus extends StatelessWidget {
  final Map<String?, String> opsi;
  final String? terpilih;
  const _SheetStatus({required this.opsi, required this.terpilih});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: AppSpace.s4),
            Row(
              children: [
                Expanded(child: Text('Pilih Status Kehadiran', style: AppText.titleMd.copyWith(height: 1.5))),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(LucideIcons.x, size: 16, color: AppColors.textPrimary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.s8),
            for (final e in opsi.entries)
              InkWell(
                onTap: () => Navigator.pop(context, e.key ?? 'semua'),
                borderRadius: BorderRadius.circular(AppRadius.lg),
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  margin: const EdgeInsets.only(bottom: AppSpace.s4),
                  decoration: BoxDecoration(
                    color: e.key == terpilih ? AppColors.brandSubtle : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          e.value,
                          style: e.key == terpilih
                              ? AppText.bodyMdSemibold.copyWith(color: AppColors.brand)
                              : AppText.bodyMd,
                        ),
                      ),
                      if (e.key == terpilih)
                        const Icon(LucideIcons.circleCheck, size: 20, color: AppColors.brand),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// State kosong riwayat — pola Figma 27B (ikon dalam lingkaran + judul + pesan).
class _KosongRiwayat extends StatelessWidget {
  final IconData icon;
  final String judul;
  final String pesan;
  final String? tombol;
  final VoidCallback? onTombol;
  const _KosongRiwayat({
    required this.icon,
    required this.judul,
    required this.pesan,
    this.tombol,
    this.onTombol,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s16, vertical: 48),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(color: AppColors.brandSubtle, shape: BoxShape.circle),
            child: Icon(icon, size: 28, color: AppColors.brand),
          ),
          const SizedBox(height: AppSpace.s16),
          Text(judul, textAlign: TextAlign.center, style: AppText.titleMd),
          const SizedBox(height: AppSpace.s6),
          Text(pesan, textAlign: TextAlign.center, style: AppText.bodySm),
          if (tombol != null) ...[
            const SizedBox(height: AppSpace.s16),
            OutlinedButton(
              onPressed: onTombol,
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
              child: Text(tombol!, style: AppText.labelMdSemibold.copyWith(color: AppColors.brand)),
            ),
          ],
        ],
      ),
    );
  }
}
