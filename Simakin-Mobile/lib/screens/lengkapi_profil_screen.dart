import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/master_models.dart';
import '../providers/auth_provider.dart';
import '../providers/profil_siswa_provider.dart';
import '../services/master_service.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_ui.dart';

/// LengkapiProfilScreen — onboarding siswa 4 langkah sesuai Figma
/// (21 Data Diri, 22 Data Akademik, 23 Data Orang Tua, 24 Konfirmasi Data).
///
/// Alur API: PUT /api/siswa/me/profil → PUT /api/siswa/me/konfirmasi.
/// - Kelas disimpan sebagai teks "{kode jurusan} {huruf}", contoh "TJKT A".
/// - Tahun Ajaran diambil dari data gelombang (kolom tahun_ajaran); memilih
///   tahun ajaran sekaligus mengisi gelombang_id yang diwajibkan API.
class LengkapiProfilScreen extends StatefulWidget {
  const LengkapiProfilScreen({super.key});

  @override
  State<LengkapiProfilScreen> createState() => _LengkapiProfilScreenState();
}

class _LengkapiProfilScreenState extends State<LengkapiProfilScreen> {
  static const _stepLabels = ['Data Diri', 'Akademik', 'Orang Tua', 'Konfirmasi'];
  static const _hurufKelas = ['A', 'B', 'C', 'D'];

  final _master = MasterService();
  final _scroll = ScrollController();
  final _formKeys = List.generate(3, (_) => GlobalKey<FormState>());

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _telpCtrl = TextEditingController();
  final _alamatCtrl = TextEditingController();
  final _namaOrtuCtrl = TextEditingController();
  final _telpOrtuCtrl = TextEditingController();
  final _alamatOrtuCtrl = TextEditingController();

  int _step = 0;
  String? _jenisKelamin;
  int? _jurusanId;
  String? _hurufKelasDipilih;
  String? _kelasLama; // kelas lama yang formatnya bukan "{kode} {huruf}"
  String? _tahunAjaran;
  int? _gelombangId;
  bool _setuju = false;
  bool _showAkademikError = false;
  bool _showGenderError = false;

  List<JurusanModel> _jurusanList = [];
  List<GelombangModel> _gelombangList = [];
  bool _loadingMaster = true;
  String? _masterError;

  late Map<String, dynamic> _snapshotAwal;

  @override
  void initState() {
    super.initState();
    final p = context.read<ProfilSiswaProvider>().profil;
    if (p != null) {
      _nameCtrl.text = p.name;
      _emailCtrl.text = p.email ?? '';
      _telpCtrl.text = _tanpaKodeNegara(p.telp);
      _alamatCtrl.text = p.alamat ?? '';
      _namaOrtuCtrl.text = p.namaOrtu ?? '';
      _telpOrtuCtrl.text = _tanpaKodeNegara(p.telpOrtu);
      _alamatOrtuCtrl.text = p.alamatOrtu ?? '';
      _jenisKelamin = (p.jenisKelamin == 'L' || p.jenisKelamin == 'P') ? p.jenisKelamin : null;
      _jurusanId = p.jurusan?.id;
      _gelombangId = p.gelombangId;
      _bacaKelas(p.kelas, p.jurusan?.kode);
    }
    _snapshotAwal = _payload();
    _loadMaster();
  }

