import 'package:flutter/foundation.dart';

/// AppConfig — Konfigurasi global aplikasi SimakIn.
///
/// ─── CARA MENJALANKAN BACK-END LARAVEL ──────────────────────────────────────
/// Jalankan script PowerShell berikut dari root project:
///   .\scripts\setup_backend.ps1
///
/// Script tersebut akan otomatis:
///   1. Clone repo Laravel dari GitHub (jika belum ada)
///   2. Copy .env.example → .env dan generate APP_KEY
///   3. Install dependencies via Composer
///   4. Jalankan: php artisan serve (listen di 127.0.0.1:8000)
///
/// ─── CARA KONFIGURASI URL BACKEND ───────────────────────────────────────────
/// MODE DEVELOPMENT (default — cukup jalankan script di atas):
///   • Web (Chrome/Edge)    → http://127.0.0.1:8000/api  ✓ otomatis
///   • Android Emulator     → http://10.0.2.2:8000/api   ✓ otomatis
///
/// MODE HP FISIK (jika ingin test di perangkat nyata via USB/WiFi):
///   → Jalankan backend dengan: php artisan serve --host=0.0.0.0
///   → Ganti [_physicalDeviceIp] di bawah dengan IP komputer (cek: ipconfig)
///   → Contoh: '192.168.1.100'
///
/// MODE PRODUKSI: Ganti baseUrl dengan domain/IP server Laravel.
class AppConfig {
  AppConfig._();

  // ─── BACKEND PORT ────────────────────────────────────────────────────────────
  /// Port tempat `php artisan serve` berjalan (default: 8000).
  /// Kalau port 8000 dipakai proyek lain, jalankan API di port lain lalu:
  ///   flutter run -d chrome --web-port 5555 --dart-define=API_PORT=8010
  static const int backendPort = int.fromEnvironment('API_PORT', defaultValue: 8000);

  // ─── PHYSICAL DEVICE IP (Ubah hanya saat testing di HP fisik) ───────────────
  /// IP komputer yang menjalankan Laravel BE saat pakai HP fisik.
  /// Contoh: '192.168.1.100' atau '10.0.1.5'
  /// TIDAK perlu diubah saat run di emulator atau web browser.
  static const String _physicalDeviceIp = '10.0.2.2';

  // ─── BASE URL ───────────────────────────────────────────────────────────────
  static String get baseUrl {
    if (kIsWeb) {
      // Web (Chrome/Edge): Laravel serve di komputer yang sama → localhost
      return 'http://127.0.0.1:$backendPort/api';
    }
    // Android Emulator: 10.0.2.2 adalah alias untuk host machine (localhost)
    // HP Fisik: ganti _physicalDeviceIp dengan IP komputer
    return 'http://$_physicalDeviceIp:$backendPort/api';
  }

  // ─── TIMEOUTS ───────────────────────────────────────────────────────────────
  static const int connectTimeoutSeconds = 15;
  static const int receiveTimeoutSeconds = 20;
  static const int sendTimeoutSeconds = 15;

  // ─── STORAGE KEYS ───────────────────────────────────────────────────────────
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';

  // ─── APP METADATA ───────────────────────────────────────────────────────────
  static const String appName = 'SimakIn';
  static const String appVersion = '1.0.0';
  static const String schoolName = 'SMKN 1 Magelang';
}
