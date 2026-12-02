import 'package:flutter/material.dart';

import '../models/master_models.dart';
import '../services/siswa_service.dart';
import 'auth_provider.dart';

enum ProfilStatus { unknown, loading, loaded, error }

/// ProfilSiswaProvider — status onboarding profil siswa.
///
/// Otomatis memuat GET /api/siswa/me setiap kali siswa login (mendengarkan
/// [AuthProvider]). Router memakai [perluKonfirmasi] untuk mengarahkan siswa
/// ke halaman Lengkapi Profil sebelum bisa mengajukan PKL / presensi.
class ProfilSiswaProvider extends ChangeNotifier {
  final AuthProvider _auth;
  final SiswaService _service = SiswaService();

  ProfilStatus _status = ProfilStatus.unknown;
  SiswaProfilModel? _profil;
  String? _errorMessage;
  bool _isSaving = false;
  int? _loadedForUserId;
  Map<String, String?>? _lokasiAktif;

  ProfilSiswaProvider(this._auth) {
    _auth.addListener(_onAuthChanged);
    _onAuthChanged();
  }

  ProfilStatus get status => _status;
  SiswaProfilModel? get profil => _profil;
  String? get errorMessage => _errorMessage;
  bool get isSaving => _isSaving;

  /// Penempatan aktif: {'perusahaan', 'guru'} — null kalau belum ditempatkan.
  Map<String, String?>? get lokasiAktif => _lokasiAktif;

  Future<void> loadLokasiAktif() async {
    final id = _profil?.siswaId;
    if (id == null) return;
    _lokasiAktif = await _service.getLokasiAktif(id);
    notifyListeners();
  }

  bool get _isSiswa => _auth.isAuthenticated && (_auth.currentUser?.isSiswa ?? false);

  /// Router menunggu (splash) selama status profil siswa belum diketahui.
  bool get sedangMemuat => _isSiswa && (_status == ProfilStatus.unknown || _status == ProfilStatus.loading);

  /// True jika siswa wajib melengkapi & konfirmasi profil dulu.
  bool get perluKonfirmasi =>
      _isSiswa && _status == ProfilStatus.loaded && !(_profil?.terkonfirmasi ?? false);

  void _onAuthChanged() {
    if (!_auth.isAuthenticated) {
      if (_profil != null || _status != ProfilStatus.unknown) {
        _profil = null;
        _lokasiAktif = null;
        _status = ProfilStatus.unknown;
        _loadedForUserId = null;
        notifyListeners();
      }
      return;
    }
    final user = _auth.currentUser;
    if (user == null || !user.isSiswa) return;
    if (_loadedForUserId != user.id && _status != ProfilStatus.loading) {
      load();
    }
  }

  Future<void> load() async {
    _status = ProfilStatus.loading;
    _errorMessage = null;
    _loadedForUserId = _auth.currentUser?.id;
    notifyListeners();
    try {
      _profil = await _service.getMe();
      _status = ProfilStatus.loaded;
    } catch (e) {
      // Jangan kunci siswa keluar aplikasi kalau server tidak bisa dihubungi.
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _status = ProfilStatus.error;
    }
    notifyListeners();
  }

  /// Simpan sebagai draf (PUT /siswa/me/profil) tanpa konfirmasi.
  Future<bool> simpanDraft(Map<String, dynamic> data) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _profil = await _service.updateProfil(data);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Simpan profil lalu konfirmasi. Return true jika berhasil.
  Future<bool> simpanDanKonfirmasi(Map<String, dynamic> data) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _service.updateProfil(data);
      _profil = await _service.konfirmasi();
      _status = ProfilStatus.loaded;
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }
}
