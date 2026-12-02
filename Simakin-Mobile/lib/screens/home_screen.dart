import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../models/pengajuan_model.dart';
import '../providers/auth_provider.dart';
import '../providers/pengajuan_provider.dart';
import '../providers/profil_siswa_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_ui.dart';
import 'pengajuan_screen.dart';
import 'presensi_screen.dart';

/// HomeScreen — Figma 01A/01B/01C (MOBILE — SISWA).
///
/// State hero card diambil dari data asli (GET /api/pengajuan-pkl):
/// - 01A belum ada pengajuan / ditolak → "Kamu Belum Mengajukan Tempat PKL"
/// - 01B pengajuan pending              → status Menunggu + Cek Progres
/// - 01C pengajuan disetujui            → Tempat PKL + kartu Nilai Akhir
class HomeScreen extends StatefulWidget {
  final void Function(int tabIndex)? onNavigateTab;
  const HomeScreen({super.key, this.onNavigateTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PengajuanProvider>().loadPengajuan();
      context.read<ProfilSiswaProvider>().loadLokasiAktif();
    });
  }

  void _openPengajuan(int tab) => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => StatusPengajuanScreen(initialTabIndex: tab)),
      );

  void _segera(String fitur) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$fitur belum tersedia.')),
      );

  @override
  Widget build(BuildContext context) {
    final pengajuan = context.watch<PengajuanProvider>();
    final list = pengajuan.pengajuanList;
    final PengajuanModel? latest = list.isEmpty ? null : list.first;
    final approved = latest?.isApproved ?? false;
    final pending = latest?.isPending ?? false;

    return Column(
      children: [
        const SimakinHeaderBar(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              await Future.wait([
                context.read<PengajuanProvider>().refresh(),
                context.read<ProfilSiswaProvider>().loadLokasiAktif(),
              ]);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(top: 4, bottom: 120),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: _HeroCard(
                    latest: latest,
                    onAjukan: () => _openPengajuan(0),
                    onCekProgres: () => _openPengajuan(1),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Menu Utama PKL', style: AppText.titleMd.copyWith(letterSpacing: -0.32)),
                      const SizedBox(height: 8),
                      _menuGrid(),
                    ],
                  ),
                ),
                if (approved) ...[
                  const SizedBox(height: 32),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _nilaiAkhirCard(),
                  ),
                ],
                if (pengajuan.isLoading && latest == null && !pending)
                  const Padding(
                    padding: EdgeInsets.only(top: 24),
                    child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _menuGrid() {
    Widget card(IconData icon, Color bg, Color fg, String label, VoidCallback onTap) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          height: 100,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: const [
              BoxShadow(color: Color(0x0D172554), blurRadius: 16, spreadRadius: -2, offset: Offset(0, 4)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconBubble(icon: icon, background: bg, color: fg),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(label, style: AppText.bodyLg, maxLines: 1),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(children: [
          Expanded(
            child: card(LucideIcons.userRoundCheck, AppColors.brandMuted, AppColors.brand, 'Presensi Harian',
                () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PresensiScreen()))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: card(LucideIcons.bookOpenText, AppColors.warningBorder, const Color(0xFF422006),
                'Jurnal Harian', () => widget.onNavigateTab?.call(1)),
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: card(LucideIcons.badgeCheck, AppColors.successLight, AppColors.success, 'Penilaian Bulanan',
                () => _segera('Penilaian bulanan')),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: card(LucideIcons.rotateCcwClock, AppColors.surfaceMuted, AppColors.textSecondary,
                'Riwayat Aktivitas', () => widget.onNavigateTab?.call(3)),
          ),
        ]),
      ],
    );
  }

  Widget _nilaiAkhirCard() {
    return SurfaceCard(
      onTap: () => _segera('Nilai akhir'),
      child: Column(
        children: [
          Row(
            children: [
              const IconBubble(icon: LucideIcons.award, background: AppColors.accentSubtle, color: AppColors.accentIcon),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nilai Akhir PKL', style: AppText.titleMdBold.copyWith(letterSpacing: -0.32)),
                    const SizedBox(height: 2),
                    Text('Dari guru pembimbing', style: AppText.caption.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const StatusChip(label: 'Belum diinput', dot: true),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.borderSubtle),
          const SizedBox(height: 16),
          Row(
            children: [
              Text('Lihat Nilai Akhir', style: AppText.labelMdSemibold.copyWith(color: AppColors.brand)),
              const Spacer(),
              const Icon(LucideIcons.arrowRight, size: 18, color: AppColors.brand),
            ],
          ),
        ],
      ),
    );
  }
}

/// Hero card biru (gradient) — "Hero Active PKL Status Banner".
class _HeroCard extends StatelessWidget {
  final PengajuanModel? latest;
  final VoidCallback onAjukan;
  final VoidCallback onCekProgres;
  const _HeroCard({required this.latest, required this.onAjukan, required this.onCekProgres});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final profil = context.watch<ProfilSiswaProvider>().profil;
    final nama = profil?.name.isNotEmpty == true ? profil!.name : (user?.name ?? 'Siswa');
    final nis = profil?.nis ?? user?.nis ?? user?.username ?? '-';
    final kelas = profil?.kelas;

    final approved = latest?.isApproved ?? false;
    final pending = latest?.isPending ?? false;
    final onBrandMuted = Colors.white.withValues(alpha: 0.8);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        gradient: const LinearGradient(
          begin: Alignment(-0.6, -1),
          end: Alignment(0.6, 1),
          colors: [Color(0xFF004AC6), Color(0xFF2563EB), Color(0xFF003EA8)],
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x52004AC6), blurRadius: 28, spreadRadius: -6, offset: Offset(0, 12)),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -40,
            bottom: -40,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                width: 176,
                height: 176,
                decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.1)),
              ),
            ),
          ),
          Positioned(
            right: 12,
            top: approved ? 12 : 64,
            child: SvgPicture.asset(
              approved ? 'assets/figma/hero_building.svg' : 'assets/figma/hero_clipboard.svg',
              width: approved ? 83 : 75,
              height: approved ? 82 : 90,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.2),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.6), width: 1.2),
                      ),
                      child: const Icon(LucideIcons.userRound, size: 24, color: Colors.white),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Halo, $nama',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.titleMd.copyWith(color: Colors.white, letterSpacing: -0.32)),
                          Text(
                            'NIS: $nis${kelas != null && kelas.isNotEmpty ? ' • $kelas' : ''}',
                            style: AppText.bodyMd.copyWith(color: onBrandMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(height: 1, color: Colors.white.withValues(alpha: 0.15)),
                const SizedBox(height: 12),
                if (approved)
                  ..._aktif(context)
                else if (pending)
                  ..._menunggu()
                else
                  ..._belum(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _whiteButton(String label, VoidCallback onTap) => Align(
        alignment: Alignment.centerRight,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 1, offset: Offset(0, 1))],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: AppText.titleMd.copyWith(color: AppColors.brandHover, letterSpacing: -0.32)),
                const SizedBox(width: 4),
                const Icon(LucideIcons.arrowRight, size: 14, color: AppColors.brandHover),
              ],
            ),
          ),
        ),
      );

  // 01A — Belum Pengajuan (atau ditolak → ajukan lagi)
  List<Widget> _belum() => [
        Text(
          latest?.isRejected == true ? 'Pengajuan kamu belum diterima' : 'Kamu Belum Mengajukan Tempat PKL',
          style: AppText.bodyLg.copyWith(color: Colors.white, letterSpacing: -0.32),
        ),
        const SizedBox(height: 12),
        _whiteButton('Ajukan Tempat PKL', onAjukan),
      ];

  // 01B — Menunggu Verifikasi
  List<Widget> _menunggu() => [
        Row(
          children: [
            Expanded(
              child: Text('Status Pengajuan PKL',
                  style: AppText.bodyMd.copyWith(color: Colors.white.withValues(alpha: 0.9))),
            ),
            const StatusChip(label: 'Menunggu', tone: ChipTone.warning, icon: LucideIcons.hourglass),
          ],
        ),
        const SizedBox(height: 8),
        Text(latest!.namaPerusahaan,
            style: AppText.bodyLg.copyWith(color: Colors.white, letterSpacing: -0.32)),
        const SizedBox(height: 12),
        _whiteButton('Cek Progres Pengajuan', onCekProgres),
      ];

  // 01C — PKL Aktif
  List<Widget> _aktif(BuildContext context) {
    final lokasi = context.read<ProfilSiswaProvider>().lokasiAktif;
    final guru = lokasi?['guru'];
    final tempat = lokasi?['perusahaan'] ?? latest!.namaPerusahaan;
    return [
        Text('Tempat PKL', style: AppText.bodySm.copyWith(color: AppColors.brandBorder)),
        const SizedBox(height: 4),
        Text(tempat,
            style: AppText.bodyLg.copyWith(color: Colors.white.withValues(alpha: 0.9), letterSpacing: -0.32)),
        if (guru != null && guru.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(LucideIcons.idCard, size: 20, color: Colors.white),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(guru,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.bodyLg.copyWith(color: Colors.white, letterSpacing: -0.32)),
                ),
              ],
            ),
          ),
        ],
      ];
  }
}
