/// PerusahaanModel — Model data Mitra DU/DI tempat PKL.
///
/// Sumber data: GET /api/perusahaan (simakin-api, PerusahaanResource):
/// {
///   "id": 3, "nama": "PT ...", "alamat": "...", "telp": "...", "email": "...",
///   "deskripsi": "...", "kuota": 5, "pembimbing_industri": "...",
///   "bidang_usaha": "...", "jurusan": [{ "id": 4, "nama": "...", "kode": "TITL" }]
/// }
class PerusahaanModel {
  final int id;
  final String namaPerusahaan;
  final String namaPendek;
  final String tagKategori;
  final String lokasiSingkat;
  final String alamatLengkap;

  /// Kode jurusan yang diterima perusahaan (mis. ['RPL', 'TKJ']).
  final List<String> programStudi;

  /// ID jurusan yang diterima perusahaan.
  final List<int> jurusanIds;
  final String bidangUsaha;
  final String nomorTelepon;
  final String email;
  final String pembimbingIndustri;
  final String kuotaPkl;
  final String tentangPerusahaan;
  final String? imageUrl;

  /// Koordinat kantor (untuk tombol "Buka Peta & Petunjuk Arah"). Null jika belum diisi admin.
  final double? latitude;
  final double? longitude;

  const PerusahaanModel({
    required this.id,
    required this.namaPerusahaan,
    required this.namaPendek,
    required this.tagKategori,
    required this.lokasiSingkat,
    required this.alamatLengkap,
    required this.programStudi,
    this.jurusanIds = const [],
    required this.bidangUsaha,
    required this.nomorTelepon,
    required this.email,
    required this.pembimbingIndustri,
    required this.kuotaPkl,
    required this.tentangPerusahaan,
    this.imageUrl,
    this.latitude,
    this.longitude,
  });

  factory PerusahaanModel.fromJson(Map<String, dynamic> json) {
    String str(String key, [String fallback = '-']) {
      final v = json[key];
      if (v == null || v.toString().trim().isEmpty) return fallback;
      return v.toString();
    }

    final jurusan = (json['jurusan'] is List) ? (json['jurusan'] as List).whereType<Map>().toList() : <Map>[];

    final nama = str('nama', 'Tanpa Nama');
    final bidang = str('bidang_usaha');
    final kuota = json['kuota'];

    return PerusahaanModel(
      id: json['id'] as int,
      namaPerusahaan: nama,
      namaPendek: nama,
      tagKategori: bidang == '-' ? 'MITRA DU/DI' : bidang.toUpperCase(),
      lokasiSingkat: str('alamat'),
      alamatLengkap: str('alamat'),
      programStudi: jurusan
          .map((j) => (j['kode'] ?? j['nama'] ?? '').toString())
          .where((s) => s.isNotEmpty)
          .toList(),
      jurusanIds: jurusan.map((j) => j['id']).whereType<int>().toList(),
      bidangUsaha: bidang,
      nomorTelepon: str('telp'),
      email: str('email'),
      pembimbingIndustri: str('pembimbing_industri'),
      kuotaPkl: kuota == null ? 'Tidak dibatasi' : '$kuota siswa',
      tentangPerusahaan: str('deskripsi', 'Belum ada deskripsi perusahaan.'),
      latitude: double.tryParse(json['latitude']?.toString() ?? ''),
      longitude: double.tryParse(json['longitude']?.toString() ?? ''),
    );
  }
}
