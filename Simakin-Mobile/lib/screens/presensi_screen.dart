import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../providers/presensi_provider.dart';
import '../models/presensi_model.dart';
import '../services/presensi_service.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_ui.dart';

/// PresensiScreen — Screen utama Presensi Harian PKL.
///
/// Menampilkan:
/// - Header info presensi hari ini (tanggal + shift kerja)
/// - Pilihan status kehadiran: Hadir / Izin / Sakit / Libur
/// - Form dinamis sesuai status yang dipilih:
///   • Hadir  → foto selfie (kamera) + lokasi GPS
///   • Izin   → upload surat izin PKL + alasan
///   • Sakit  → upload surat dokter + keluhan
///   • Libur  → keterangan (wajib di API)
/// - Tombol submit presensi → POST /api/absensi lewat [PresensiProvider].
///
/// Presensi hanya sekali sehari (jam masuk dicatat server).
class PresensiScreen extends StatefulWidget {
  const PresensiScreen({super.key});

  @override
  State<PresensiScreen> createState() => _PresensiScreenState();
}

class _PresensiScreenState extends State<PresensiScreen> {
  // ─── Form State ─────────────────────────────────────────────────────────────
  String _selectedStatus = 'hadir'; // default
  UploadFile? _foto; // foto selfie (bytes) untuk status hadir
  UploadFile? _berkas; // surat izin / sakit
  final TextEditingController _keteranganController = TextEditingController();

  bool get _hasFoto => _foto != null;
  bool get _hasSuratFile => _berkas != null;
  String? get _suratFileName => _berkas?.filename;

  // Lokasi GPS (geolocator)
  double? _lat;
  double? _lng;
  bool _gpsLoading = false;
  String? _gpsError;

  // Validasi
  bool _showValidationError = false;

  static const int _maxUploadBytes = 5 * 1024 * 1024; // batas API: 5MB
  static const int _maxKeterangan = 250; // penghitung 0/250 sesuai desain

