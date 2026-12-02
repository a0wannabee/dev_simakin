import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/pengajuan_model.dart';
import '../models/perusahaan_model.dart';
import '../providers/auth_provider.dart';
import '../providers/pengajuan_provider.dart';
import '../providers/profil_siswa_provider.dart';
import '../services/master_service.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_ui.dart';
import 'detail_perusahaan_screen.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// PengajuanScreen (Form Pengajuan Lokasi PKL Baru)
// ═══════════════════════════════════════════════════════════════════════════════

/// PengajuanScreen — Form pengajuan lokasi PKL.
///
/// Menggunakan [PengajuanProvider] untuk state management dan
/// [AuthProvider] untuk mengambil data siswa yang sedang login.
class PengajuanScreen extends StatefulWidget {
  final String? initialPerusahaan;
  final String? initialAlamat;
  final String? initialBidangUsaha;
  final String? initialKontak;
  final String? initialTelepon;

  const PengajuanScreen({
    super.key,
    this.initialPerusahaan,
    this.initialAlamat,
    this.initialBidangUsaha,
    this.initialKontak,
    this.initialTelepon,
  });

  @override
  State<PengajuanScreen> createState() => _PengajuanScreenState();
}

class _PengajuanScreenState extends State<PengajuanScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _namaPerusahaanCtrl;
  late final TextEditingController _alamatCtrl;
  late final TextEditingController _bidangUsahaCtrl;
  late final TextEditingController _namaKontakCtrl;
  late final TextEditingController _noTeleponCtrl;
  final _catatanCtrl = TextEditingController();

  bool _isSubmitted = false;

  @override
  void initState() {
    super.initState();
    _namaPerusahaanCtrl = TextEditingController(text: widget.initialPerusahaan ?? '');
    _alamatCtrl = TextEditingController(text: widget.initialAlamat ?? '');
    _bidangUsahaCtrl = TextEditingController(text: widget.initialBidangUsaha ?? '');
    _namaKontakCtrl = TextEditingController(text: widget.initialKontak ?? '');
    _noTeleponCtrl = TextEditingController(text: widget.initialTelepon ?? '');
  }

  @override
  void dispose() {
    _namaPerusahaanCtrl.dispose();
    _alamatCtrl.dispose();
    _bidangUsahaCtrl.dispose();
    _namaKontakCtrl.dispose();
    _noTeleponCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final pengajuan = PengajuanModel(
      namaPerusahaan: _namaPerusahaanCtrl.text.trim(),
      alamat: _alamatCtrl.text.trim(),
      bidangUsaha: _bidangUsahaCtrl.text.trim(),
      namaKontak: _namaKontakCtrl.text.trim(),
      noTelepon: _noTeleponCtrl.text.trim(),
      catatan: _catatanCtrl.text.trim().isEmpty ? null : _catatanCtrl.text.trim(),
    );

    final success = await context.read<PengajuanProvider>().submitPengajuan(pengajuan);

    if (success && mounted) {
      setState(() => _isSubmitted = true);
    } else if (mounted) {
      final err = context.read<PengajuanProvider>().errorMessage;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err ?? 'Terjadi kesalahan. Coba lagi.'),
          backgroundColor: const Color(0xFFB91C1C),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isSubmitted) return _buildSuccessView();

    final isSubmitting = context.watch<PengajuanProvider>().isSubmitting;
    final userName = context.watch<AuthProvider>().currentUser?.name ?? 'Siswa';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          'Ajukan Tempat PKL',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 17,
            color: const Color(0xFF1E293B),
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(LucideIcons.chevronLeft, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFE2E8F0)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoBanner(userName),
            const SizedBox(height: 20),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSectionTitle('Data Perusahaan / Instansi'),
                  const SizedBox(height: 12),
                  _buildTextField(
                    id: 'pengajuan_nama_perusahaan',
                    controller: _namaPerusahaanCtrl,
                    label: 'Nama Perusahaan / Instansi',
                    hint: 'PT Telkom Indonesia (Persero) Tbk',
                    icon: LucideIcons.building,
                    required: true,
                  ),
                  const SizedBox(height: 14),
                  _buildTextField(
                    id: 'pengajuan_alamat',
                    controller: _alamatCtrl,
                    label: 'Alamat Lengkap',
                    hint: 'Jl. Mayjen Bambang Soegeng No.1, Magelang',
                    icon: LucideIcons.mapPin,
                    maxLines: 3,
                    required: true,
                  ),
                  const SizedBox(height: 14),
                  _buildTextField(
                    id: 'pengajuan_bidang_usaha',
                    controller: _bidangUsahaCtrl,
                    label: 'Bidang Usaha / Divisi',
                    hint: 'Telekomunikasi & TI, Software, dll.',
                    icon: LucideIcons.briefcase,
                    required: true,
                  ),
                  const SizedBox(height: 20),
                  _buildSectionTitle('Kontak Penanggung Jawab'),
                  const SizedBox(height: 12),
                  _buildTextField(
                    id: 'pengajuan_nama_kontak',
                    controller: _namaKontakCtrl,
                    label: 'Nama PIC / Pembimbing',
                    hint: 'Bpk. Ahmad Fauzi',
                    icon: LucideIcons.user,
                    required: true,
                  ),
                  const SizedBox(height: 14),
                  _buildTextField(
                    id: 'pengajuan_no_telepon',
                    controller: _noTeleponCtrl,
                    label: 'No. Telepon / WhatsApp',
                    hint: '(0293) 363 100 / 0812-xxxx-xxxx',
                    icon: LucideIcons.phone,
                    keyboardType: TextInputType.phone,
                    required: true,
                  ),
                  const SizedBox(height: 20),
                  _buildSectionTitle('Catatan Tambahan (Opsional)'),
                  const SizedBox(height: 12),
                  _buildTextField(
                    id: 'pengajuan_catatan',
                    controller: _catatanCtrl,
                    label: 'Catatan',
                    hint: 'Alasan memilih divisi tertentu atau preferensi jadwal...',
                    icon: LucideIcons.notebookText,
                    maxLines: 3,
                    required: false,
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      key: const Key('pengajuan_submit_button'),
                      onPressed: isSubmitting ? null : _handleSubmit,
                      icon: isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(LucideIcons.send, size: 20),
                      label: Text(
                        isSubmitting ? 'Mengirim...' : 'Kirim Pengajuan PKL',
                        style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoBanner(String userName) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1D4ED8), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(LucideIcons.clipboardList, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, $userName!',
                  style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 3),
                Text(
                  'Pastikan data tempat PKL telah sesuai sebelum dikirim untuk proses verifikasi.',
                  style: GoogleFonts.poppins(color: Colors.white70, fontSize: 11.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: const Color(0xFF2563EB)),
    );
  }

  Widget _buildTextField({
    required String id,
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool required = true,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    final bool isMultiline = maxLines > 1;

    return TextFormField(
      key: Key(id),
      controller: controller,
      maxLines: maxLines,
      keyboardType: isMultiline ? TextInputType.multiline : (keyboardType ?? TextInputType.text),
      style: GoogleFonts.poppins(fontSize: 13.5, color: const Color(0xFF1E293B)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: const Color(0xFF64748B), fontSize: 13),
        hintText: hint,
        hintStyle: GoogleFonts.poppins(color: const Color(0xFF94A3B8), fontSize: 12.5),
        prefixIcon: Icon(icon, color: const Color(0xFF64748B), size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.8),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      validator: required
          ? (value) {
              if (value == null || value.trim().isEmpty) {
                return '$label tidak boleh kosong';
              }
              return null;
            }
          : null,
    );
  }

  Widget _buildSuccessView() {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: const Icon(LucideIcons.circleCheck, size: 48, color: Color(0xFF047857)),
                ),
                const SizedBox(height: 20),
                Text(
                  'Pengajuan Terkirim!',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Pengajuan tempat PKL kamu sudah diterima sistem dan akan segera diverifikasi oleh Koordinator PKL.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF64748B), height: 1.5),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const StatusPengajuanScreen(initialTabIndex: 1)),
                      );
                    },
                    icon: const Icon(LucideIcons.clipboardCheck, size: 18),
                    label: Text(
                      'Lihat Status Pengajuan',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Kembali ke Beranda',
                    style: GoogleFonts.poppins(color: const Color(0xFF2563EB), fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// StatusPengajuanScreen (Tab Daftar Perusahaan & Tab Status Pengajuan)
// ═══════════════════════════════════════════════════════════════════════════════

/// StatusPengajuanScreen — Halaman utama pengajuan PKL dengan 2 tab:
/// 1. Daftar Perusahaan (Daftar Tempat)
/// 2. Status Pengajuan (3 Kondisi: Menunggu, Diterima, Tidak Diterima)
class StatusPengajuanScreen extends StatefulWidget {
  final int initialTabIndex;
  const StatusPengajuanScreen({super.key, this.initialTabIndex = 0});

  @override
  State<StatusPengajuanScreen> createState() => _StatusPengajuanScreenState();
}

class _StatusPengajuanScreenState extends State<StatusPengajuanScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Search & filter state
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String? _selectedJurusan;

  // Daftar perusahaan dari GET /api/perusahaan (difilter jurusan siswa)
  final MasterService _master = MasterService();
  List<PerusahaanModel> _perusahaanList = [];
  bool _loadingPerusahaan = true;
  String? _perusahaanError;

  Future<void> _loadPerusahaan() async {
    setState(() {
      _loadingPerusahaan = true;
      _perusahaanError = null;
    });
    try {
      final jurusanId = context.read<ProfilSiswaProvider>().profil?.jurusan?.id;
      final list = await _master.getPerusahaan(jurusanId: jurusanId);
      if (mounted) setState(() => _perusahaanList = list);
    } catch (e) {
      if (mounted) setState(() => _perusahaanError = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loadingPerusahaan = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: widget.initialTabIndex);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
    // Load pengajuan melalui provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PengajuanProvider>().loadPengajuan();
      _loadPerusahaan();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final isDaftarTempat = _tabController.index == 0;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: PageAppBar(title: isDaftarTempat ? 'Daftar Perusahaan' : 'Status Pengajuan'),
      body: Column(
        children: [
          _buildSegmentedTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_buildDaftarPerusahaanTab(), _buildStatusPengajuanTabWrapper()],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Siswa/Segmented Tabs (Figma 458:41254) ────────────────────────────────
  Widget _buildSegmentedTabBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s16, AppSpace.s12, AppSpace.s16, AppSpace.s8),
      child: Container(
        padding: const EdgeInsets.all(AppSpace.s4),
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Row(
          children: [
            Expanded(child: _buildSegmentItem('Daftar Tempat', 0, LucideIcons.building2)),
            const SizedBox(width: AppSpace.s4),
            Expanded(child: _buildSegmentItem('Status Pengajuan', 1, LucideIcons.clipboardClock)),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentItem(String label, int index, IconData icon) {
    final isSelected = _tabController.index == index;
    final fg = isSelected ? AppColors.textOnBrand : AppColors.textSecondary;
    return GestureDetector(
      onTap: () => setState(() => _tabController.animateTo(index)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: AppSpace.s8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brand : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: isSelected
              ? const [BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 1)]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: fg),
            const SizedBox(width: AppSpace.s6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.labelMdMedium.copyWith(color: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══ TAB 1: DAFTAR PERUSAHAAN (Figma 02) ═══════════════════════════════════

  Widget _buildDaftarPerusahaanTab() {
    final q = _searchQuery.toLowerCase();
    final filteredList = _perusahaanList.where((item) {
      final matchesQuery =
          q.isEmpty ||
          item.namaPerusahaan.toLowerCase().contains(q) ||
          item.lokasiSingkat.toLowerCase().contains(q) ||
          item.bidangUsaha.toLowerCase().contains(q);
      final matchesJurusan = _selectedJurusan == null || item.programStudi.contains(_selectedJurusan);
      return matchesQuery && matchesJurusan;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s16, 0, AppSpace.s16, AppSpace.s8),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.borderStrong),
                    boxShadow: AppShadow.xs,
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    style: AppText.bodyMd,
                    textAlignVertical: TextAlignVertical.center,
                    decoration: InputDecoration(
                      hintText: 'Cari tempat PKL / nama mitra...',
                      hintStyle: AppText.bodyMd.copyWith(color: AppColors.textTertiary),
                      isDense: true,
                      filled: false,
                      prefixIconConstraints: const BoxConstraints(minWidth: 40),
                      prefixIcon: const Icon(LucideIcons.search, size: 16, color: AppColors.textTertiary),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(LucideIcons.x, size: 16, color: AppColors.textTertiary),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.only(right: AppSpace.s16),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.s4),
              Material(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                child: InkWell(
                  onTap: _showFilterDialog,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: _selectedJurusan != null ? Border.all(color: AppColors.brand) : null,
                      boxShadow: const [
                        BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 1),
                      ],
                    ),
                    child: Icon(
                      LucideIcons.slidersHorizontal,
                      size: 17,
                      color: _selectedJurusan != null ? AppColors.brand : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _loadingPerusahaan
              ? const Center(child: CircularProgressIndicator(color: AppColors.brand))
              : _perusahaanError != null
              ? _KosongState(
                  icon: LucideIcons.circleAlert,
                  judul: 'Gagal memuat daftar',
                  pesan: _perusahaanError!,
                  tombol: 'Coba lagi',
                  onTombol: _loadPerusahaan,
                )
              : filteredList.isEmpty
              ? const _KosongState(
                  icon: LucideIcons.searchX,
                  judul: 'Perusahaan tidak ditemukan',
                  pesan: 'Coba kata kunci atau filter program studi lain.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s16, AppSpace.s8, AppSpace.s16, AppSpace.s24),
                  itemCount: filteredList.length,
                  separatorBuilder: (_, _) => const SizedBox(height: AppSpace.s8),
                  itemBuilder: (context, index) => _buildCompanyCard(filteredList[index]),
                ),
        ),
      ],
    );
  }

  Widget _buildCompanyCard(PerusahaanModel item) {
    final prodi = item.programStudi.isEmpty ? '-' : item.programStudi.join(', ');
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      shadowColor: const Color(0x0D000000),
      elevation: 1,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        onTap: () =>
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => DetailPerusahaanScreen(perusahaan: item))),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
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
                  Expanded(child: Text(item.namaPerusahaan, style: AppText.titleMd)),
                ],
              ),
              const SizedBox(height: AppSpace.s12),
              _infoBaris(LucideIcons.mapPin, item.lokasiSingkat),
              const SizedBox(height: AppSpace.s6),
              _infoBaris(LucideIcons.graduationCap, 'Program Studi: $prodi'),
              const SizedBox(height: AppSpace.s12),
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpace.s8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Lihat Detail',
                        style: AppText.captionSemibold.copyWith(color: AppColors.brandHover),
                      ),
                      const SizedBox(width: AppSpace.s4),
                      const Icon(LucideIcons.arrowRight, size: 11, color: AppColors.brandHover),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoBaris(IconData icon, String text) => Row(
    children: [
      Icon(icon, size: 14, color: AppColors.textSecondary),
      const SizedBox(width: AppSpace.s6),
      Expanded(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.labelMd.copyWith(color: AppColors.textSecondary),
        ),
      ),
    ],
  );

  // ═══ TAB 2: STATUS PENGAJUAN (Figma 04, 05A, 05B) ══════════════════════════

  Widget _buildStatusPengajuanTabWrapper() {
    return Consumer<PengajuanProvider>(
      builder: (context, pengajuanProvider, _) {
        if (pengajuanProvider.isLoading) {
          return const Center(child: CircularProgressIndicator(color: AppColors.brand));
        }
        final list = pengajuanProvider.pengajuanList;
        return RefreshIndicator(
          onRefresh: () => context.read<PengajuanProvider>().refresh(),
          color: AppColors.brand,
          child: list.isEmpty ? _buildEmptyStatusView() : _buildStatusPengajuanContent(list.first),
        );
      },
    );
  }

  /// State belum mengajukan — mengikuti pola state kosong Figma (27B).
  Widget _buildEmptyStatusView() {
    return LayoutBuilder(
      builder: (context, c) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: c.maxHeight),
          child: _KosongState(
            icon: LucideIcons.clipboardList,
            judul: 'Belum Ada Pengajuan',
            pesan: 'Status pengajuan PKL akan tampil di sini setelah kamu mengirim permohonan tempat PKL.',
            tombol: 'Pilih Tempat PKL Sekarang',
            tombolIcon: LucideIcons.building2,
            onTombol: () => setState(() => _tabController.animateTo(0)),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusPengajuanContent(PengajuanModel p) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpace.s16, AppSpace.s8, AppSpace.s16, AppSpace.s24),
      children: [
        _buildKondisiPengajuanCard(p),
        const SizedBox(height: AppSpace.s16),
        _buildTahapanVerifikasiCard(p),
        const SizedBox(height: AppSpace.s16),
        _buildDataPermohonanCard(p),
        if (p.isRejected) ...[const SizedBox(height: AppSpace.s16), _buildPilihTempatLainButton()],
      ],
    );
  }

  BoxDecoration get _kartu => BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(AppRadius.xl),
    boxShadow: const [BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 1)],
  );

  // ─── Kartu utama: perusahaan + Kondisi Pengajuan + catatan koordinator ────
  Widget _buildKondisiPengajuanCard(PengajuanModel p) {
    final (Color chipBg, Color chipBorder, Color chipFg, IconData chipIcon, String chipText) = p.isApproved
        ? (
            AppColors.successLight,
            AppColors.successBorder,
            AppColors.success,
            LucideIcons.circleCheck,
            'Diterima',
          )
        : p.isRejected
        ? (
            AppColors.errorLight,
            AppColors.errorBorder,
            AppColors.error,
            LucideIcons.circleX,
            'Tidak Diterima',
          )
        : (
            AppColors.warningLight,
            AppColors.warningStrongBorder,
            AppColors.warning,
            LucideIcons.hourglass,
            'Menunggu Verifikasi',
          );
    final desc = p.isApproved
        ? 'Selamat! Permohonan PKL Anda di ${p.namaPerusahaan} telah disetujui. Silakan mulai PKL sesuai jadwal.'
        : p.isRejected
        ? 'Pengajuan Anda belum dapat diterima oleh ${p.namaPerusahaan}.'
        : 'Pengajuan Anda sedang ditinjau secara berkala oleh Koordinator PKL SMKN 1 Magelang dan pihak DU/DI ${p.namaPerusahaan}.';

    return Container(
      padding: const EdgeInsets.all(AppSpace.s16),
      decoration: _kartu,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.brandMuted,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: const Icon(LucideIcons.building, size: 24, color: AppColors.brand),
              ),
              const SizedBox(width: AppSpace.s12),
              Expanded(child: Text(p.namaPerusahaan, style: AppText.titleMd)),
            ],
          ),
          const SizedBox(height: AppSpace.s16),
          Container(
            padding: const EdgeInsets.all(AppSpace.s12),
            decoration: BoxDecoration(
              color: AppColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Kondisi Pengajuan:',
                        style: AppText.labelMdSemibold.copyWith(color: AppColors.textSlate800),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s10, vertical: AppSpace.s4),
                      decoration: BoxDecoration(
                        color: chipBg,
                        border: Border.all(color: chipBorder),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(chipIcon, size: 12, color: chipFg),
                          const SizedBox(width: AppSpace.s4),
                          Text(chipText, style: AppText.captionSemibold.copyWith(color: chipFg)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.s8),
                Text(desc, style: AppText.bodySm.copyWith(color: AppColors.textSlate800)),
              ],
            ),
          ),
          if (p.isApproved || p.isRejected) ...[
            const SizedBox(height: AppSpace.s12),
            _buildCatatanKoordinator(p),
          ],
        ],
      ),
    );
  }

  Widget _buildCatatanKoordinator(PengajuanModel p) {
    final ok = p.isApproved;
    final teks = ok
        ? ((p.catatan ?? '').isNotEmpty
              ? p.catatan!
              : 'Pengajuan kamu disetujui. Hubungi Koordinator PKL untuk surat tugas dan arahan awal.')
        : ((p.alasanPenolakan ?? '').isNotEmpty
              ? p.alasanPenolakan!
              : 'Kuota penerimaan di ${p.namaPerusahaan} sudah penuh. Silakan pilih tempat PKL lain.');
    final fg = ok ? AppColors.success : AppColors.error;
    return Container(
      padding: const EdgeInsets.all(AppSpace.s12),
      decoration: BoxDecoration(
        color: ok ? AppColors.successLight : AppColors.errorLight,
        border: Border.all(color: ok ? AppColors.successBorder : AppColors.errorBorder),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(LucideIcons.info, size: 16, color: fg),
          const SizedBox(width: AppSpace.s8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Catatan Koordinator:', style: AppText.labelMdSemibold.copyWith(color: fg)),
                const SizedBox(height: AppSpace.s2),
                Text(teks, style: AppText.bodySm.copyWith(color: fg)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Timeline "Tahapan Verifikasi" ────────────────────────────────────────
  Widget _buildTahapanVerifikasiCard(PengajuanModel p) {
    final tanggal = (p.createdAt ?? '').isEmpty ? 'Telah dikirim' : p.createdAt!;
    final steps = <_LangkahData>[
      _LangkahData(
        judul: 'Pengajuan Tempat PKL',
        sub: 'Pengajuan tempat PKL berhasil dikirim.',
        info: tanggal,
        status: 'Selesai',
        tipe: _TipeLangkah.selesai,
      ),
      if (p.isPending)
        const _LangkahData(
          judul: 'Verifikasi & Peninjauan',
          sub: 'Validasi oleh Koordinator PKL dan DU/DI.',
          info: 'Sedang diproses oleh Koordinator & DU/DI',
          status: 'Sedang Berjalan',
          tipe: _TipeLangkah.berjalan,
        )
      else
        _LangkahData(
          judul: 'Verifikasi',
          sub: p.isApproved
              ? 'Disetujui oleh Koordinator PKL SMKN 1 Magelang & DU/DI ${p.namaPerusahaan}.'
              : 'Telah ditinjau oleh Koordinator PKL & DU/DI ${p.namaPerusahaan}.',
          status: 'Selesai',
          tipe: _TipeLangkah.selesai,
        ),
      if (p.isPending)
        const _LangkahData(
          judul: 'Hasil Keputusan',
          sub: 'Penetapan status penerimaan oleh Koordinator PKL.',
          status: 'Menunggu',
          tipe: _TipeLangkah.menunggu,
        )
      else if (p.isApproved)
        const _LangkahData(
          judul: 'Hasil Keputusan',
          sub: 'Selamat! Permohonan PKL Anda resmi diterima. Penempatan telah ditetapkan.',
          status: 'Diterima',
          tipe: _TipeLangkah.selesai,
        )
      else
        _LangkahData(
          judul: 'Hasil Keputusan',
          sub: (p.alasanPenolakan ?? '').isNotEmpty
              ? p.alasanPenolakan!
              : 'Pengajuan tidak diterima pada periode ini.',
          status: 'Tidak Diterima',
          tipe: _TipeLangkah.ditolak,
        ),
    ];

    return Container(
      padding: const EdgeInsets.all(AppSpace.s16),
      decoration: _kartu,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Tahapan Verifikasi',
            style: AppText.titleMd.copyWith(color: AppColors.textSlate950, letterSpacing: 0),
          ),
          const SizedBox(height: AppSpace.s16),
          for (var i = 0; i < steps.length; i++)
            _LangkahTimeline(data: steps[i], terakhir: i == steps.length - 1),
        ],
      ),
    );
  }

  // ─── Data Permohonan PKL ──────────────────────────────────────────────────
  Widget _buildDataPermohonanCard(PengajuanModel p) {
    final guru = context.watch<ProfilSiswaProvider>().lokasiAktif?['guru'];
    final periode = (p.tanggalMulai ?? '').isNotEmpty
        ? '${p.tanggalMulai} – ${p.tanggalSelesai ?? '-'}'
        : '-';
    final rows = [
      ('Mitra Industri (DU/DI)', p.namaPerusahaan),
      ('Periode Pelaksanaan', periode),
      ('Guru Pembimbing', (guru ?? '').isNotEmpty ? guru! : 'Belum ditentukan'),
    ];
    return Container(
      padding: const EdgeInsets.all(AppSpace.s16),
      decoration: _kartu,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Data Permohonan PKL', style: AppText.titleMd.copyWith(letterSpacing: 0)),
          const SizedBox(height: AppSpace.s12),
          for (final r in rows)
            Container(
              padding: const EdgeInsets.only(top: AppSpace.s8, bottom: 9),
              margin: const EdgeInsets.only(bottom: AppSpace.s12),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.$1, style: AppText.labelMd.copyWith(color: AppColors.textSecondary)),
                  const SizedBox(width: AppSpace.s12),
                  Expanded(
                    child: Text(r.$2, textAlign: TextAlign.right, style: AppText.labelMdMedium),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPilihTempatLainButton() {
    return ElevatedButton(
      onPressed: () => setState(() => _tabController.animateTo(0)),
      style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(LucideIcons.building2, size: 18, color: AppColors.textOnBrand),
          const SizedBox(width: AppSpace.s8),
          Text('Pilih Tempat PKL Lain', style: AppText.bodyMdSemibold.copyWith(color: AppColors.textOnBrand)),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Filter Program Keahlian',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['Semua', ..._perusahaanList.expand((p) => p.programStudi).toSet()].map((jurusan) {
                  final isSelected = jurusan == 'Semua'
                      ? _selectedJurusan == null
                      : _selectedJurusan == jurusan;
                  return ChoiceChip(
                    label: Text(
                      jurusan,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        color: isSelected ? Colors.white : const Color(0xFF475569),
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: const Color(0xFF2563EB),
                    backgroundColor: const Color(0xFFF1F5F9),
                    onSelected: (selected) {
                      setState(() {
                        _selectedJurusan = (jurusan == 'Semua' || !selected) ? null : jurusan;
                      });
                      Navigator.of(context).pop();
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // TAB 2: STATUS PENGAJUAN (3 STATES: Menunggu, Diterima, Tidak Diterima)
  // ═══════════════════════════════════════════════════════════════════════════
}

enum _TipeLangkah { selesai, berjalan, menunggu, ditolak }

class _LangkahData {
  final String judul;
  final String sub;
  final String? info;
  final String status;
  final _TipeLangkah tipe;
  const _LangkahData({
    required this.judul,
    required this.sub,
    this.info,
    required this.status,
    required this.tipe,
  });
}

/// Satu langkah timeline "Tahapan Verifikasi" (Figma 458:41169).
class _LangkahTimeline extends StatelessWidget {
  final _LangkahData data;
  final bool terakhir;
  const _LangkahTimeline({required this.data, required this.terakhir});

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, IconData icon, Color statusColor) = switch (data.tipe) {
      _TipeLangkah.selesai => (
        AppColors.successSolid,
        AppColors.textOnBrand,
        LucideIcons.check,
        AppColors.success,
      ),
      _TipeLangkah.berjalan => (
        AppColors.warningLight,
        AppColors.warning,
        LucideIcons.hourglass,
        AppColors.warning,
      ),
      _TipeLangkah.menunggu => (
        AppColors.border,
        AppColors.textPlaceholder,
        LucideIcons.circle,
        AppColors.textPlaceholder,
      ),
      _TipeLangkah.ditolak => (AppColors.error, AppColors.textOnBrand, LucideIcons.x, AppColors.error),
    };
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                if (!terakhir)
                  Positioned(top: 20, bottom: 0, child: Container(width: 2, color: AppColors.border)),
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: bg,
                    shape: BoxShape.circle,
                    boxShadow: const [BoxShadow(color: AppColors.surface, spreadRadius: 4)],
                  ),
                  child: Icon(icon, size: 11, color: fg),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.s8),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: terakhir ? 0 : AppSpace.s24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          data.judul,
                          style: AppText.labelMdSemibold.copyWith(color: AppColors.textSlate950),
                        ),
                      ),
                      Text(
                        data.status,
                        style:
                            (data.tipe == _TipeLangkah.menunggu
                                    ? AppText.captionSemibold
                                    : AppText.captionMedium)
                                .copyWith(color: statusColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.s2),
                  Text(data.sub, style: AppText.labelMd.copyWith(color: AppColors.textPrimary)),
                  if (data.info != null) ...[
                    const SizedBox(height: AppSpace.s2),
                    Text(
                      data.info!,
                      style: AppText.captionSemibold.copyWith(color: AppColors.textPlaceholder),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// State kosong mengikuti pola Figma "27B - Notifikasi - Kosong": ikon dalam
/// lingkaran, judul, penjelasan, tombol opsional.
class _KosongState extends StatelessWidget {
  final IconData icon;
  final String judul;
  final String pesan;
  final String? tombol;
  final IconData? tombolIcon;
  final VoidCallback? onTombol;
  const _KosongState({
    required this.icon,
    required this.judul,
    required this.pesan,
    this.tombol,
    this.tombolIcon,
    this.onTombol,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s32, vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
              const SizedBox(height: AppSpace.s20),
              ElevatedButton(
                onPressed: onTombol,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.s20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (tombolIcon != null) ...[
                      Icon(tombolIcon, size: 18, color: AppColors.textOnBrand),
                      const SizedBox(width: AppSpace.s8),
                    ],
                    Text(tombol!, style: AppText.bodyMdSemibold.copyWith(color: AppColors.textOnBrand)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
