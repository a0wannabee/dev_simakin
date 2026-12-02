/// PengajuanModel — Representasi data pengajuan PKL.
///
/// Mendukung respon dari BE Laravel (simakin-api /pengajuan-pkl & /pengajuan):
/// {
///   "id": 1,
///   "perusahaan": { "id": 1, "nama": "PT ..." },
///   "gelombang": { "id": 1, "nama": "Gelombang 1" },
///   "status": "pending" | "approved" | "rejected",
///   ...
/// }
class PengajuanModel {
  final int? id;
  final int? siswaId;
  final int? perusahaanId;
  final int? gelombangId;
  final String namaPerusahaan;
  final String alamat;
  final String bidangUsaha;
  final String namaKontak;
  final String noTelepon;
  final String? catatan;
  final String status; // 'pending' | 'approved' | 'rejected' | 'disetujui' | 'ditolak'
  final String? alasanPenolakan;
  final String? tanggalMulai;
  final String? tanggalSelesai;
  final String? createdAt;
  final String? updatedAt;

  const PengajuanModel({
    this.id,
    this.siswaId,
    this.perusahaanId,
    this.gelombangId,
    this.namaPerusahaan = '',
    this.alamat = '',
    this.bidangUsaha = '',
    this.namaKontak = '',
    this.noTelepon = '',
    this.catatan,
    this.status = 'pending',
    this.alasanPenolakan,
    this.tanggalMulai,
    this.tanggalSelesai,
    this.createdAt,
    this.updatedAt,
  });

  factory PengajuanModel.fromJson(Map<String, dynamic> json) {
    // Ekstraksi nama perusahaan (bisa string langsung atau objek dari BE Laravel)
    String namaPerusahaan = '';
    if (json['nama_perusahaan'] != null) {
      namaPerusahaan = json['nama_perusahaan'].toString();
    } else if (json['perusahaan'] is Map) {
      namaPerusahaan = (json['perusahaan'] as Map)['nama']?.toString() ?? '';
    }

    int? perusahaanId;
    if (json['perusahaan_id'] != null) {
      perusahaanId = json['perusahaan_id'] as int?;
    } else if (json['perusahaan'] is Map) {
      perusahaanId = (json['perusahaan'] as Map)['id'] as int?;
    }

    int? gelombangId;
    if (json['gelombang_id'] != null) {
      gelombangId = json['gelombang_id'] as int?;
    } else if (json['gelombang'] is Map) {
      gelombangId = (json['gelombang'] as Map)['id'] as int?;
    }

    return PengajuanModel(
      id: json['id'] as int?,
      siswaId: json['siswa_id'] as int?,
      perusahaanId: perusahaanId,
      gelombangId: gelombangId,
      namaPerusahaan: namaPerusahaan,
      alamat: json['alamat'] as String? ?? '',
      bidangUsaha: json['bidang_usaha'] as String? ?? '',
      namaKontak: json['nama_kontak'] as String? ?? '',
      noTelepon: json['no_telepon'] as String? ?? '',
      catatan: json['catatan'] as String?,
      status: json['status'] as String? ?? 'pending',
      alasanPenolakan: json['alasan_penolakan'] as String?,
      tanggalMulai: json['tanggal_mulai'] as String?,
      tanggalSelesai: json['tanggal_selesai'] as String?,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  /// Body POST /api/pengajuan-pkl — API (StorePengajuanPklRequest) hanya
  /// menerima perusahaan_id + gelombang_id; field lain diabaikan server.
  Map<String, dynamic> toJson() => {
        'perusahaan_id': perusahaanId,
        'gelombang_id': gelombangId,
      };

  // Status label untuk UI
  String get statusLabel {
    switch (status.toLowerCase()) {
      case 'disetujui':
      case 'approved':
        return 'Disetujui';
      case 'ditolak':
      case 'rejected':
        return 'Ditolak';
      default:
        return 'Menunggu';
    }
  }

  bool get isApproved => status.toLowerCase() == 'disetujui' || status.toLowerCase() == 'approved';
  bool get isRejected => status.toLowerCase() == 'ditolak' || status.toLowerCase() == 'rejected';
  bool get isPending => status.toLowerCase() == 'pending' || status.toLowerCase() == 'menunggu';
}
