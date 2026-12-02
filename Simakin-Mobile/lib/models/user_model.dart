/// UserModel — Representasi data user yang login.
///
/// Response /api/login (simakin-api branch develop):
/// {
///   "user": {
///     "id": 3,
///     "name": "Siswa Teladan",
///     "email": null,              ← bisa null untuk siswa yang belum konfirmasi profil
///     "username": "siswa",
///     "role_id": 3,
///     "role": { "id": 3, "nama": "siswa" }   ← object, bukan string langsung
///   },
///   "token": "1|abc123..."
/// }
class UserModel {
  final int id;
  final String name;
  final String? email;    // nullable — siswa yang belum konfirmasi profil belum punya email
  final String username;
  final String role;      // 'siswa', 'guru', 'admin' — di-parse dari role.nama
  final String? nis;      // Nomor Induk Siswa (hanya untuk role siswa)
  final String? kelas;
  final String? avatar;

  const UserModel({
    required this.id,
    required this.name,
    this.email,
    required this.username,
    required this.role,
    this.nis,
    this.kelas,
    this.avatar,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Role bisa berupa object { "id": 3, "nama": "siswa" } atau string langsung
    String roleStr;
    final roleData = json['role'];
    if (roleData is Map) {
      roleStr = roleData['nama'] as String? ?? 'siswa';
    } else {
      roleStr = roleData as String? ?? 'siswa';
    }

    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String?,          // nullable
      username: json['username'] as String? ?? '',
      role: roleStr,
      nis: json['nis'] as String?,
      kelas: json['kelas'] as String?,
      avatar: json['avatar'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'username': username,
        'role': role,
        'nis': nis,
        'kelas': kelas,
        'avatar': avatar,
      };

  /// Identifier tampilan — tampilkan email jika ada, fallback ke username
  String get displayIdentifier => email ?? username;

  /// Apakah user ini seorang siswa
  bool get isSiswa => role == 'siswa';

  /// Apakah user ini seorang guru
  bool get isGuru => role == 'guru';

  /// Apakah user ini seorang admin
  bool get isAdmin => role == 'admin';
}
