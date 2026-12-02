# SimakIn — SMKN 1 Magelang

Aplikasi Flutter untuk Sistem Manajemen Inventaris SMKN 1 Magelang.

---

## 🚀 Cara Menjalankan (Development)

### Prasyarat

| Tool | Minimum | Cek |
|---|---|---|
| Flutter | 3.x | `flutter --version` |
| PHP | 8.1 | `php -v` |
| Composer | 2.x | `composer -V` |
| Git | — | `git --version` |

---

### Langkah 1 — Setup & Jalankan Back-End Laravel

> **Cukup satu perintah, tanpa perlu atur IP!**

```powershell
# Dari root folder project Flutter
.\scripts\setup_backend.ps1
```

Script ini otomatis:
1. Clone repo Laravel dari GitHub (jika belum ada)
2. Copy `.env.example` → `.env`
3. `composer install`
4. `php artisan key:generate`
5. Tanya apakah ingin jalankan migrasi
6. `php artisan serve --host=127.0.0.1 --port=8000`

> **Repo backend:** `https://github.com/Proyek-Aplikasi-Dasar/simakin-api.git` — sudah dikonfigurasi otomatis di script.

---

### Langkah 2 — Jalankan Flutter App

Buka terminal baru (backend tetap berjalan di terminal pertama):

```bash
# Di dalam folder project_smkn1
flutter run -d chrome
```

Flutter sudah dikonfigurasi otomatis:
- **Web (Chrome)** → `http://127.0.0.1:8000/api` ✓

---

## 🔧 Konfigurasi URL Backend

File konfigurasi: [`lib/config/app_config.dart`](lib/config/app_config.dart)

| Target | URL | Keterangan |
|---|---|---|
| Web (Chrome) | `http://127.0.0.1:8000/api` | Otomatis, tanpa konfigurasi |
| Android Emulator | `http://10.0.2.2:8000/api` | Otomatis (alias host machine) |
| HP Fisik | `http://<IP_KOMPUTER>:8000/api` | Ubah `_physicalDeviceIp` di `app_config.dart` |

Untuk HP fisik, jalankan backend dengan:
```bash
php artisan serve --host=0.0.0.0 --port=8000
```

---

## 📁 Struktur Project

```
project_smkn1/
├── lib/
│   ├── config/
│   │   └── app_config.dart      # Konfigurasi URL backend & app
│   ├── services/
│   │   ├── api_client.dart      # HTTP client (Dio) + interceptor
│   │   ├── auth_service.dart    # Autentikasi (login/logout)
│   │   └── token_service.dart   # Manajemen token Sanctum
│   ├── models/
│   ├── providers/
│   ├── screens/
│   └── main.dart
├── scripts/
│   └── setup_backend.ps1        # Script setup backend Laravel
└── backend/                     # Folder clone repo Laravel (di-generate oleh script)
```

---

## ❓ Troubleshooting

**Backend tidak bisa diakses dari Flutter web?**
- Pastikan `php artisan serve` sudah berjalan di terminal lain
- Cek apakah port 8000 sudah dipakai: `netstat -ano | findstr :8000`
- Tambahkan CORS di Laravel: pastikan `config/cors.php` mengizinkan `http://localhost:*`

**`composer` tidak dikenali?**
- Download dari https://getcomposer.org/download/
- Restart terminal setelah instalasi

**Script tidak bisa dijalankan?**
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```
