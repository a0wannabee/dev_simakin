/// PresensiModel — satu record presensi harian siswa PKL.
///
/// Sumber: simakin-api AbsensiSiswaResource (GET/POST /api/absensi):
/// {
///   "id": 1, "tanggal": "2026-11-20", "status": "hadir|izin|sakit|libur",
///   "latitude": "-7.40", "longitude": "110.40", "foto_masuk": "/storage/...",
///   "jam_masuk": "07:50:00", "jam_shift_mulai": "07:30:00", "jam_shift_selesai": "16:00:00",
///   "keterangan": null, "berkas_pendukung": null, "status_submit": "success|failed",
///   "dikoreksi_oleh": null, "created_at": "2026-11-20T00:50:00.000000Z"
/// }
///
/// Catatan: presensi hanya sekali sehari (jam masuk), API tidak punya jam pulang.
class PresensiModel {
  final int? id;
  final String tanggal; // 'yyyy-MM-dd'
  final String statusKehadiran; // 'hadir' | 'izin' | 'sakit' | 'libur'
  final String? jamMasuk; // 'HH:mm'
  final String? shiftKerja; // '07:30 - 16:00 WIB'
  final String? fotoSelfie; // URL relatif dari API (/storage/...)
  final String? suratFile; // URL relatif berkas pendukung
  final String? keterangan;
  final double? latitude;
  final double? longitude;
  final String? alamatLokasi;
  final String? dikirimPada; // 'HH:mm WIB'
  final String status; // 'terkirim' | 'dikoreksi' | 'gagal'

  const PresensiModel({
    this.id,
    required this.tanggal,
    required this.statusKehadiran,
    this.jamMasuk,
    this.shiftKerja,
    this.fotoSelfie,
    this.suratFile,
    this.keterangan,
    this.latitude,
    this.longitude,
    this.alamatLokasi,
    this.dikirimPada,
    this.status = 'terkirim',
  });

  static String? _hhmm(dynamic v) {
    final s = v?.toString();
    if (s == null || s.length < 5) return null;
    return s.substring(0, 5);
  }

  static double? _num(dynamic v) => v == null ? null : double.tryParse(v.toString());

  factory PresensiModel.fromJson(Map<String, dynamic> json) {
    final mulai = _hhmm(json['jam_shift_mulai']);
    final selesai = _hhmm(json['jam_shift_selesai']);

    String? dikirim;
    final created = DateTime.tryParse(json['created_at']?.toString() ?? '')?.toLocal();
    if (created != null) {
      dikirim =
          '${created.hour.toString().padLeft(2, '0')}:${created.minute.toString().padLeft(2, '0')} WIB';
    }

    String status = 'terkirim';
    if (json['dikoreksi_oleh'] != null) status = 'dikoreksi';
    if (json['status_submit'] == 'failed') status = 'gagal';

    final tanggalRaw = json['tanggal']?.toString() ?? '';

    return PresensiModel(
      id: json['id'] as int?,
      tanggal: tanggalRaw.length >= 10 ? tanggalRaw.substring(0, 10) : tanggalRaw,
      statusKehadiran: json['status']?.toString() ?? 'hadir',
      jamMasuk: _hhmm(json['jam_masuk']),
      shiftKerja: (mulai != null && selesai != null) ? '$mulai - $selesai WIB' : null,
      fotoSelfie: json['foto_masuk']?.toString(),
      suratFile: json['berkas_pendukung']?.toString(),
      keterangan: json['keterangan']?.toString(),
      latitude: _num(json['latitude']),
      longitude: _num(json['longitude']),
      dikirimPada: dikirim,
      status: status,
    );
  }
}