  @override
  void dispose() {
    for (final c in [
      _nameCtrl,
      _emailCtrl,
      _telpCtrl,
      _alamatCtrl,
      _namaOrtuCtrl,
      _telpOrtuCtrl,
      _alamatOrtuCtrl,
    ]) {
      c.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  // ─── Data & helper ──────────────────────────────────────────────────────

  Future<void> _loadMaster() async {
    setState(() {
      _loadingMaster = true;
      _masterError = null;
    });
    try {
      final results = await Future.wait([_master.getJurusan(), _master.getGelombang()]);
      if (!mounted) return;
      setState(() {
        _jurusanList = results[0] as List<JurusanModel>;
        _gelombangList = results[1] as List<GelombangModel>;
        if (!_jurusanList.any((j) => j.id == _jurusanId)) _jurusanId = null;
        final g = _gelombangList.where((g) => g.id == _gelombangId).firstOrNull;
        if (g == null) {
          _gelombangId = null;
        } else {
          _tahunAjaran = g.tahunAjaran;
        }
      });
    } catch (e) {
      if (mounted) setState(() => _masterError = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loadingMaster = false);
    }
  }

  /// "081234" / "+6281234" / "6281234" → "81234" (ditampilkan setelah +62).
  static String _tanpaKodeNegara(String? telp) {
    var s = (telp ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (s.startsWith('62')) s = s.substring(2);
    if (s.startsWith('0')) s = s.substring(1);
    return s;
  }

  /// Nomor disimpan ke API dengan format lokal "08xxxx".
  static String _keFormatLokal(String input) {
    final digits = _tanpaKodeNegara(input);
    return digits.isEmpty ? '' : '0$digits';
  }

  void _bacaKelas(String? kelas, String? kode) {
    final s = (kelas ?? '').trim();
    if (s.isEmpty) return;
    final m = RegExp(r'^(\S+)\s+([A-D])$').firstMatch(s);
    if (m != null && (kode == null || m.group(1) == kode)) {
      _hurufKelasDipilih = m.group(2);
    } else {
      _kelasLama = s;
    }
  }

  JurusanModel? get _jurusan => _jurusanList.where((j) => j.id == _jurusanId).firstOrNull;

  String? get _kelasText {
    final j = _jurusan;
    if (j != null && _hurufKelasDipilih != null) return '${j.kode ?? j.nama} $_hurufKelasDipilih';
    return _kelasLama;
  }

  List<String> get _daftarTahunAjaran {
    final set = <String>{};
    for (final g in _gelombangList) {
      final t = g.tahunAjaran?.trim();
      if (t != null && t.isNotEmpty) set.add(t);
    }
    final list = set.toList()..sort();
    return list;
  }

  /// Gelombang untuk tahun ajaran terpilih: yang aktif dulu, kalau tidak ada yang terbaru.
  int? _gelombangUntuk(String tahun) {
    final cocok = _gelombangList.where((g) => g.tahunAjaran?.trim() == tahun).toList();
    if (cocok.isEmpty) return null;
    final aktif = cocok.where((g) => g.isActive).toList();
    final pilihan = aktif.isNotEmpty ? aktif : cocok;
    pilihan.sort((a, b) => b.id.compareTo(a.id));
    return pilihan.first.id;
  }

  static String _formatTahun(String? t) => (t ?? '').replaceAll(RegExp(r'\s*/\s*'), ' / ');

  Map<String, dynamic> _payload() => {
    'name': _nameCtrl.text.trim(),
    'email': _emailCtrl.text.trim(),
    'jenis_kelamin': _jenisKelamin,
    'kelas': _kelasText,
    'telp': _keFormatLokal(_telpCtrl.text),
    'alamat': _alamatCtrl.text.trim(),
    'jurusan_id': _jurusanId,
    'gelombang_id': _gelombangId,
    'nama_ortu': _namaOrtuCtrl.text.trim(),
    'telp_ortu': _keFormatLokal(_telpOrtuCtrl.text),
    'alamat_ortu': _alamatOrtuCtrl.text.trim(),
  };

  bool get _adaPerubahan {
    final now = _payload();
    return now.keys.any((k) => now[k] != _snapshotAwal[k]);
  }

  // ─── Navigasi langkah ───────────────────────────────────────────────────

  void _keLangkah(int step) {
    setState(() => _step = step);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  bool _validasiLangkah(int step) {
    switch (step) {
      case 0:
        final okForm = _formKeys[0].currentState?.validate() ?? false;
        setState(() => _showGenderError = _jenisKelamin == null);
        return okForm && _jenisKelamin != null;
      case 1:
        final ok = _tahunAjaran != null && _gelombangId != null && _jurusanId != null && _kelasText != null;
        setState(() => _showAkademikError = !ok);
        return ok;
      case 2:
        return _formKeys[2].currentState?.validate() ?? false;
      default:
        return true;
    }
  }

  void _lanjut() {
    if (!_validasiLangkah(_step)) return;
    _keLangkah(_step + 1);
  }

  Future<void> _submit() async {
    for (var i = 0; i < 3; i++) {
      if (!_cekLangkahTanpaUi(i)) {
        _keLangkah(i);
        WidgetsBinding.instance.addPostFrameCallback((_) => _validasiLangkah(i));
        return;
      }
    }
    if (!_setuju) {
      _snack('Centang pernyataan kebenaran data terlebih dahulu.', error: true);
      return;
    }
    final provider = context.read<ProfilSiswaProvider>();
    final ok = await provider.simpanDanKonfirmasi(_payload());
    if (!mounted) return;
    _snack(
      ok ? 'Profil berhasil dikonfirmasi.' : (provider.errorMessage ?? 'Gagal menyimpan profil.'),
      error: !ok,
    );
    // Jika berhasil, router otomatis redirect ke /home.
  }

  bool _cekLangkahTanpaUi(int step) {
    final emailOk = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(_emailCtrl.text.trim());
    switch (step) {
      case 0:
        return _nameCtrl.text.trim().isNotEmpty &&
            _jenisKelamin != null &&
            _tanpaKodeNegara(_telpCtrl.text).isNotEmpty &&
            emailOk &&
            _alamatCtrl.text.trim().isNotEmpty;
      case 1:
        return _tahunAjaran != null && _gelombangId != null && _jurusanId != null && _kelasText != null;
      case 2:
        return _namaOrtuCtrl.text.trim().isNotEmpty &&
            _tanpaKodeNegara(_telpOrtuCtrl.text).isNotEmpty &&
            _alamatOrtuCtrl.text.trim().isNotEmpty;
      default:
        return true;
    }
  }

  void _snack(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: error ? AppColors.error : AppColors.success),
    );
  }

  /// Keluar akun dari onboarding — tanya dulu kalau ada perubahan belum disimpan.
  Future<void> _keluar() async {
    if (!_adaPerubahan) {
      await context.read<AuthProvider>().logout();
      return;
    }
    final aksi = await showDialog<_AksiKeluar>(
      context: context,
      barrierColor: AppColors.scrim,
      builder: (_) => const _DialogBelumDisimpan(),
    );
    if (!mounted || aksi == null || aksi == _AksiKeluar.tetap) return;
    if (aksi == _AksiKeluar.simpan) {
      final provider = context.read<ProfilSiswaProvider>();
      final ok = await provider.simpanDraft(_payload());
      if (!mounted) return;
      if (!ok) {
        _snack(provider.errorMessage ?? 'Gagal menyimpan perubahan.', error: true);
        return;
      }
    }
    if (mounted) await context.read<AuthProvider>().logout();
  }

  // ─── Bottom sheet pilihan ───────────────────────────────────────────────

  Future<T?> _pilih<T>({
    required String judul,
    required List<T> opsi,
    required String Function(T) label,
    T? terpilih,
    String? hintCari,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.scrim,
      builder: (_) =>
          _SheetPilihan<T>(judul: judul, opsi: opsi, label: label, terpilih: terpilih, hintCari: hintCari),
    );
  }

  Future<void> _pilihTahunAjaran() async {
    final daftar = _daftarTahunAjaran;
    if (daftar.isEmpty) {
      _snack('Data tahun ajaran (gelombang) belum tersedia. Hubungi admin.', error: true);
      return;
    }
    final t = await _pilih<String>(
      judul: 'Pilih Tahun Ajaran',
      opsi: daftar,
      label: _formatTahun,
      terpilih: _tahunAjaran,
    );
    if (t == null) return;
    setState(() {
      _tahunAjaran = t;
      _gelombangId = _gelombangUntuk(t);
    });
  }

  Future<void> _pilihProdi() async {
    final j = await _pilih<JurusanModel>(
      judul: 'Pilih Program Studi',
      opsi: _jurusanList,
      label: (j) => j.nama,
      terpilih: _jurusan,
      hintCari: 'Cari program studi',
    );
    if (j == null || j.id == _jurusanId) return;
    setState(() {
      _jurusanId = j.id;
      _hurufKelasDipilih = null; // kelas ikut kode prodi, pilih ulang
      _kelasLama = null;
    });
  }

  Future<void> _pilihKelas() async {
    final j = _jurusan;
    if (j == null) {
      _snack('Pilih program studi terlebih dahulu.', error: true);
      return;
    }
    final kode = j.kode ?? j.nama;
    final h = await _pilih<String>(
      judul: 'Pilih Kelas',
      opsi: _hurufKelas,
      label: (h) => '$kode $h',
      terpilih: _hurufKelasDipilih,
    );
    if (h == null) return;
    setState(() {
      _hurufKelasDipilih = h;
      _kelasLama = null;
    });
  }

  // ─── Build ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isSaving = context.watch<ProfilSiswaProvider>().isSaving;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_step > 0) {
          _keLangkah(_step - 1);
        } else {
          _keluar();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: SimakinHeaderBar(
          trailing: IconButton(
            tooltip: 'Keluar akun',
            onPressed: isSaving ? null : _keluar,
            icon: const Icon(LucideIcons.logOut, size: 20, color: AppColors.textTertiary),
          ),
        ),
        body: SafeArea(
          top: false,
          child: ListView(
            controller: _scroll,
            padding: const EdgeInsets.only(bottom: AppSpace.s32),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s16, AppSpace.s8, AppSpace.s16, AppSpace.s16),
                child: _Stepper(current: _step, labels: _stepLabels, onTapDone: (i) => _keLangkah(i)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s16),
                child: switch (_step) {
                  0 => _buildDataDiri(),
                  1 => _buildAkademik(),
                  2 => _buildOrangTua(),
                  _ => _buildKonfirmasi(isSaving),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Langkah 1: Data Diri ───────────────────────────────────────────────
  Widget _buildDataDiri() {
    final nis = context.read<ProfilSiswaProvider>().profil?.nis ?? '-';
    return Form(
      key: _formKeys[0],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.s20, bottom: AppSpace.s8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Lengkapi Data Diri', style: AppText.headingSmBold),
                const SizedBox(height: AppSpace.s4),
                Text(
                  'Lengkapi data identitas berikut untuk verifikasi administrasi PKL.',
                  style: AppText.bodyCompact,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.s12),
          _FormCard(
            gap: AppSpace.s16,
            children: [
              _Field(
                label: 'Nama Lengkap',
                wajib: true,
                child: _Input(
                  controller: _nameCtrl,
                  icon: LucideIcons.user,
                  hint: 'Nama sesuai data sekolah',
                  textCapitalization: TextCapitalization.words,
                  validator: (v) => _wajib(v, 'Nama lengkap'),
                ),
              ),
              _Field(
                label: 'NIS (Nomor Induk Siswa)',
                wajib: true,
                child: _InputTerkunci(value: nis),
              ),
              _Field(
                label: 'Jenis Kelamin',
                wajib: true,
                error: _showGenderError && _jenisKelamin == null ? 'Jenis kelamin wajib dipilih' : null,
                child: Row(
                  children: [
                    Expanded(
                      child: _RadioCard(
                        label: 'Laki-laki',
                        selected: _jenisKelamin == 'L',
                        onTap: () => setState(() => _jenisKelamin = 'L'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _RadioCard(
                        label: 'Perempuan',
                        selected: _jenisKelamin == 'P',
                        onTap: () => setState(() => _jenisKelamin = 'P'),
                      ),
                    ),
                  ],
                ),
              ),
              _Field(
                label: 'No. HP / WhatsApp',
                wajib: true,
                child: _Input(
                  controller: _telpCtrl,
                  icon: LucideIcons.smartphone,
                  hint: '812-3456-7890',
                  prefix62: true,
                  keyboardType: TextInputType.phone,
                  validator: (v) => _tanpaKodeNegara(v).isEmpty ? 'No. HP wajib diisi' : null,
                ),
              ),
              _Field(
                label: 'Email Aktif',
                wajib: true,
                child: _Input(
                  controller: _emailCtrl,
                  icon: LucideIcons.mail,
                  hint: 'nama@email.com',
                  keyboardType: TextInputType.emailAddress,
                  textStyle: AppText.bodyCompactMedium,
                  validator: (v) {
                    final s = v?.trim() ?? '';
                    if (s.isEmpty) return 'Email wajib diisi';
                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s)) return 'Format email tidak valid';
                    return null;
                  },
                ),
              ),
              _Field(
                label: 'Alamat Domisili',
                wajib: true,
                child: _Input(
                  controller: _alamatCtrl,
                  icon: LucideIcons.mapPin,
                  hint: 'Alamat tempat tinggal saat ini',
                  maxLines: 3,
                  textStyle: AppText.bodyCompactMedium,
                  validator: (v) => _wajib(v, 'Alamat'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s24),
          _PrimaryButton(label: 'Lanjut ke Data Akademik', onPressed: _lanjut),
        ],
      ),
    );
  }

  // ─── Langkah 2: Data Akademik ───────────────────────────────────────────
  Widget _buildAkademik() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpace.s16),
        Text('Data Akademik', style: AppText.headingSmSemibold),
        const SizedBox(height: AppSpace.s6),
        Text(
          'Lengkapi informasi akademik dan kompetensi keahlian Anda.',
          style: AppText.bodySm.copyWith(color: AppColors.textTertiary),
        ),
        const SizedBox(height: AppSpace.s16),
        const _InfoNotice(
          icon: LucideIcons.info,
          text:
              'Data akademik terintegrasi langsung dengan database Hubin & Kurikulum SMK Negeri 1 Magelang.',
        ),
        const SizedBox(height: AppSpace.s16),
        if (_loadingMaster)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpace.s32),
            child: Center(child: CircularProgressIndicator(color: AppColors.brand)),
          )
        else if (_masterError != null)
          _ErrorBox(message: 'Gagal memuat data akademik: $_masterError', onRetry: _loadMaster)
        else
          Container(
            padding: const EdgeInsets.all(AppSpace.s20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(AppRadius.xl),
              boxShadow: const [BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 1)],
            ),
            child: Column(
              children: [
                _Field(
                  label: 'Tahun Ajaran',
                  wajib: true,
                  error: _showAkademikError && _gelombangId == null ? 'Tahun ajaran wajib dipilih' : null,
                  child: _SelectBox(
                    icon: LucideIcons.calendar,
                    value: _tahunAjaran == null ? null : _formatTahun(_tahunAjaran),
                    placeholder: 'Pilih tahun ajaran',
                    onTap: _pilihTahunAjaran,
                  ),
                ),
                const SizedBox(height: AppSpace.s20),
                _Field(
                  label: 'Program Studi',
                  wajib: true,
                  error: _showAkademikError && _jurusanId == null ? 'Program studi wajib dipilih' : null,
                  child: _SelectBox(
                    icon: LucideIcons.graduationCap,
                    value: _jurusan?.nama,
                    placeholder: 'Pilih program studi',
                    onTap: _pilihProdi,
                  ),
                ),
                const SizedBox(height: AppSpace.s20),
                _Field(
                  label: 'Kelas',
                  wajib: true,
                  error: _showAkademikError && _kelasText == null ? 'Kelas wajib dipilih' : null,
                  child: _SelectBox(
                    icon: LucideIcons.bookOpen,
                    value: _kelasText,
                    placeholder: _jurusan == null ? 'Pilih program studi dulu' : 'Pilih kelas',
                    onTap: _pilihKelas,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: AppSpace.s24),
        _PrimaryButton(
          label: 'Lanjut ke Data Orang Tua',
          onPressed: (_loadingMaster || _masterError != null) ? null : _lanjut,
        ),
      ],
    );
  }

  // ─── Langkah 3: Data Orang Tua ──────────────────────────────────────────
  Widget _buildOrangTua() {
    return Form(
      key: _formKeys[2],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpace.s16),
          Text('Data Orang Tua', style: AppText.headingSmSemibold),
          const SizedBox(height: AppSpace.s6),
          Text(
            'Lengkapi informasi kontak dan domisili orang tua atau wali siswa.',
            style: AppText.bodySm.copyWith(color: AppColors.textTertiary),
          ),
          const SizedBox(height: AppSpace.s16),
          Container(
            padding: const EdgeInsets.all(AppSpace.s16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.brandMuted.withValues(alpha: 0.8)),
              borderRadius: BorderRadius.circular(AppRadius.xl),
              boxShadow: const [BoxShadow(color: Color(0x0F2563EB), offset: Offset(0, 2), blurRadius: 6)],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.brandSubtle,
                    border: Border.all(color: AppColors.brandMuted),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: const Icon(LucideIcons.shieldCheck, size: 20, color: AppColors.brand),
                ),
                const SizedBox(width: AppSpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Data Orang Tua / Wali', style: AppText.bodyMdSemibold),
                      const SizedBox(height: AppSpace.s2),
                      Text(
                        'Informasi kontak darurat dan perizinan PKL resmi dari pihak keluarga.',
                        style: AppText.bodySm,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.s16),
          _FormCard(
            gap: 14,
            children: [
              Container(
                padding: const EdgeInsets.only(bottom: 5),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.borderSubtle)),
                ),
                child: Row(
                  children: [
                    const IconBubble(icon: LucideIcons.user, size: 28, iconSize: 16, radius: AppRadius.md),
                    const SizedBox(width: AppSpace.s8),
                    Text('DATA ORANG TUA / WALI', style: AppText.bodyMdSemibold),
                  ],
                ),
              ),
              _Field(
                label: 'Nama Lengkap',
                child: _Input(
                  controller: _namaOrtuCtrl,
                  icon: LucideIcons.user,
                  iconSize: 16,
                  hint: 'Nama orang tua / wali',
                  textCapitalization: TextCapitalization.words,
                  validator: (v) => _wajib(v, 'Nama orang tua / wali'),
                ),
              ),
              _Field(
                label: 'No. HP / WhatsApp',
                child: _Input(
                  controller: _telpOrtuCtrl,
                  icon: LucideIcons.phone,
                  iconSize: 16,
                  hint: '813-9876-5432',
                  prefix62: true,
                  keyboardType: TextInputType.phone,
                  validator: (v) => _tanpaKodeNegara(v).isEmpty ? 'No. HP orang tua wajib diisi' : null,
                ),
              ),
              _Field(
                label: 'Alamat Domisili',
                child: _Input(
                  controller: _alamatOrtuCtrl,
                  icon: LucideIcons.mapPin,
                  iconSize: 16,
                  hint: 'Alamat orang tua / wali',
                  validator: (v) => _wajib(v, 'Alamat orang tua / wali'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s24),
          _PrimaryButton(
            label: 'Lanjut ke Konfirmasi Data',
            textStyle: AppText.titleMd.copyWith(color: AppColors.textOnBrand, letterSpacing: -0.32),
            onPressed: _lanjut,
          ),
        ],
      ),
    );
  }

  // ─── Langkah 4: Konfirmasi ──────────────────────────────────────────────
  Widget _buildKonfirmasi(bool isSaving) {
    final p = context.read<ProfilSiswaProvider>().profil;
    // NISN belum dikirim GET /siswa/me, jadi baris ini hanya menampilkan NIS.
    final nis = (p?.nis ?? '').isEmpty ? '-' : p!.nis!;
    String telp(String s) => _tanpaKodeNegara(s).isEmpty ? '-' : '+62 ${_tanpaKodeNegara(s)}';
    String isi(String s) => s.trim().isEmpty ? '-' : s.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpace.s8),
        Text('Konfirmasi Data', style: AppText.headingMdBold),
        const SizedBox(height: 3),
        Text(
          'Periksa kembali kelengkapan seluruh data sebelum menyelesaikan pendaftaran dan masuk ke aplikasi.',
          style: AppText.bodyMd.copyWith(color: AppColors.textTertiary),
        ),
        const SizedBox(height: AppSpace.s16),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: AppColors.brandSubtle.withValues(alpha: 0.7),
            border: Border.all(color: AppColors.brandMuted),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadow.xs,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.brand,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: const Icon(LucideIcons.shieldCheck, size: 20, color: AppColors.textOnBrand),
              ),
              const SizedBox(width: AppSpace.s12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpace.s2),
                  child: Text(
                    'Pastikan seluruh data diri, akademik, dan orang tua/wali telah sesuai untuk keperluan administrasi dan perizinan PKL SMK Negeri 1 Magelang.',
                    style: AppText.bodySmMedium.copyWith(color: AppColors.brandInk),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s20),
        _ReviewCard(
          icon: LucideIcons.user,
          title: 'Data Diri',
          onUbah: () => _keLangkah(0),
          rows: [
            _ReviewRow('Nama Lengkap', isi(_nameCtrl.text), bold: true),
            _ReviewRow('NIS', nis),
            _ReviewRow(
              'Jenis Kelamin',
              _jenisKelamin == 'L' ? 'Laki-laki' : (_jenisKelamin == 'P' ? 'Perempuan' : '-'),
            ),
            _ReviewRow('No. HP / WhatsApp', telp(_telpCtrl.text)),
            _ReviewRow('Email', isi(_emailCtrl.text), brand: true),
            _ReviewRow('Alamat', isi(_alamatCtrl.text), divider: true),
          ],
        ),
        const SizedBox(height: AppSpace.s16),
        _ReviewCard(
          icon: LucideIcons.graduationCap,
          title: 'Data Akademik',
          onUbah: () => _keLangkah(1),
          rows: [
            _ReviewRow('Kelas', _kelasText ?? '-', bold: true),
            _ReviewRow('Program Studi', _jurusan?.nama ?? '-'),
            _ReviewRow('Tahun Ajaran', _tahunAjaran == null ? '-' : _formatTahun(_tahunAjaran)),
          ],
        ),
        const SizedBox(height: AppSpace.s16),
        _ReviewCard(
          icon: LucideIcons.users,
          title: 'Data Orang Tua / Wali',
          onUbah: () => _keLangkah(2),
          gap: AppSpace.s4,
          rows: [
            _ReviewRow('Nama', isi(_namaOrtuCtrl.text), bold: true, kecil: true),
            _ReviewRow('No. HP / WhatsApp', telp(_telpOrtuCtrl.text)),
            _ReviewRow('Alamat', isi(_alamatOrtuCtrl.text)),
          ],
        ),
        const SizedBox(height: AppSpace.s20),
        GestureDetector(
          onTap: () => setState(() => _setuju = !_setuju),
          child: Container(
            padding: const EdgeInsets.all(AppSpace.s16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.borderSubtle),
              borderRadius: BorderRadius.circular(AppRadius.xl),
              boxShadow: const [BoxShadow(color: Color(0x0A000000), offset: Offset(0, 2), blurRadius: 4)],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: AppSpace.s2),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: _setuju ? AppColors.brand : AppColors.surface,
                      border: Border.all(color: _setuju ? AppColors.brand : AppColors.borderStrong),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: _setuju
                        ? const Icon(LucideIcons.check, size: 14, color: AppColors.textOnBrand)
                        : null,
                  ),
                ),
                const SizedBox(width: AppSpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Saya memastikan data yang saya isi sudah benar dan dapat dipertanggungjawabkan.',
                        style: AppText.labelMdMedium,
                      ),
                      const SizedBox(height: AppSpace.s4),
                      Text(
                        'Data yang telah dikonfirmasi akan disinkronkan ke sistem Hubin & Pokja PKL SMK Negeri 1 Magelang.',
                        style: AppText.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpace.s24),
        _PrimaryButton(
          label: isSaving ? 'Menyimpan...' : 'Simpan & Masuk ke Beranda',
          leadingIcon: LucideIcons.save,
          loading: isSaving,
          onPressed: isSaving ? null : _submit,
        ),
      ],
    );
  }

  static String? _wajib(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? '$label wajib diisi' : null;
}

