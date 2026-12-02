import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../models/presensi_model.dart';
import 'api_client.dart';

/// File yang akan diupload (bytes supaya jalan di Android, iOS, dan Web).
class UploadFile {
  final Uint8List bytes;
  final String filename;
  const UploadFile(this.bytes, this.filename);

  MultipartFile toMultipart() => MultipartFile.fromBytes(bytes, filename: filename);
}

/// PresensiService — presensi harian siswa ke simakin-api.
///
/// GET  /api/absensi       → riwayat presensi milik siswa login (paginate)
/// POST /api/absensi       → multipart: status, latitude, longitude, foto_masuk,
///                           keterangan, berkas_pendukung, jam_shift_mulai/selesai
///   Middleware: role:siswa + profil.confirmed. Syarat: punya lokasi PKL aktif
///   & hari ini masuk periode praktik gelombang.
/// GET  /api/waktu-absen   → daftar shift kerja (mulai, selesai)
class PresensiService {
  final Dio _dio = ApiClient().dio;

  Future<List<PresensiModel>> getRiwayat() async {
    final result = <PresensiModel>[];
    var page = 1;
    var lastPage = 1;
    try {
      do {
        final res = await _dio.get('/absensi', queryParameters: {'page': page});
        final data = res.data;
        if (data is Map && data['data'] is List) {
          result.addAll((data['data'] as List)
              .whereType<Map>()
              .map((e) => PresensiModel.fromJson(e.cast<String, dynamic>())));
          lastPage = (data['meta'] is Map ? data['meta']['last_page'] as int? : null) ?? 1;
        }
        page++;
      } while (page <= lastPage && page <= 10);
    } on DioException catch (e) {
      throw Exception(ApiClient.parseErrorMessage(e));
    }
    result.sort((a, b) => b.tanggal.compareTo(a.tanggal));
    return result;
  }

  /// Shift kerja aktif pertama, mis. {'mulai': '07:30', 'selesai': '16:00'}.
  Future<Map<String, String>?> getShiftAktif() async {
    try {
      final res = await _dio.get('/waktu-absen');
      final data = res.data;
      final list = (data is Map && data['data'] is List) ? data['data'] as List : const [];
      for (final w in list.whereType<Map>()) {
        if (w['is_active'] == false || w['is_active'] == 0) continue;
        if (w['mulai'] != null && w['selesai'] != null) {
          return {'mulai': w['mulai'].toString(), 'selesai': w['selesai'].toString()};
        }
      }
      return null;
    } on DioException {
      return null; // shift hanya info tambahan, jangan gagalkan presensi
    }
  }

  Future<PresensiModel> submit({
    required String status,
    double? latitude,
    double? longitude,
    UploadFile? foto,
    UploadFile? berkas,
    String? keterangan,
    String? shiftMulai,
    String? shiftSelesai,
  }) async {
    final form = FormData.fromMap({
      'status': status,
      'latitude': ?latitude?.toString(),
      'longitude': ?longitude?.toString(),
      if (keterangan != null && keterangan.isNotEmpty) 'keterangan': keterangan,
      'jam_shift_mulai': ?shiftMulai,
      'jam_shift_selesai': ?shiftSelesai,
      'foto_masuk': ?foto?.toMultipart(),
      'berkas_pendukung': ?berkas?.toMultipart(),
    });
    try {
      final res = await _dio.post(
        '/absensi',
        data: form,
        options: Options(contentType: 'multipart/form-data'),
      );
      final body = res.data;
      final item = (body is Map && body['data'] is Map) ? body['data'] as Map : body as Map;
      return PresensiModel.fromJson(item.cast<String, dynamic>());
    } on DioException catch (e) {
      throw Exception(ApiClient.parseErrorMessage(e));
    }
  }
}
