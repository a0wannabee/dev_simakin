import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';
import '../widgets/figma_ui.dart';
import '../models/perusahaan_model.dart';
import '../models/pengajuan_model.dart';

import 'package:provider/provider.dart';

import '../providers/pengajuan_provider.dart';
import '../providers/profil_siswa_provider.dart';
import '../services/master_service.dart';
import 'pengajuan_screen.dart';

/// DetailPerusahaanScreen — Tampilan detail profil DU/DI tempat PKL
/// sesuai dengan desain UI/UX, dengan fitur pengajuan langsung 1-klik.
class DetailPerusahaanScreen extends StatefulWidget {
  final PerusahaanModel perusahaan;

  const DetailPerusahaanScreen({super.key, required this.perusahaan});

  @override
  State<DetailPerusahaanScreen> createState() => _DetailPerusahaanScreenState();
}

class _DetailPerusahaanScreenState extends State<DetailPerusahaanScreen> {
  final _master = MasterService();
  bool _isSubmitting = false;

  void _showKonfirmasiPengajuan(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFCBD5E1),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    'Konfirmasi Pengajuan PKL',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Pastikan tempat PKL yang Anda pilih sudah sesuai program keahlian Anda.',
                    style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 16),

                  // Ringkasan Perusahaan
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(LucideIcons.building, color: Color(0xFF2563EB), size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.perusahaan.namaPerusahaan,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF1E293B),
                                ),
                              ),
                              Text(
                                '${widget.perusahaan.bidangUsaha} • Kuota: ${widget.perusahaan.kuotaPkl}',
                                style: GoogleFonts.poppins(fontSize: 11.5, color: const Color(0xFF64748B)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  const SizedBox(height: 4),
                  const SizedBox(height: 20),

                  // Tombol Kirim
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _isSubmitting
                          ? null
                          : () async {
                              setModalState(() => _isSubmitting = true);
                              try {
                                final scaffoldMessenger = ScaffoldMessenger.of(context);
                                final navigator = Navigator.of(context);
                                final pengajuanProvider = context.read<PengajuanProvider>();
                                final profil = context.read<ProfilSiswaProvider>().profil;

                                // API butuh gelombang yang periode pendaftarannya aktif.
                                final gelombang = await _master.getGelombangAktif(
                                  preferredId: profil?.gelombangId,
                                );
                                if (gelombang == null) {
                                  throw Exception('Tidak ada gelombang PKL yang sedang membuka pendaftaran.');
                                }

                                final ok = await pengajuanProvider.submitPengajuan(
                                  PengajuanModel(
                                    perusahaanId: widget.perusahaan.id,
                                    gelombangId: gelombang.id,
                                    namaPerusahaan: widget.perusahaan.namaPerusahaan,
                                  ),
                                );
                                if (!ok) {
                                  throw Exception(
                                    pengajuanProvider.errorMessage ?? 'Gagal mengirim pengajuan.',
                                  );
                                }

                                if (modalContext.mounted) {
                                  Navigator.of(modalContext).pop();
                                }

                                if (mounted) {
                                  scaffoldMessenger.showSnackBar(
                                    SnackBar(
                                      content: const Row(
                                        children: [
                                          Icon(LucideIcons.circleCheck, color: Colors.white, size: 18),
                                          SizedBox(width: 8),
                                          Text('Pengajuan PKL berhasil dikirim!'),
                                        ],
                                      ),
                                      backgroundColor: const Color(0xFF047857),
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                  );

                                  // Langsung redirect ke tab Status Pengajuan
                                  navigator.pushReplacement(
                                    MaterialPageRoute(
                                      builder: (_) => const StatusPengajuanScreen(initialTabIndex: 1),
                                    ),
                                  );
                                }
                              } catch (e) {
                                setModalState(() => _isSubmitting = false);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(e.toString().replaceFirst('Exception: ', '')),
                                      backgroundColor: const Color(0xFFB91C1C),
                                    ),
                                  );
                                }
                              }
                            },
                      icon: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(LucideIcons.send, size: 18),
                      label: Text(
                        _isSubmitting ? 'Mengirim...' : 'Kirim Pengajuan Sekarang',
                        style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// Buka Google Maps: pakai koordinat kalau ada, kalau tidak pakai alamat.
  Future<void> _bukaPeta() async {
    final p = widget.perusahaan;
    final query = (p.latitude != null && p.longitude != null)
        ? '${p.latitude},${p.longitude}'
        : '${p.namaPerusahaan}, ${p.alamatLengkap}';
    final uri = Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': query});
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka aplikasi peta.'), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: const PageAppBar(title: 'Detail Perusahaan'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.s16, AppSpace.s16, AppSpace.s16, AppSpace.s32),
        children: [
          _buildHero(),
          const SizedBox(height: AppSpace.s24),
          _buildIdentitasCard(),
          const SizedBox(height: AppSpace.s24),
          _buildInformasiCard(),
          const SizedBox(height: AppSpace.s24),
          _buildTentangCard(),
        ],
      ),
      bottomNavigationBar: _buildBottomActionBar(context),
    );
  }

  // ─── 1. Hero: ilustrasi gedung (lokal, tanpa foto internet) ─────────────
  Widget _buildHero() {
    final p = widget.perusahaan;
    return Container(
      height: 208,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: const [
          BoxShadow(color: Color(0x1A000000), offset: Offset(0, 4), blurRadius: 6, spreadRadius: -1),
          BoxShadow(color: Color(0x1A000000), offset: Offset(0, 2), blurRadius: 4, spreadRadius: -2),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const _IlustrasiGedung(),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Color(0xCC1B1C1C), Color(0x331B1C1C), Color(0x001B1C1C)],
                stops: [0, 0.5, 1],
              ),
            ),
          ),
          Positioned(
            left: AppSpace.s12,
            right: AppSpace.s12,
            bottom: AppSpace.s12,
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.brandSubtle,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: const Icon(LucideIcons.building, size: 24, color: AppColors.brand),
                ),
                const SizedBox(width: AppSpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Opacity(
                        opacity: 0.9,
                        child: Text(
                          p.tagKategori,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.captionSemibold.copyWith(color: AppColors.textOnBrand),
                        ),
                      ),
                      Text(
                        p.namaPendek,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.titleMd.copyWith(color: AppColors.textOnBrand, letterSpacing: -0.32),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration get _cardDecoration => BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(AppRadius.xl),
    boxShadow: const [BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 1)],
  );

  // ─── 2. Nama + alamat + tombol peta ─────────────────────────────────────
  Widget _buildIdentitasCard() {
    final p = widget.perusahaan;
    return Container(
      padding: const EdgeInsets.all(AppSpace.s16),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            p.namaPerusahaan,
            style: AppText.titleMd.copyWith(fontWeight: FontWeight.w500, letterSpacing: -0.32),
          ),
          const SizedBox(height: AppSpace.s16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(LucideIcons.mapPin, size: 16, color: AppColors.brandHover),
              ),
              const SizedBox(width: AppSpace.s8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.alamatLengkap, style: AppText.bodySm.copyWith(color: AppColors.textPrimary)),
                    const SizedBox(height: AppSpace.s4),
                    InkWell(
                      onTap: _bukaPeta,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Buka Peta & Petunjuk Arah',
                            style: AppText.bodySmMedium.copyWith(color: AppColors.brandHover),
                          ),
                          const SizedBox(width: AppSpace.s4),
                          const Icon(
                            LucideIcons.squareArrowOutUpRight,
                            size: 12,
                            color: AppColors.brandHover,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpace.s8),
    child: Row(
      children: [
        const Icon(LucideIcons.info, size: 17, color: AppColors.brand),
        const SizedBox(width: AppSpace.s8),
        Text(title, style: AppText.titleMd.copyWith(fontWeight: FontWeight.w500, letterSpacing: -0.32)),
      ],
    ),
  );

  // ─── 3. Informasi Perusahaan ────────────────────────────────────────────
  Widget _buildInformasiCard() {
    final p = widget.perusahaan;
    final rows = [
      ('Bidang Usaha', p.bidangUsaha),
      ('Nomor Telepon', p.nomorTelepon),
      ('Email', p.email),
      ('Pembimbing Industri', p.pembimbingIndustri),
      ('Kuota PKL', p.kuotaPkl),
    ];
    return Container(
      padding: const EdgeInsets.all(AppSpace.s16),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Informasi Perusahaan'),
          for (var i = 0; i < rows.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.s10),
              decoration: i < rows.length - 1
                  ? const BoxDecoration(
                      border: Border(bottom: BorderSide(color: AppColors.borderSubtle)),
                    )
                  : null,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 116,
                    child: Text(
                      rows[i].$1,
                      style: AppText.labelSmBold.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.s12),
                  Expanded(child: Text(rows[i].$2, style: AppText.labelMdMedium)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ─── 4. Tentang Perusahaan ──────────────────────────────────────────────
  Widget _buildTentangCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpace.s16),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Tentang Perusahaan'),
          Text(widget.perusahaan.tentangPerusahaan, style: AppText.bodyMd),
        ],
      ),
    );
  }

  // ─── Bar tombol bawah ───────────────────────────────────────────────────
  Widget _buildBottomActionBar(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.canvas,
        boxShadow: [BoxShadow(color: Color(0x0F000000), offset: Offset(0, -4), blurRadius: 10)],
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s16, vertical: AppSpace.s12),
      child: SafeArea(
        top: false,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: const [
              BoxShadow(color: Color(0x1A000000), offset: Offset(0, 4), blurRadius: 6, spreadRadius: -1),
              BoxShadow(color: Color(0x1A000000), offset: Offset(0, 2), blurRadius: 4, spreadRadius: -2),
            ],
          ),
          child: ElevatedButton(
            onPressed: () => _showKonfirmasiPengajuan(context),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s16, vertical: 14),
              minimumSize: const Size.fromHeight(48),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(LucideIcons.building, size: 20, color: AppColors.textOnBrand),
                const SizedBox(width: AppSpace.s8),
                Text(
                  'Ajukan Tempat PKL',
                  style: AppText.bodyMdSemibold.copyWith(color: AppColors.textOnBrand),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ilustrasi gedung biru dari Figma (node 458:40600): gradien biru tua ke biru
/// dengan 5 balok gedung transparan dan jendela kecil.
class _IlustrasiGedung extends StatelessWidget {
  const _IlustrasiGedung();

  // (left, top, width, height, opacity balok, jumlah baris jendela)
  static const _gedung = [
    (20.0, 138.0, 56.0, 70.0, 0.10, 3),
    (100.0, 88.0, 56.0, 120.0, 0.14, 6),
    (190.0, 118.0, 56.0, 90.0, 0.12, 5),
    (260.0, 58.0, 62.0, 150.0, 0.16, 8),
    (294.0, 108.0, 56.0, 100.0, 0.12, 5),
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.brandDeep, AppColors.brand],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          // Desain dibuat untuk lebar 358; posisi horizontal diskalakan.
          final s = c.maxWidth / 358;
          return Stack(
            children: [
              for (final g in _gedung) ...[
                Positioned(
                  left: g.$1 * s,
                  top: g.$2,
                  width: g.$3 * s,
                  height: g.$4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: g.$5),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                for (var r = 0; r < g.$6; r++)
                  for (final dx in [12.0, 34.0])
                    Positioned(
                      left: (g.$1 + dx) * s,
                      top: g.$2 + 12 + r * 18,
                      width: 8,
                      height: 8,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.surface.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
              ],
            ],
          );
        },
      ),
    );
  }
}