// ═══════════════════════════════════════════════════════════════════════════
// Komponen lokal onboarding (sesuai Figma)
// ═══════════════════════════════════════════════════════════════════════════

/// Siswa/Stepper — pill per langkah + progress bar.
class _Stepper extends StatelessWidget {
  final int current;
  final List<String> labels;
  final ValueChanged<int> onTapDone;
  const _Stepper({required this.current, required this.labels, required this.onTapDone});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 38.5,
          // Pill tidak dipotong; kalau layar sempit seluruh baris diperkecil.
          child: LayoutBuilder(
            builder: (context, c) => FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: c.maxWidth),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (var i = 0; i < labels.length; i++) ...[
                      if (i > 0) const SizedBox(width: AppSpace.s4),
                      _pill(i),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: LinearProgressIndicator(
            value: (current + 1) / labels.length,
            minHeight: 4,
            backgroundColor: AppColors.surfaceMuted,
            color: AppColors.brand,
          ),
        ),
      ],
    );
  }

  Widget _pill(int i) {
    final done = i < current;
    final active = i == current;
    final Widget prefix;
    if (done) {
      prefix = const Icon(LucideIcons.circleCheck, size: 14, color: AppColors.success);
    } else {
      prefix = Container(
        width: 16,
        height: 16,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? AppColors.surface : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Text(
          '${i + 1}',
          style: AppText.labelSmBold.copyWith(color: active ? AppColors.brand : AppColors.textPlaceholder),
        ),
      );
    }
    final labelColor = done
        ? AppColors.success
        : (active ? AppColors.textOnBrand : AppColors.textPlaceholder);
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s6),
      decoration: BoxDecoration(
        color: done ? AppColors.successLight : (active ? AppColors.brand : AppColors.surfaceSubtle),
        border: done ? Border.all(color: AppColors.successBorder) : null,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          prefix,
          const SizedBox(width: 3),
          Text(
            labels[i],
            maxLines: 1,
            style: AppText.captionSemibold.copyWith(color: labelColor, height: 16.5 / 11),
          ),
        ],
      ),
    );
    return done ? GestureDetector(onTap: () => onTapDone(i), child: pill) : pill;
  }
}

