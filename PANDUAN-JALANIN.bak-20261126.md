# Panduan Jalanin SimakIn (API + Web + Mobile)

Folder kerja: `D:\MEEE\TRPL\sem 3\PAD1\dev`

| Folder | Isi | Jalan di |
|---|---|---|
| `simakin-api` | Backend Laravel (database, semua data) | http://127.0.0.1:8000 |
| `simakin-web` | Web admin & guru (Vue) | http://localhost:5173 |
| `Simakin-Mobile` | App siswa (Flutter) | Chrome port 5555 / emulator / HP |

Mobile dan web **sama-sama baca/tulis ke API yang sama**. Jadi data yang diinput dari mobile langsung kelihatan di web.

---

## SETIAP KALI MAU NGODING (urut dari atas)

### 1. Nyalain database
Buka **XAMPP Control Panel**, terus klik **Start** di baris **MySQL**.
(Apache gak perlu.)

### 2. Buka VS Code
Buka folder `D:\MEEE\TRPL\sem 3\PAD1\dev`.
Siapin **3 terminal**: menu **Terminal → New Terminal**, terus klik tombol **+** buat nambah.

### 3. Terminal 1: API
```powershell
cd "D:\MEEE\TRPL\sem 3\PAD1\dev\simakin-api"
php artisan serve
```
Biarin terminal ini tetap jalan (jangan ditutup).
> Kalau mau dites dari HP asli: pakai `php artisan serve --host=0.0.0.0`

### 4. Terminal 2: Web admin
```powershell
cd "D:\MEEE\TRPL\sem 3\PAD1\dev\simakin-web"
npm run dev
```
Buka browser ke **http://localhost:5173** (pakai `localhost`, jangan `127.0.0.1`).

### 5. Terminal 3: App mobile (di Chrome)
```powershell
cd "D:\MEEE\TRPL\sem 3\PAD1\dev\Simakin-Mobile"
flutter run -d chrome --web-port 5555
```
- Penulisan foldernya **harus persis `Simakin-Mobile`** (S dan M huruf besar).
- **Wajib `--web-port 5555`**. Kalau pakai port lain, bakal ditolak API (CORS).
- Chrome kebuka sendiri. Biar tampilannya kayak HP: tekan **F12**, terus klik ikon HP (Toggle device toolbar).
- Pas kodenya diubah, tekan **r** di terminal ini buat reload, **R** buat restart, **q** buat stop.

> Kalau `flutter` "not recognized": restart laptop sekali. Darurat: jalanin dulu
> `$env:Path += ";C:\Users\ACER\dev\flutter\bin"`

---

## AKUN LOGIN (data contoh)

| Peran | Username | Password | Login di |
|---|---|---|---|
| Admin | `admin` | `admin123` | Web |
| Guru | `guru` | `guru123` | Web |
| Siswa (buat tes) | `siswa` | `siswa123` | Mobile |
| Siswa lain | `0012345` s/d `0012364` (NIS) | `password123` | Mobile |

---

## CARA NGETES "INPUT DI MOBILE → MUNCUL DI WEB"

1. **Mobile** (login siswa): Ajukan Tempat PKL → pilih perusahaan → Kirim.
   **Web** (login admin): menu **Pengajuan PKL**, pengajuannya muncul. Approve dari situ.
2. **Mobile**: Presensi Harian → ambil selfie → Presensi Sekarang.
   **Web**: menu **Presensi Siswa**, presensinya muncul (ada foto + lokasi).

Catatan:
- Siswa yang baru pertama login harus **Lengkapi Profil** dulu sebelum bisa pengajuan/presensi.
- Presensi cuma bisa kalau siswa udah punya **penempatan PKL aktif** dan tanggalnya masuk **periode praktik** gelombang.
- Presensi cuma bisa **1x sehari**.

---

## RESET DATA (kalau datanya udah berantakan)
```powershell
cd "D:\MEEE\TRPL\sem 3\PAD1\dev\simakin-api"
php artisan migrate:fresh --seed
```
⚠️ Semua data dihapus dan diganti data contoh awal. Akibatnya:
- akun `siswa` balik jadi belum konfirmasi profil, belum punya penempatan
- tanggal praktik Gelombang 1 balik ke **5 Jan 2027**, jadi presensi bakal ditolak sampai tanggal itu
  (buat tes, ubah `praktik_mulai` gelombang lewat web admin → Data Master → Gelombang)

---

## MASALAH YANG SERING MUNCUL

| Masalah | Solusi |
|---|---|
| `flutter` not recognized | Restart laptop. Darurat: `$env:Path += ";C:\Users\ACER\dev\flutter\bin"` |
| Flutter error ratusan baris (`Matrix4`, `Geolocator` not defined) | `cd` pakai `Simakin-Mobile` yang huruf besar, terus `flutter clean`, `flutter pub get`, run lagi |
| App mobile: "Tidak dapat terhubung ke server" | API (Terminal 1) belum jalan / MySQL XAMPP belum Start |
| Login mobile: CORS / "CSRF token mismatch" | Pastikan run pakai `--web-port 5555` |
| Web: "Server tidak dapat dihubungi" | API belum jalan |
| API error `SQLSTATE ... Connection refused` | MySQL di XAMPP belum Start |
| `npm run dev` error package.json | Lagi di folder yang salah. Harus di `simakin-web` |

---

## STATUS PEKERJAAN (per 20 Nov 2026)

Sudah nyambung ke API (di branch lokal **`feat/connect-api`** repo Simakin-Mobile, **belum di-commit/push**):
- ✅ Lengkapi & konfirmasi profil siswa
- ✅ Pengajuan PKL (daftar perusahaan dari API, kirim, status)
- ✅ Presensi harian (selfie, GPS, izin/sakit + surat, riwayat)

Belum:
- ❌ Jurnal harian (API belum punya endpoint-nya)
- ❌ Card status di Home mobile masih tulisan tetap
- ⚠️ Jam presensi di API kesimpen pakai UTC (perlu ganti `timezone` ke `Asia/Jakarta` di `simakin-api/config/app.php`)

Perubahan lokal di repo lain (belum commit):
- `simakin-api/config/cors.php`: izin buat port 5555 (biar mobile bisa jalan di Chrome).
  Kalau mau dibatalin: `cd simakin-api` → `git checkout config/cors.php`

Belum bisa jalan di emulator Android, karena Android SDK belum lengkap (platform & build-tools belum ke-install).
