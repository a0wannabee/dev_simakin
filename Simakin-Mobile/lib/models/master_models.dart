/// Model data master sederhana dari simakin-api (jurusan, gelombang, profil siswa).
library;

class JurusanModel {
  final int id;
  final String nama;
  final String? kode;

  const JurusanModel({required this.id, required this.nama, this.kode});

  factory JurusanModel.fromJson(Map<String, dynamic> json) => JurusanModel(
        id: json['id'] as int,
        nama: json['nama']?.toString() ?? '-',
        kode: json['kode']?.toString(),
      );

  String get label => kode != null && kode!.isNotEmpty ? '$kode — $nama' : nama;
}

/// GET /api/gelombang → GelombangResource
class GelombangModel {
  final int id;
  final String nama;
  final String? tahunAjaran;
  final DateTime? daftarMulai;
  final DateTime? daftarSelesai;
  final bool isActive;

  const GelombangModel({
    required this.id,
    required this.nama,
    this.tahunAjaran,
    this.daftarMulai,
    this.daftarSelesai,
    this.isActive = true,
  });

  factory GelombangModel.fromJson(Map<String, dynamic> json) => GelombangModel(
        id: json['id'] as int,
        nama: json['nama']?.toString() ?? '-',
        tahunAjaran: json['tahun_ajaran']?.toString(),
        daftarMulai: DateTime.tryParse(json['daftar_mulai']?.toString() ?? ''),
        daftarSelesai: DateTime.tryParse(json['daftar_selesai']?.toString() ?? ''),
        isActive: json['is_active'] != false && json['is_active'] != 0,
      );

  /// True jika hari ini berada di periode pendaftaran (sama dengan cek di API).
  bool get isPendaftaranAktif {
    if (daftarMulai == null || daftarSelesai == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return !today.isBefore(daftarMulai!) && !today.isAfter(daftarSelesai!);
  }

  String get label => tahunAjaran != null ? '$nama ($tahunAjaran)' : nama;
}

/// Profil siswa dari GET /api/siswa/me
class SiswaProfilModel {
  final int siswaId;
  final String? nis;
  final String name;
  final String username;
  final String? email;
  final String? jenisKelamin;
  final String? kelas;
  final String? telp;
  final String? alamat;
  final String? namaOrtu;
  final String? telpOrtu;
  final String? alamatOrtu;
  final JurusanModel? jurusan;
  final int? gelombangId;
  final String? gelombangNama;
  final bool terkonfirmasi;
  final bool lengkap;

  const SiswaProfilModel({
    required this.siswaId,
    this.nis,
    required this.name,
    required this.username,
    this.email,
    this.jenisKelamin,
    this.kelas,
    this.telp,
    this.alamat,
    this.namaOrtu,
    this.telpOrtu,
    this.alamatOrtu,
    this.jurusan,
    this.gelombangId,
    this.gelombangNama,
    this.terkonfirmasi = false,
    this.lengkap = false,
  });

  factory SiswaProfilModel.fromJson(Map<String, dynamic> json) {
    final user = (json['user'] as Map?)?.cast<String, dynamic>() ?? {};
    final siswa = (json['siswa'] as Map?)?.cast<String, dynamic>() ?? {};
    final akademik = (json['akademik'] as Map?)?.cast<String, dynamic>() ?? {};
    final jurusan = akademik['jurusan'] as Map?;
    final gelombang = akademik['gelombang'] as Map?;
    String? s(Map m, String k) => m[k]?.toString();

    return SiswaProfilModel(
      siswaId: siswa['id'] as int,
      nis: s(siswa, 'nis'),
      name: user['name']?.toString() ?? '',
      username: user['username']?.toString() ?? '',
      email: s(user, 'email'),
      jenisKelamin: s(siswa, 'jenis_kelamin'),
      kelas: s(siswa, 'kelas'),
      telp: s(siswa, 'telp'),
      alamat: s(siswa, 'alamat'),
      namaOrtu: s(siswa, 'nama_ortu'),
      telpOrtu: s(siswa, 'telp_ortu'),
      alamatOrtu: s(siswa, 'alamat_ortu'),
      jurusan: jurusan != null ? JurusanModel.fromJson(jurusan.cast<String, dynamic>()) : null,
      gelombangId: gelombang?['id'] as int?,
      gelombangNama: gelombang?['nama']?.toString(),
      terkonfirmasi: json['profil_terkonfirmasi'] == true || json['profil_confirmed_at'] != null,
      lengkap: json['profil_lengkap'] == true,
    );
  }
}
