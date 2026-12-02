import 'package:dio/dio.dart';
import '../models/master_models.dart';
import '../models/perusahaan_model.dart';
import 'api_client.dart';

/// MasterService — data master read-only dari simakin-api.
///
/// GET /api/perusahaan?jurusan_id=  → daftar mitra DU/DI (paginate 20)
/// GET /api/gelombang               → daftar gelombang PKL (paginate 20)
/// GET /api/jurusan                 → daftar jurusan (paginate 20)
class MasterService {
  final Dio _dio = ApiClient().dio;

  /// Ambil semua halaman dari endpoint Laravel resource collection.
  Future<List<Map<String, dynamic>>> _fetchAll(
    String path, [
    Map<String, dynamic>? query,
  ]) async {
    final result = <Map<String, dynamic>>[];
    var page = 1;
    var lastPage = 1;
    try {
      do {
        final res = await _dio.get(path, queryParameters: {...?query, 'page': page});
        final data = res.data;
        if (data is Map && data['data'] is List) {
          result.addAll((data['data'] as List).whereType<Map>().map((e) => e.cast<String, dynamic>()));
          lastPage = (data['meta'] is Map ? data['meta']['last_page'] as int? : null) ?? 1;
        } else if (data is List) {
          result.addAll(data.whereType<Map>().map((e) => e.cast<String, dynamic>()));
        }
        page++;
      } while (page <= lastPage);
    } on DioException catch (e) {
      throw Exception(ApiClient.parseErrorMessage(e));
    }
    return result;
  }

  Future<List<PerusahaanModel>> getPerusahaan({int? jurusanId}) async {
    final rows = await _fetchAll('/perusahaan', {'jurusan_id': ?jurusanId});
    return rows.map(PerusahaanModel.fromJson).toList();
  }

  Future<List<GelombangModel>> getGelombang() async {
    final rows = await _fetchAll('/gelombang');
    return rows.map(GelombangModel.fromJson).toList();
  }

  Future<List<JurusanModel>> getJurusan() async {
    final rows = await _fetchAll('/jurusan');
    return rows.map(JurusanModel.fromJson).toList();
  }

  /// Pilih gelombang yang periode pendaftarannya sedang aktif.
  /// Utamakan gelombang milik siswa ([preferredId]) jika sedang aktif.
  Future<GelombangModel?> getGelombangAktif({int? preferredId}) async {
    final list = (await getGelombang()).where((g) => g.isActive && g.isPendaftaranAktif).toList();
    if (list.isEmpty) return null;
    return list.firstWhere((g) => g.id == preferredId, orElse: () => list.first);
  }
}
