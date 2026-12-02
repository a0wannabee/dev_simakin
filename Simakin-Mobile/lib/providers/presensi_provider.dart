import 'package:flutter/material.dart';
import '../models/presensi_model.dart';
import '../services/presensi_service.dart';

/// PresensiProvider — state Presensi Harian, terhubung ke simakin-api.
///
/// - [loadPresensi] → GET /api/absensi (riwayat milik siswa login)
/// - [submitPresensi] → POST /api/absensi (multipart, foto & berkas)
///
/// Data dimuat saat layar Presensi/Riwayat dibuka (bukan saat app start),
/// karena butuh token siswa.
class PresensiProvider extends ChangeNotifier {
  final PresensiService _service = PresensiService();

  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _successMessage;

  PresensiModel? _presensiHariIni;
  List<PresensiModel> _riwayatPresensi = [];

  /// Shift kerja dari GET /api/waktu-absen, mis. {'mulai': '07:30', 'selesai': '16:00'}
  Map<String, String>? _shift;

  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  PresensiModel? get presensiHariIni => _presensiHariIni;
  List<PresensiModel> get riwayatPresensi => _riwayatPresensi;
  Map<String, String>? get shift => _shift;
  String get shiftLabel =>
      _shift != null ? '${_shift!['mulai']} – ${_shift!['selesai']} WIB' : '-';

  bool get sudahPresensiHariIni => _presensiHariIni != null;

  Future<void> loadPresensi() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _service.getRiwayat(),
        _service.getShiftAktif(),
      ]);
      final list = results[0] as List<PresensiModel>;
      _shift = results[1] as Map<String, String>?;
      final today = _todayString();
      _presensiHariIni = list.where((p) => p.tanggal == today).firstOrNull;
      _riwayatPresensi = list.where((p) => p.tanggal != today).toList();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Kirim presensi hari ini ke API. Return true jika berhasil.
  Future<bool> submitPresensi({
    required String statusKehadiran,
    UploadFile? foto,
    UploadFile? berkas,
    String? keterangan,
    double? latitude,
    double? longitude,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
    try {
      final result = await _service.submit(
        status: statusKehadiran,
        latitude: latitude,
        longitude: longitude,
        foto: foto,
        berkas: berkas,
        keterangan: keterangan,
        shiftMulai: _shift?['mulai'],
        shiftSelesai: _shift?['selesai'],
      );
      _presensiHariIni = result;
      _successMessage = 'Presensi berhasil dikirim!';
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  /// Bersihkan data saat logout / ganti akun.
  void reset() {
    _presensiHariIni = null;
    _riwayatPresensi = [];
    _shift = null;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  String _todayString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  static const _bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des',
  ];
  static const _hariPanjang = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];

  static DateTime? _parse(String ymd) {
    final p = ymd.split('-');
    if (p.length != 3) return null;
    final y = int.tryParse(p[0]), m = int.tryParse(p[1]), d = int.tryParse(p[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }

  /// 'Kamis, 8 Okt 2026'
  static String formatTanggalDisplay(String ymd) {
    final dt = _parse(ymd);
    if (dt == null) return ymd;
    return '${_hariPanjang[dt.weekday - 1]}, ${dt.day} ${_bulan[dt.month - 1]} ${dt.year}';
  }

  /// '8 Okt 2026'
  static String formatTanggalPendek(String ymd) {
    final dt = _parse(ymd);
    if (dt == null) return ymd;
    return '${dt.day} ${_bulan[dt.month - 1]} ${dt.year}';
  }
}