class _FormCard extends StatelessWidget {
  final List<Widget> children;
  final double gap;
  const _FormCard({required this.children, required this.gap});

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) SizedBox(height: gap), children[i]],
        ],
      ),
    );
  }
}

/// Label + tanda wajib (*) + isi field + pesan error opsional.
class _Field extends StatelessWidget {
  final String label;
  final bool wajib;
  final Widget child;
  final String? error;
  const _Field({required this.label, required this.child, this.wajib = false, this.error});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(label, style: AppText.labelMdSemibold),
            if (wajib) ...[
              const SizedBox(width: AppSpace.s4),
              Text('*', style: AppText.captionSemibold.copyWith(color: AppColors.error)),
            ],
          ],
        ),
        const SizedBox(height: AppSpace.s6),
        child,
        if (error != null) ...[
          const SizedBox(height: AppSpace.s4),
          Text(error!, style: AppText.caption.copyWith(color: AppColors.error)),
        ],
      ],
    );
  }
}

InputDecoration _decoration({
  required IconData icon,
  required String hint,
  double iconSize = 20,
  bool prefix62 = false,
  bool locked = false,
}) {
  OutlineInputBorder b(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadius.lg),
    borderSide: BorderSide(color: c, width: w),
  );
  return InputDecoration(
    hintText: hint,
    hintStyle: AppText.bodyMd.copyWith(color: AppColors.textPlaceholder),
    isDense: true,
    filled: true,
    fillColor: locked ? AppColors.surfaceSubtle.withValues(alpha: 0.7) : AppColors.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
    prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
    prefixIcon: Padding(
      padding: EdgeInsets.only(left: 14, right: iconSize == 20 ? 11 : 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize, color: AppColors.textTertiary),
          if (prefix62) ...[
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.only(right: 9),
              decoration: const BoxDecoration(
                border: Border(right: BorderSide(color: AppColors.border)),
              ),
              child: Text('+62', style: AppText.bodySmSemibold.copyWith(color: AppColors.textStrong)),
            ),
          ],
        ],
      ),
    ),
    border: b(AppColors.borderStrong),
    enabledBorder: b(locked ? AppColors.border : AppColors.borderStrong),
    disabledBorder: b(AppColors.border),
    focusedBorder: b(AppColors.brand, 1.5),
    errorBorder: b(AppColors.error),
    focusedErrorBorder: b(AppColors.error, 1.5),
    errorStyle: AppText.caption.copyWith(color: AppColors.error),
  );
}