  CameraDevice _kamera = CameraDevice.front; // tombol "Putar Kamera"

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PresensiProvider>().loadPresensi();
      _ambilLokasi();
    });
  }

  @override
  void dispose() {
    _keteranganController.dispose();
    super.dispose();
  }

  // ─── Helpers ────────────────────────────────────────────────────────────────

  String get _todayFormatted {
    final now = DateTime.now();
    const bulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'];
    const hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    return '${hari[now.weekday - 1]}, ${now.day} ${bulan[now.month - 1]} ${now.year}';
  }

  bool get _isFormValid {
    final adaKeterangan = _keteranganController.text.trim().isNotEmpty;
    if (_selectedStatus == 'hadir') return _hasFoto && _lat != null;
    if (_selectedStatus == 'izin' || _selectedStatus == 'sakit') {
      return _hasSuratFile && adaKeterangan;
    }
    // libur: API mewajibkan keterangan
    return adaKeterangan;
  }

  // ─── Actions ────────────────────────────────────────────────────────────────

  void _snack(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.poppins(fontSize: 13)),
        backgroundColor: error ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: Duration(seconds: error ? 4 : 2),
      ),
    );
  }

  /// Ambil lokasi GPS sekarang (minta izin jika perlu).
  Future<void> _ambilLokasi() async {
    setState(() {
      _gpsLoading = true;
      _gpsError = null;
    });
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw Exception('GPS / layanan lokasi belum aktif.');
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        throw Exception('Izin lokasi ditolak. Aktifkan izin lokasi untuk presensi.');
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      if (!mounted) return;
      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _gpsError = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _gpsLoading = false);
    }
  }

  /// Ambil foto selfie dari kamera (di web: ambil/pilih gambar).
  Future<void> _ambilFoto() async {
    try {
      final x = await ImagePicker().pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: _kamera,
        maxWidth: 1080,
        imageQuality: 70,
      );
      if (x == null) return;
      final bytes = await x.readAsBytes();
      if (bytes.length > _maxUploadBytes) {
        _snack('Ukuran foto maksimal 5MB.', error: true);
        return;
      }
      final name = x.name.toLowerCase().endsWith('.png')
          ? x.name
          : 'selfie_${DateTime.now().millisecondsSinceEpoch}.jpg';
      setState(() => _foto = UploadFile(bytes, name));
      _snack('Foto selfie berhasil diambil ✓');
    } catch (e) {
      _snack('Gagal membuka kamera: $e', error: true);
    }
  }

  /// Pilih surat izin / sakit (pdf, jpg, png maks. 5MB).
  Future<void> _pilihBerkas() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
        withData: true,
      );
      final file = result?.files.firstOrNull;
      if (file == null || file.bytes == null) return;
      if (file.size > _maxUploadBytes) {
        _snack('Ukuran berkas maksimal 5MB.', error: true);
        return;
      }
      setState(() => _berkas = UploadFile(file.bytes!, file.name));
    } catch (e) {
      _snack('Gagal memilih berkas: $e', error: true);
    }
  }

  Future<void> _submit() async {
    if (!_isFormValid) {
      setState(() => _showValidationError = true);
      if (_selectedStatus == 'hadir' && _lat == null) {
        _snack(_gpsError ?? 'Lokasi GPS belum didapat.', error: true);
      }
      return;
    }
    setState(() => _showValidationError = false);

    final provider = context.read<PresensiProvider>();
    final keterangan = _keteranganController.text.trim();
    final success = await provider.submitPresensi(
      statusKehadiran: _selectedStatus,
      foto: _selectedStatus == 'hadir' ? _foto : null,
      berkas: (_selectedStatus == 'izin' || _selectedStatus == 'sakit') ? _berkas : null,
      keterangan: keterangan.isEmpty ? null : keterangan,
      latitude: _lat,
      longitude: _lng,
    );

    if (!mounted) return;
    if (success) {
      _showSuccessDialog();
    } else {
      _snack(provider.errorMessage ?? 'Gagal mengirim presensi.', error: true);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(color: AppColors.successLight, shape: BoxShape.circle),
                child: const Icon(LucideIcons.circleCheck, color: AppColors.success, size: 44),
              ),
              const SizedBox(height: 16),
              Text(
                'Presensi Terkirim!',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Presensi harian kamu hari ini berhasil dicatat. Tetap semangat PKL-nya! 💪',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary, height: 1.5),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    elevation: 0,
                  ),
                  child: Text(
                    'Oke, Tutup',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Consumer<PresensiProvider>(
      builder: (context, provider, _) {
        // Jika sudah presensi hari ini, tampilkan halaman konfirmasi
        if (provider.sudahPresensiHariIni) {
          return _buildSudahPresensiView(provider.presensiHariIni!);
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: _buildAppBar(),
          body: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(onRefresh: provider.loadPresensi, child: _buildForm(provider)),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return PageAppBar(title: 'Presensi Harian');
  }

  Widget _buildForm(PresensiProvider provider) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (provider.errorMessage != null && !provider.isSubmitting) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.errorLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
              ),
              child: Text(
                provider.errorMessage!,
                style: GoogleFonts.poppins(fontSize: 12, color: AppColors.error),
              ),
            ),
            const SizedBox(height: 12),
          ],
          // 1. Info Card Presensi Hari Ini
          _buildInfoCard(provider),
          const SizedBox(height: 16),

          // 2. Status Kehadiran
          _buildStatusKehadiranSection(),
          const SizedBox(height: 16),

          // 3. Konten dinamis sesuai status
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero).animate(animation),
                child: child,
              ),
            ),
            child: _buildDynamicContent(),
          ),
          const SizedBox(height: 24),

          // 4. Tombol Submit
          _buildSubmitButton(provider),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // ── Kartu "Presensi Hari Ini" (Figma 458:41579) ──────────────────────────

  Widget _buildInfoCard(PresensiProvider provider) {
    return _FigmaCard(
      gap: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.only(bottom: 11),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.borderSubtle)),
            ),
            child: Row(
              children: [
                const _IconTile(icon: LucideIcons.calendar, size: 32, iconSize: 16),
                const SizedBox(width: AppSpace.s10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Presensi Hari Ini', style: AppText.titleMdBold.copyWith(letterSpacing: -0.32)),
                      const SizedBox(height: AppSpace.s2),
                      // Info jam buka sesuai desain; API belum membatasi jam presensi.
                      Text(
                        'Dibuka 07.00 – 11.00 WIB, sekali sehari',
                        style: AppText.caption.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildInfoField(
                  icon: LucideIcons.calendarDays,
                  iconSize: 16,
                  label: 'Tanggal',
                  value: _todayFormatted,
                ),
              ),
              const SizedBox(width: AppSpace.s12),
              Expanded(
                child: _buildInfoField(
                  icon: LucideIcons.clock,
                  iconSize: 12,
                  label: 'Shift Kerja',
                  value: provider.shiftLabel,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoField({
    required IconData icon,
    required double iconSize,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: iconSize, color: AppColors.textTertiary),
              const SizedBox(width: AppSpace.s4),
              Text(label, style: AppText.captionMedium.copyWith(color: AppColors.textTertiary)),
            ],
          ),
          const SizedBox(height: AppSpace.s4),
          Text(value, style: AppText.bodySmSemibold),
        ],
      ),
    );
  }

  // ── Status Kehadiran (Siswa/Attendance Chip Group) ───────────────────────

  Widget _buildStatusKehadiranSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
          child: Row(
            children: [
              Text('Status Kehadiran', style: AppText.bodyMdSemibold.copyWith(color: AppColors.textSlate800)),
              const SizedBox(width: AppSpace.s4),
              Text('*Wajib', style: AppText.bodyMdSemibold.copyWith(color: AppColors.error)),
              const Spacer(),
              Text('Pilih status harian', style: AppText.labelMd.copyWith(color: AppColors.textPlaceholder)),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s8),
        Container(
          padding: const EdgeInsets.all(AppSpace.s4),
          decoration: BoxDecoration(
            color: AppColors.surfaceSubtle,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            children: [
              _buildStatusChip('hadir', LucideIcons.circleCheck, 'Hadir'),
              const SizedBox(width: AppSpace.s8),
              _buildStatusChip('izin', LucideIcons.fileText, 'Izin'),
              const SizedBox(width: AppSpace.s8),
              _buildStatusChip('sakit', LucideIcons.activity, 'Sakit'),
              const SizedBox(width: AppSpace.s8),
              _buildStatusChip('libur', LucideIcons.calendarX, 'Libur'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusChip(String value, IconData icon, String label) {
    final isSelected = _selectedStatus == value;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (_selectedStatus == value) return;
          setState(() {
            _selectedStatus = value;
            _showValidationError = false;
            _foto = null;
            _berkas = null;
            _keteranganController.clear();
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 44,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.brand : AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: isSelected ? null : Border.all(color: AppColors.border),
            boxShadow: isSelected
                ? const [
                    BoxShadow(
                      color: AppColors.brandBorder,
                      offset: Offset(0, 4),
                      blurRadius: 6,
                      spreadRadius: -1,
                    ),
                    BoxShadow(
                      color: AppColors.brandBorder,
                      offset: Offset(0, 2),
                      blurRadius: 4,
                      spreadRadius: -2,
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: isSelected ? AppColors.textOnBrand : AppColors.textSecondary),
              const SizedBox(width: AppSpace.s6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.labelMdSemibold.copyWith(
                    color: isSelected ? AppColors.textOnBrand : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Dynamic Content ───────────────────────────────────────────────────────

  Widget _buildDynamicContent() {
    switch (_selectedStatus) {
      case 'hadir':
        return _buildHadirContent();
      case 'izin':
        return _buildSuratContent(
          key: const ValueKey('izin'),
          judul: 'Surat Keterangan / Izin PKL',
          sub: 'Unggah bukti dispensasi atau surat izin resmi dari pihak terkait',
          labelKeterangan: 'Keterangan / Alasan Izin',
          hint: 'Tulis alasan izin, contoh: mengikuti kegiatan sekolah sesuai surat tugas.',
          pesanKosong: 'Unggah surat keterangan izin sebelum mengirim presensi.',
        );
      case 'sakit':
        return _buildSuratContent(
          key: const ValueKey('sakit'),
          judul: 'Surat Keterangan Sakit',
          sub: 'Unggah bukti kondisi fisik atau surat istirahat dokter',
          labelKeterangan: 'Keluhan Sakit / Diagnosis',
          hint: 'Tulis keluhan, contoh: demam dan batuk, disarankan istirahat 2 hari.',
          pesanKosong: 'Unggah surat keterangan sakit sebelum mengirim presensi.',
        );
      case 'libur':
        return _buildLiburContent();
      default:
        return const SizedBox.shrink();
    }
  }

  // ── Hadir: kartu kamera selfie (Figma 458:41480) ─────────────────────────

  Widget _buildHadirContent() {
    final errorFoto = _showValidationError && !_hasFoto;
    return Column(
      key: const ValueKey('hadir'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FigmaCard(
          gap: 14,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const _IconTile(icon: LucideIcons.camera, size: 32, iconSize: 17),
                  const SizedBox(width: AppSpace.s10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bukti Foto Selfie Kehadiran',
                          style: AppText.titleMdBold.copyWith(letterSpacing: -0.32),
                        ),
                        Text(
                          'Ambil foto langsung di lokasi DU-DI tempat PKL',
                          style: AppText.labelMd.copyWith(color: AppColors.textTertiary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Area foto: gelap sebelum foto, pratinjau foto setelah diambil.
              GestureDetector(
                onTap: _ambilFoto,
                child: AspectRatio(
                  aspectRatio: 324 / 322,
                  child: Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: AppColors.overlay,
                      borderRadius: BorderRadius.circular(AppRadius.xl),
                      border: Border.all(
                        color: errorFoto ? AppColors.error : AppColors.border,
                        width: errorFoto ? 2 : 1,
                      ),
                      boxShadow: AppShadow.xs,
                    ),
                    child: _hasFoto
                        ? Image.memory(_foto!.bytes, fit: BoxFit.cover)
                        : Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  LucideIcons.scanFace,
                                  size: 40,
                                  color: AppColors.textOnBrand.withValues(alpha: 0.7),
                                ),
                                const SizedBox(height: AppSpace.s8),
                                Text(
                                  'Ketuk tombol kamera untuk ambil selfie',
                                  style: AppText.labelMd.copyWith(
                                    color: AppColors.textOnBrand.withValues(alpha: 0.7),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              // Tombol kamera: flash, jepret, putar kamera.
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.s4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _CameraSideButton(
                      icon: LucideIcons.zap,
                      tooltip: 'Flash',
                      onTap: () => _snack('Flash diatur dari aplikasi kamera HP saat memotret.'),
                    ),
                    _CameraShutterButton(onTap: _ambilFoto),
                    _CameraSideButton(
                      icon: LucideIcons.refreshCw,
                      tooltip: 'Putar kamera',
                      onTap: () {
                        setState(() {
                          _kamera = _kamera == CameraDevice.front ? CameraDevice.rear : CameraDevice.front;
                        });
                        _snack(
                          _kamera == CameraDevice.front
                              ? 'Kamera depan dipilih.'
                              : 'Kamera belakang dipilih.',
                        );
                      },
                    ),
                  ],
                ),
              ),
              if (_hasFoto) ...[
                const SizedBox(height: 14),
                _StatusSimpanRow(label: 'Foto Tersimpan', aksi: 'Ambil Ulang', onAksi: _ambilFoto),
              ],
              if (errorFoto) _buildValidationText('Foto selfie wajib diambil'),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s16),
        _buildGpsInfo(),
      ],
    );
  }

  // ── Izin / Sakit: unggah surat + keterangan (Figma 07B, 07C, 07E) ────────

  Widget _buildSuratContent({
    required Key key,
    required String judul,
    required String sub,
    required String labelKeterangan,
    required String hint,
    required String pesanKosong,
  }) {
    final errorBerkas = _showValidationError && !_hasSuratFile;
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FigmaCard(
          gap: AppSpace.s10,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _IconTile(
                    icon: _selectedStatus == 'sakit' ? LucideIcons.activity : LucideIcons.fileText,
                    size: 40,
                    iconSize: 20,
                  ),
                  const SizedBox(width: AppSpace.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(judul, style: AppText.titleMdBold.copyWith(letterSpacing: -0.32)),
                        const SizedBox(height: AppSpace.s2),
                        Text(sub, style: AppText.labelMd.copyWith(color: AppColors.textTertiary)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.s10),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.s4),
                child: _UnggahFileBox(
                  error: errorBerkas,
                  namaFile: _suratFileName,
                  onTap: _bukaSheetUnggahSurat,
                ),
              ),
              if (errorBerkas) ...[
                const SizedBox(height: AppSpace.s6),
                Text(pesanKosong, style: AppText.caption.copyWith(color: AppColors.error)),
              ],
              if (_hasSuratFile) ...[
                const SizedBox(height: AppSpace.s10),
                _StatusSimpanRow(
                  label: 'Berkas Tersimpan',
                  aksi: 'Upload Ulang',
                  onAksi: _bukaSheetUnggahSurat,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s16),
        _buildKeteranganCard(label: labelKeterangan, hint: hint, wajib: true),
      ],
    );
  }

  // ── Libur (Figma 07D) ────────────────────────────────────────────────────

  Widget _buildLiburContent() {
    return Column(
      key: const ValueKey('libur'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpace.s16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: const [BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 1)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const _IconTile(icon: LucideIcons.badgeCheck, size: 32, iconSize: 17),
                  const SizedBox(width: AppSpace.s10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Hari Libur', style: AppText.titleMdBold.copyWith(letterSpacing: -0.32)),
                        Text(
                          'Libur sesuai jadwal shift mitra industri',
                          style: AppText.labelMd.copyWith(color: AppColors.textTertiary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.s10),
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: AppColors.brandSubtle.withValues(alpha: 0.7),
                  border: Border.all(color: AppColors.brandMuted),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: const Icon(LucideIcons.cameraOff, size: 16, color: AppColors.brand),
                    ),
                    const SizedBox(width: AppSpace.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tanpa foto & dokumen',
                            style: AppText.bodyMdSemibold.copyWith(color: AppColors.brand),
                          ),
                          const SizedBox(height: AppSpace.s2),
                          Text(
                            'Presensi libur cukup dikirim tanpa swafoto atau berkas.',
                            style: AppText.bodyMd.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s16),
        // API mewajibkan keterangan untuk status libur, jadi field ini tetap wajib.
        _buildKeteranganCard(
          label: 'Keterangan Libur',
          hint: 'Contoh: Libur sesuai jadwal shift dari pembimbing industri.',
          wajib: true,
        ),
      ],
    );
  }

  // ── Kartu keterangan + penghitung karakter (maks 250) ────────────────────

  Widget _buildKeteranganCard({required String label, required String hint, required bool wajib}) {
    final kosong = _showValidationError && _keteranganController.text.trim().isEmpty;
    OutlineInputBorder b(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      borderSide: BorderSide(color: c, width: w),
    );
    return _FigmaCard(
      gap: AppSpace.s8,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(label, style: AppText.bodyMdSemibold.copyWith(color: AppColors.textSlate800)),
              if (wajib) Text(' *', style: AppText.bodyMdSemibold.copyWith(color: AppColors.error)),
              const Spacer(),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _keteranganController,
                builder: (_, v, _) => Text(
                  '${v.text.characters.length}/$_maxKeterangan',
                  style: AppText.labelMd.copyWith(color: AppColors.textPlaceholder),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s8),
          TextField(
            controller: _keteranganController,
            maxLines: 3,
            minLines: 3,
            maxLength: _maxKeterangan,
            buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
            onChanged: (_) {
              if (_showValidationError) setState(() {});
            },
            style: AppText.bodyMd.copyWith(color: AppColors.textStrong),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppText.bodyMd.copyWith(color: AppColors.textPlaceholder),
              filled: true,
              fillColor: kosong ? AppColors.errorLight : AppColors.surface,
              contentPadding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
              enabledBorder: b(kosong ? AppColors.error : AppColors.borderStrong),
              focusedBorder: b(kosong ? AppColors.error : AppColors.brand, 1.5),
            ),
          ),
          if (kosong) _buildValidationText('Keterangan wajib diisi'),
        ],
      ),
    );
  }

  // ── Sheet "Unggah Surat" (Figma 1117:37419) ──────────────────────────────

  Future<void> _bukaSheetUnggahSurat() async {
    final pilihan = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.scrim,
      builder: (ctx) => Container(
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
                  Expanded(child: Text('Unggah Surat', style: AppText.titleMd.copyWith(height: 1.5))),
                  InkWell(
                    onTap: () => Navigator.pop(ctx),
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
              _OpsiUnggah(
                icon: LucideIcons.camera,
                judul: 'Ambil Foto',
                sub: 'Buka kamera untuk memotret surat',
                onTap: () => Navigator.pop(ctx, 'kamera'),
              ),
              _OpsiUnggah(
                icon: LucideIcons.folderOpen,
                judul: 'Pilih dari Galeri',
                sub: 'Pakai foto yang sudah ada di HP',
                onTap: () => Navigator.pop(ctx, 'galeri'),
              ),
              _OpsiUnggah(
                icon: LucideIcons.fileUp,
                judul: 'Pilih File',
                sub: 'PDF, JPG, atau PNG, maksimal 5 MB',
                onTap: () => Navigator.pop(ctx, 'file'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || pilihan == null) return;
    if (pilihan == 'file') {
      await _pilihBerkas();
    } else {
      await _ambilGambarSurat(pilihan == 'kamera' ? ImageSource.camera : ImageSource.gallery);
    }
  }

  /// Surat dari kamera / galeri (gambar JPG/PNG maks 5MB).
  Future<void> _ambilGambarSurat(ImageSource source) async {
    try {
      final x = await ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 80);
      if (x == null) return;
      final bytes = await x.readAsBytes();
      if (bytes.length > _maxUploadBytes) {
        _snack('Ukuran berkas maksimal 5MB.', error: true);
        return;
      }
      final name = x.name.toLowerCase().endsWith('.png')
          ? x.name
          : 'surat_${DateTime.now().millisecondsSinceEpoch}.jpg';
      setState(() => _berkas = UploadFile(bytes, name));
    } catch (e) {
      _snack('Gagal mengambil gambar: $e', error: true);
    }
  }

  // ── Submit Button ──────────────────────────────────────────────────────────

  Widget _buildSubmitButton(PresensiProvider provider) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.s4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: const [
            BoxShadow(color: Color(0x1A000000), offset: Offset(0, 4), blurRadius: 6, spreadRadius: -1),
            BoxShadow(color: Color(0x1A000000), offset: Offset(0, 2), blurRadius: 4, spreadRadius: -2),
          ],
        ),
        child: ElevatedButton(
          onPressed: provider.isSubmitting ? null : _submit,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s16, vertical: 14),
            minimumSize: const Size.fromHeight(48),
            disabledBackgroundColor: AppColors.brand.withValues(alpha: 0.6),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (provider.isSubmitting) ...[
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textOnBrand),
                ),
                const SizedBox(width: AppSpace.s8),
                Text('Mengirim...', style: AppText.bodyMdSemibold.copyWith(color: AppColors.textOnBrand)),
              ] else ...[
                Text(
                  'Presensi Sekarang',
                  style: AppText.bodyMdSemibold.copyWith(color: AppColors.textOnBrand),
                ),
                const SizedBox(width: AppSpace.s8),
                const Icon(LucideIcons.send, size: 20, color: AppColors.textOnBrand),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ── Sudah Presensi View ───────────────────────────────────────────────────

  Widget _buildSudahPresensiView(PresensiModel presensi) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Success banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF047857), Color(0xFF10B981)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.success.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
                    child: const Icon(LucideIcons.circleCheck, color: Colors.white, size: 30),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Presensi Hari Ini Terkirim',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          'Dikirim pukul ${presensi.dikirimPada ?? '-'}',
                          style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Detail presensi
            _buildCard(
              key: const ValueKey('detail'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Detail Presensi',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildDetailRow('Tanggal', PresensiProvider.formatTanggalDisplay(presensi.tanggal)),
                  _buildDetailRow('Status', _statusLabel(presensi.statusKehadiran)),
                  if (presensi.shiftKerja != null) _buildDetailRow('Shift Kerja', presensi.shiftKerja!),
                  if (presensi.jamMasuk != null) _buildDetailRow('Jam Masuk', '${presensi.jamMasuk} WIB'),
                  if (presensi.alamatLokasi != null) _buildDetailRow('Lokasi', presensi.alamatLokasi!),
                  if (presensi.latitude != null)
                    _buildDetailRow(
                      'Koordinat',
                      '${presensi.latitude!.toStringAsFixed(4)}, ${presensi.longitude!.toStringAsFixed(4)}',
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
          ),
          Text(': ', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'hadir':
        return '● Hadir';
      case 'izin':
        return '📋 Izin';
      case 'sakit':
        return '🤒 Sakit';
      default:
        return '🏖 Libur';
    }
  }

  // ── Reusable Widgets ──────────────────────────────────────────────────────

  Widget _buildCard({required Widget child, required Key key}) {
    return Container(
      key: key,
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: AppShadow.xs,
      ),
      child: child,
    );
  }

  Widget _buildGpsInfo() {
    final ok = _lat != null && _lng != null;
    final String title;
    final String sub;
    if (_gpsLoading) {
      title = 'Mencari lokasi GPS...';
      sub = 'Pastikan GPS aktif & izin lokasi diberikan';
    } else if (ok) {
      title = 'Lokasi terdeteksi';
      sub = '${_lat!.toStringAsFixed(6)}, ${_lng!.toStringAsFixed(6)}';
    } else {
      title = 'Lokasi belum didapat';
      sub = _gpsError ?? 'Ketuk Ulangi untuk mencoba lagi';
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: ok
            ? AppColors.successLight
            : (_showValidationError && !ok)
            ? AppColors.errorLight
            : AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: ok
              ? AppColors.successBorder
              : (_showValidationError && !ok)
              ? AppColors.errorBorder
              : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Icon(
            ok ? LucideIcons.mapPin : LucideIcons.mapPinOff,
            size: 18,
            color: ok ? AppColors.success : AppColors.error,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppText.labelMdSemibold.copyWith(
                    color: ok ? AppColors.success : AppColors.textPrimary,
                  ),
                ),
                Text(sub, style: AppText.caption),
              ],
            ),
          ),
          if (_gpsLoading)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.brand),
            )
          else if (ok)
            StatusChip(label: '✓ GPS', tone: ChipTone.success)
          else
            GestureDetector(
              onTap: _ambilLokasi,
              child: Text('Ulangi', style: AppText.labelMdSemibold.copyWith(color: AppColors.brand)),
            ),
        ],
      ),
    );
  }

  Widget _buildValidationText(String msg) {
    if (msg.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          const Icon(LucideIcons.circleAlert, size: 13, color: AppColors.error),
          const SizedBox(width: 4),
          Text(msg, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.error)),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Komponen lokal Presensi (sesuai Figma 07A–07E)
// ═══════════════════════════════════════════════════════════════════════════

/// Kartu putih Figma: border subtle, radius 16, padding 17, bayangan 0 1 1.
class _FigmaCard extends StatelessWidget {
  final Widget child;
  final double gap; // dipakai pemanggil untuk jarak antar isi
  const _FigmaCard({required this.child, this.gap = 0});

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

class _IconTile extends StatelessWidget {
  final IconData icon;
  final double size;
  final double iconSize;
  const _IconTile({required this.icon, required this.size, required this.iconSize});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.brandSubtle,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Icon(icon, size: iconSize, color: AppColors.brand),
    );
  }
}

class _CameraSideButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  const _CameraSideButton({required this.icon, required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(color: AppColors.surfaceMuted, shape: BoxShape.circle),
          child: Icon(icon, size: 20, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

class _CameraShutterButton extends StatelessWidget {
  final VoidCallback onTap;
  const _CameraShutterButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Ambil foto',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 64,
          height: 64,
          padding: const EdgeInsets.all(AppSpace.s4),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: Color(0x1A000000), offset: Offset(0, 4), blurRadius: 6, spreadRadius: -1),
              BoxShadow(color: Color(0x1A000000), offset: Offset(0, 2), blurRadius: 4, spreadRadius: -2),
            ],
          ),
          child: Container(
            decoration: const BoxDecoration(color: AppColors.brand, shape: BoxShape.circle),
            child: const Icon(LucideIcons.camera, size: 24, color: AppColors.textOnBrand),
          ),
        ),
      ),
    );
  }
}

