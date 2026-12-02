import 'package:dio/dio.dart';
import '../models/master_models.dart';
import 'api_client.dart';

/// SiswaService — onboarding profil siswa (simakin-api, role:siswa).
///
/// GET /api/siswa/me             → profil + status konfirmasi
/// PUT /api/siswa/me/profil      → lengkapi profil (selama belum dikonfirmasi)
/// PUT /api/siswa/me/konfirmasi  → kunci profil (wajib sebelum pengajuan & presensi)
class SiswaService {
  final Dio _dio = ApiClient().dio;

  SiswaProfilModel _parse(dynamic data) {
    final body = (data is Map && data['data'] is Map) ? data['data'] : data;
    return SiswaProfilModel.fromJson((body as Map).cast<String, dynamic>());
  }

  Future<SiswaProfilModel> getMe() async {
    try {
      final res = await _dio.get('/siswa/me');
      return _parse(res.data);
    } on DioException catch (e) {
      throw Exception(ApiClient.parseErrorMessage(e));
    }
  }

  Future<SiswaProfilModel> updateProfil(Map<String, dynamic> data) async {
    try {
      final res = await _dio.put('/siswa/me/profil', data: data);
      return _parse(res.data);
    } on DioException catch (e) {
      throw Exception(ApiClient.parseErrorMessage(e));
    }
  }

  /// Penempatan PKL aktif siswa (GET /api/siswa/{id}/lokasi-pkl):
  /// {'perusahaan': nama, 'guru': nama pembimbing}
  Future<Map<String, String?>?> getLokasiAktif(int siswaId) async {
    try {
      final res = await _dio.get('/siswa/$siswaId/lokasi-pkl');
      final data = res.data;
      final list = (data is Map && data['data'] is List) ? data['data'] as List : const [];
      for (final l in list.whereType<Map>()) {
        if (l['status'] != 'active') continue;
        return {
          'perusahaan': (l['perusahaan'] as Map?)?['nama']?.toString(),
          'guru': (l['guru'] as Map?)?['nama']?.toString(),
        };
      }
      return null;
    } on DioException {
      return null;
    }
  }

  Future<SiswaProfilModel> konfirmasi() async {
    try {
      final res = await _dio.put('/siswa/me/konfirmasi');
      return _parse(res.data);
    } on DioException catch (e) {
      throw Exception(ApiClient.parseErrorMessage(e));
    }
  }
}