class _Input extends StatelessWidget {
  final TextEditingController controller;
  final IconData icon;
  final String hint;
  final double iconSize;
  final bool prefix62;
  final int maxLines;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final TextStyle? textStyle;
  final String? Function(String?)? validator;

  const _Input({
    required this.controller,
    required this.icon,
    required this.hint,
    this.iconSize = 20,
    this.prefix62 = false,
    this.maxLines = 1,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.textStyle,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      minLines: maxLines > 1 ? 2 : 1,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      inputFormatters: prefix62 ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9\- ]'))] : null,
      style: textStyle ?? AppText.bodyMdMedium,
      decoration: _decoration(icon: icon, hint: hint, iconSize: iconSize, prefix62: prefix62),
      validator: validator,
    );
  }
}

class _InputTerkunci extends StatelessWidget {
  final String value;
  const _InputTerkunci({required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle.withValues(alpha: 0.7),
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.creditCard, size: 20, color: AppColors.textTertiary),
          const SizedBox(width: 11),
          Expanded(
            child: Text(value, style: AppText.bodyMdSemibold.copyWith(color: AppColors.textStrong)),
          ),
          const Icon(LucideIcons.lock, size: 16, color: AppColors.textPlaceholder),
        ],
      ),
    );
  }
}

class _RadioCard extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _RadioCard({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 44,
        decoration: BoxDecoration(
          color: selected ? AppColors.brandSubtle : AppColors.surface,
          border: Border.all(color: selected ? AppColors.brand : AppColors.borderStrong),
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 16,
              height: 16,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.brand : AppColors.borderStrong,
                  width: selected ? 1.5 : 1,
                ),
              ),
              child: selected
                  ? Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(color: AppColors.brand, shape: BoxShape.circle),
                    )
                  : null,
            ),
            const SizedBox(width: AppSpace.s8),
            Text(
              label,
              style: AppText.bodyCompactMedium.copyWith(
                color: selected ? AppColors.brand : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tombol pemicu bottom sheet (Tahun Ajaran / Program Studi / Kelas).
class _SelectBox extends StatelessWidget {
  final IconData icon;
  final String? value;
  final String placeholder;
  final VoidCallback onTap;
  const _SelectBox({required this.icon, required this.value, required this.placeholder, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.borderStrong),
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Row(
          children: [
            SizedBox(width: 32, height: 32, child: Icon(icon, size: 16, color: AppColors.brand)),
            const SizedBox(width: AppSpace.s12),
            Expanded(
              child: Text(
                value ?? placeholder,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: value == null
                    ? AppText.bodyMd.copyWith(color: AppColors.textPlaceholder)
                    : AppText.bodyMdSemibold,
              ),
            ),
            const SizedBox(width: AppSpace.s8),
            const Icon(LucideIcons.chevronDown, size: 16, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}

class _InfoNotice extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoNotice({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 23),
      decoration: BoxDecoration(
        color: AppColors.brandSubtle.withValues(alpha: 0.7),
        border: Border.all(color: AppColors.brandBorder.withValues(alpha: 0.7)),
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.s2),
            child: Icon(icon, size: 20, color: AppColors.brandHover),
          ),
          const SizedBox(width: AppSpace.s12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 39.72),
              child: Text(text, style: AppText.caption.copyWith(color: AppColors.brandHover)),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorBox({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.s12),
      decoration: BoxDecoration(
        color: AppColors.errorLight,
        border: Border.all(color: AppColors.errorBorder),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.circleAlert, size: 18, color: AppColors.error),
          const SizedBox(width: AppSpace.s8),
          Expanded(
            child: Text(message, style: AppText.bodySm.copyWith(color: AppColors.error)),
          ),
          TextButton(onPressed: onRetry, child: const Text('Coba lagi')),
        ],
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? leadingIcon;
  final bool loading;
  final TextStyle? textStyle;
  const _PrimaryButton({
    required this.label,
    required this.onPressed,
    this.leadingIcon,
    this.loading = false,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: const [
          BoxShadow(color: Color(0x403B82F6), offset: Offset(0, 4), blurRadius: 6, spreadRadius: -1),
          BoxShadow(color: Color(0x403B82F6), offset: Offset(0, 2), blurRadius: 4, spreadRadius: -2),
        ],
      ),
      child: SizedBox(
        height: 48,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            disabledBackgroundColor: AppColors.brand.withValues(alpha: 0.6),
            disabledForegroundColor: AppColors.textOnBrand,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (loading)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textOnBrand),
                )
              else if (leadingIcon != null)
                Icon(leadingIcon, size: 19.2, color: AppColors.textOnBrand),
              if (loading || leadingIcon != null) const SizedBox(width: AppSpace.s8),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: textStyle ?? AppText.bodyMdSemibold.copyWith(color: AppColors.textOnBrand),
                ),
              ),
              if (leadingIcon == null && !loading) ...[
                const SizedBox(width: AppSpace.s8),
                const Icon(LucideIcons.arrowRight, size: 19.2, color: AppColors.textOnBrand),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewRow {
  final String label;
  final String value;
  final bool bold;
  final bool brand;
  final bool divider;
  final bool kecil;
  const _ReviewRow(
    this.label,
    this.value, {
    this.bold = false,
    this.brand = false,
    this.divider = false,
    this.kecil = false,
  });
}

class _ReviewCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onUbah;
  final List<_ReviewRow> rows;
  final double gap;
  const _ReviewCard({
    required this.icon,
    required this.title,
    required this.onUbah,
    required this.rows,
    this.gap = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.borderSubtle),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: const [BoxShadow(color: Color(0x0A000000), offset: Offset(0, 2), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(AppSpace.s16, AppSpace.s12, AppSpace.s16, 13),
            decoration: BoxDecoration(
              color: AppColors.canvas.withValues(alpha: 0.7),
              border: const Border(bottom: BorderSide(color: AppColors.borderSubtle)),
            ),
            child: Row(
              children: [
                IconBubble(
                  icon: icon,
                  size: 28,
                  iconSize: 16,
                  radius: AppRadius.md,
                  background: AppColors.brandMuted,
                ),
                const SizedBox(width: AppSpace.s10),
                Expanded(child: Text(title, style: AppText.bodyMdSemibold)),
                InkWell(
                  onTap: onUbah,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s10, vertical: AppSpace.s4),
                    child: Row(
                      children: [
                        const Icon(LucideIcons.pencil, size: 14, color: AppColors.brand),
                        const SizedBox(width: AppSpace.s4),
                        Text('Ubah', style: AppText.labelMdSemibold.copyWith(color: AppColors.brand)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpace.s16),
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[if (i > 0) SizedBox(height: gap), _row(rows[i])],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(_ReviewRow r) {
    final labelStyle = r.kecil
        ? AppText.captionSemibold.copyWith(color: AppColors.textPlaceholder)
        : AppText.labelMdMedium.copyWith(color: AppColors.textTertiary);
    final valueStyle = (r.bold ? AppText.labelMdSemibold : AppText.labelMdMedium).copyWith(
      color: r.brand ? AppColors.brand : AppColors.textPrimary,
    );
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(r.label, style: labelStyle),
        const SizedBox(width: AppSpace.s12),
        Expanded(
          child: Text(
            r.value,
            textAlign: TextAlign.right,
            maxLines: r.brand ? 1 : 3,
            overflow: TextOverflow.ellipsis,
            style: valueStyle,
          ),
        ),
      ],
    );
    if (!r.divider) return row;
    return Container(
      padding: const EdgeInsets.only(top: 5),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.borderSubtle)),
      ),
      child: row,
    );
  }
}

/// Dropdown bottom sheet (Pilih Tahun Ajaran / Program Studi / Kelas).
class _SheetPilihan<T> extends StatefulWidget {
  final String judul;
  final List<T> opsi;
  final String Function(T) label;
  final T? terpilih;
  final String? hintCari;
  const _SheetPilihan({
    required this.judul,
    required this.opsi,
    required this.label,
    this.terpilih,
    this.hintCari,
  });

  @override
  State<_SheetPilihan<T>> createState() => _SheetPilihanState<T>();
}

class _SheetPilihanState<T> extends State<_SheetPilihan<T>> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final list = q.isEmpty
        ? widget.opsi
        : widget.opsi.where((o) => widget.label(o).toLowerCase().contains(q)).toList();
    final maxH = MediaQuery.sizeOf(context).height * 0.75;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: maxH),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
        ),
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
                Expanded(child: Text(widget.judul, style: AppText.titleMd.copyWith(height: 1.5))),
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
            if (widget.hintCari != null) ...[
              SizedBox(
                height: 44,
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  style: AppText.bodySm.copyWith(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: widget.hintCari,
                    hintStyle: AppText.bodySm.copyWith(color: AppColors.textPlaceholder),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                    prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(left: 14, right: AppSpace.s8),
                      child: Icon(LucideIcons.search, size: 16, color: AppColors.textPlaceholder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      borderSide: const BorderSide(color: AppColors.brand, width: 1.5),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.s4),
            ],
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.s24),
                child: Center(
                  child: Column(
                    children: [
                      const Icon(LucideIcons.search, size: 24, color: AppColors.textPlaceholder),
                      const SizedBox(height: AppSpace.s8),
                      Text('Tidak ada hasil', style: AppText.bodyCompactSemibold),
                      const SizedBox(height: AppSpace.s2),
                      Text('Coba kata kunci lain.', style: AppText.caption),
                    ],
                  ),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: AppSpace.s4),
                  itemBuilder: (_, i) {
                    final o = list[i];
                    final sel = o == widget.terpilih;
                    return InkWell(
                      onTap: () => Navigator.pop(context, o),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: sel ? AppColors.brandSubtle : Colors.transparent,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.label(o),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: sel
                                    ? AppText.bodyMdSemibold.copyWith(color: AppColors.brand)
                                    : AppText.bodyMd,
                              ),
                            ),
                            if (sel) const Icon(LucideIcons.circleCheck, size: 20, color: AppColors.brand),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

enum _AksiKeluar { simpan, tetap, buang }

/// Dialog / Belum Disimpan (Mobile).
class _DialogBelumDisimpan extends StatelessWidget {
  const _DialogBelumDisimpan();

  @override
  Widget build(BuildContext context) {
    Widget tombol(String label, _AksiKeluar aksi, Color bg, Color fg, {Color? border}) => SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: () => Navigator.pop(context, aksi),
        style: TextButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s16, vertical: AppSpace.s10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            side: border != null ? BorderSide(color: border) : BorderSide.none,
          ),
        ),
        child: Text(label, style: AppText.bodyMdSemibold.copyWith(color: fg)),
      ),
    );

    return Dialog(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 326),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.accentSubtle,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(LucideIcons.circleAlert, size: 24, color: AppColors.warning),
              ),
              const SizedBox(height: AppSpace.s16),
              Text('Perubahan belum disimpan', style: AppText.titleMd.copyWith(letterSpacing: -0.32)),
              const SizedBox(height: AppSpace.s6),
              Text(
                'Kalau keluar sekarang, perubahan di halaman ini akan hilang. Simpan dulu supaya tidak ikut hilang.',
                style: AppText.bodyMd.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpace.s16),
              tombol('Simpan & Keluar', _AksiKeluar.simpan, AppColors.brand, AppColors.textOnBrand),
              const SizedBox(height: AppSpace.s8),
              tombol(
                'Tetap di Halaman',
                _AksiKeluar.tetap,
                AppColors.surface,
                AppColors.textPrimary,
                border: AppColors.border,
              ),
              const SizedBox(height: AppSpace.s8),
              tombol('Buang Perubahan', _AksiKeluar.buang, AppColors.dangerSolid, AppColors.textOnBrand),
            ],
          ),
        ),
      ),
    );
  }
}