/// Baris "Foto/Berkas Tersimpan" + chip "Ambil/Upload Ulang".
class _StatusSimpanRow extends StatelessWidget {
  final String label;
  final String aksi;
  final VoidCallback onAksi;
  const _StatusSimpanRow({required this.label, required this.aksi, required this.onAksi});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        border: Border.all(color: AppColors.borderSubtle),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(color: AppColors.successMuted, shape: BoxShape.circle),
            child: const Icon(LucideIcons.circleCheck, size: 16, color: AppColors.success),
          ),
          const SizedBox(width: AppSpace.s10),
          Expanded(child: Text(label, style: AppText.bodySmSemibold)),
          InkWell(
            onTap: onAksi,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(LucideIcons.rotateCw, size: 11, color: AppColors.textStrong),
                  const SizedBox(width: AppSpace.s6),
                  Text(aksi, style: AppText.bodySmSemibold.copyWith(color: AppColors.textStrong)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kotak "Unggah File" bergaris putus-putus (Figma 458:41626, error 07E).
class _UnggahFileBox extends StatelessWidget {
  final bool error;
  final String? namaFile;
  final VoidCallback onTap;
  const _UnggahFileBox({required this.error, required this.namaFile, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final warnaGaris = error ? AppColors.error : AppColors.borderStrong;
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        foregroundPainter: _DashedBorderPainter(color: warnaGaris, radius: AppRadius.lg),
        child: Container(
          height: 202,
          width: double.infinity,
          decoration: BoxDecoration(
            color: error ? AppColors.errorLight : AppColors.surfaceSubtle,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    namaFile == null ? LucideIcons.fileUp : LucideIcons.fileCheck,
                    size: 32,
                    color: namaFile == null ? AppColors.textSecondary : AppColors.success,
                  ),
                  const SizedBox(height: AppSpace.s12),
                  Text(
                    namaFile ?? 'Unggah File',
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.titleMd.copyWith(color: AppColors.textSecondary, letterSpacing: -0.32),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  const _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final rrect = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)).deflate(1);
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
        d += 10;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) => old.color != color;
}

class _OpsiUnggah extends StatelessWidget {
  final IconData icon;
  final String judul;
  final String sub;
  final VoidCallback onTap;
  const _OpsiUnggah({required this.icon, required this.judul, required this.sub, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: AppSpace.s10),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.brandSubtle,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Icon(icon, size: 22, color: AppColors.brand),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(judul, style: AppText.bodyMdMedium),
                  const SizedBox(height: AppSpace.s2),
                  Text(sub, style: AppText.caption.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
