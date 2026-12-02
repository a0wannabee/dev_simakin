# Panduan Menjalankan SIMAKIN di Laptop (dari awal)

Dibuat 20 Nov 2026, diperbarui 26 Nov 2026. Folder kerja: `D:\MEEE\TRPL\sem 3\PAD1\dev`
Isi folder:
- `simakin-api` (Laravel, branch `develop`)
- `simakin-web` (Vue, branch `draft`)
- `Simakin-Mobile` (Flutter, branch `mobile-cek`)

> ATURAN: commit dan push ke GitHub kamu lakukan sendiri. Jangan commit `simakin-api/config/cors.php` (itu edit tes lokal untuk Chrome port 5555).

---

## 0. Persiapan sekali saja (cek kalau ada yang hilang)

| Yang dibutuhkan | Cek dengan | Harusnya |
|---|---|---|
| PHP + Composer | `php -v` | PHP 8.3 |
| OPcache PHP | `php -r "echo extension_loaded('Zend OPcache') ? 'AKTIF' : 'BELUM';"` | AKTIF |
| Node.js | `node -v` | ada versi |
| Flutter | `flutter --version` | 3.50.1 |
| XAMPP (MySQL) | Control Panel | MySQL bisa Start |

Catatan:
- Flutter ada di `C:\Users\ACER\dev\flutter`. Kalau `flutter` "not recognized" di terminal, jalankan dulu:
  `$env:Path += ";C:\Users\ACER\dev\flutter\bin"`
  (permanen setelah VS Code ditutup total atau laptop restart).
- **OPcache bikin API jauh lebih cepat** (per request dari sekitar 0,3 sampai 0,9 detik menjadi sekitar 0,03 sampai 0,07 detik). Pengaturannya ada di file `php.ini` (bukan `php.ini-development`) di
  `C:\Users\ACER\AppData\Local\Microsoft\WinGet\Packages\PHP.PHP.8.3_Microsoft.Winget.Source_8wekyb3d8bbwe\php.ini`
  yaitu baris `zend_extension=opcache` tanpa tanda `;` dan di bawah `[opcache]` ada `opcache.enable=1` dan `opcache.enable_cli=1`. Backup file lama: `php.ini.bak-sebelum-opcache-20261126`. Setelah mengubah `php.ini`, restart `php artisan serve`.
- Ekstensi PHP `gd` belum aktif. Aktifkan `extension=gd` di `php.ini` supaya export Excel/gambar aman. Kalau `php -m | findstr gd` kosong dan kamu perlu `composer install`, pakai `composer install --ignore-platform-req=ext-gd`.
- `simakin-api/config/cors.php` lokal juga mengizinkan port 5556 (bekas tes lama, boleh dihapus).
- Android SDK belum lengkap. Tidak wajib kalau pakai Chrome (lihat bagian 4).

---

## 1. Nyalakan database

Buka **XAMPP Control Panel**, klik **Start** di baris **MySQL**.
Database `simakin` sudah ada dan sudah di-seed. **Jangan** jalankan `php artisan migrate:fresh --seed` kecuali memang mau reset (data tes akan hilang).

## 2. Jalankan API (terminal 1)

```
cd "D:\MEEE\TRPL\sem 3\PAD1\dev\simakin-api"
php artisan migrate
php artisan serve --host=0.0.0.0
```
- `php artisan migrate` aman dijalankan tiap habis `git pull`. Kalau ada migration baru, ia akan jalan. Kalau tidak ada, tidak terjadi apa-apa. Kalau dilewati padahal ada migration baru, login bisa error 500 (kolom `last_login_at` tidak ada).
- Biarkan terminal ini terbuka. Alamat: http://127.0.0.1:8000
- Kalau port 8000 sudah dipakai, berarti API sudah jalan, tidak usah dobel.
- Di `.env` API tambahkan `APP_TIMEZONE=Asia/Jakarta` kalau belum ada (barisnya ada di `.env.example`).

## 3. Jalankan web admin/guru (terminal 2)

Ada dua mode. Pilih salah satu, jangan jalan bersamaan (keduanya memakai port 5173).

**Mode ngoding** (kode berubah langsung terlihat, tapi pindah halaman lebih lambat karena compile saat dibuka):
```
cd "D:\MEEE\TRPL\sem 3\PAD1\dev\simakin-web"
npm run dev
```

**Mode demo/UAT** (jauh lebih cepat, memakai hasil build):
```
cd "D:\MEEE\TRPL\sem 3\PAD1\dev\simakin-web"
npm run build
npm run preview -- --port 5173 --strictPort
```
- Matikan `npm run dev` dulu (Ctrl+C). `--strictPort` membuat preview gagal kalau port 5173 masih terpakai, bukan pindah port diam-diam. Port harus 5173 karena API hanya mengizinkan web dari `localhost:5173`. Kalau pakai port lain (mis. 4173), web menampilkan "Server tidak dapat dihubungi".
- Kalau kode web berubah, jalankan `npm run build` lagi supaya terlihat.

Buka http://localhost:5173 (pakai `localhost`, bukan 127.0.0.1).
Login: `admin` / `admin123` atau `guru` / `guru123`.
`npm` hanya untuk folder web. Folder mobile tidak punya npm.

## 4. Jalankan app mobile (terminal 3)

### Cara A: di Chrome (tanpa Android SDK)
```
$env:Path += ";C:\Users\ACER\dev\flutter\bin"
cd "D:\MEEE\TRPL\sem 3\PAD1\dev\Simakin-Mobile"
flutter pub get
flutter run -d chrome --web-port 5555
```
- Wajib `--web-port 5555`. Port lain ditolak API (CORS).
- Itu bergantung pada edit lokal `simakin-api/config/cors.php` (izin untuk `localhost:5555`). Jangan di-commit. Balikin dengan `git restore config/cors.php` di folder API (efeknya mobile versi Chrome kena CORS lagi).
- Pakai nama folder persis `Simakin-Mobile` (huruf besar). Salah huruf besar-kecil bisa bikin package tidak terbaca.
- **Tampilan HP: pakai mode HP bawaan Chrome, bukan extension simulator.** Extension me-zoom atau membungkus app sehingga klik meleset dan tampilan tidak pas. Caranya: buka `http://localhost:5555`, tekan **F12**, lalu **Ctrl+Shift+M**, pilih device (mis. Pixel 7 atau iPhone 14 Pro), zoom 100% atau "Fit to window", lalu tekan **F5** sekali supaya Flutter menghitung ulang ukuran layar.
- Untuk demo yang lebih cepat: `flutter run -d chrome --web-port 5555 --release`.
- Di terminal Flutter: `r` hot reload, `R` hot restart, `q` berhenti. Setelah menambah package di `pubspec.yaml`, tekan `q` lalu `flutter pub get` dan jalankan lagi (reload tidak cukup).
- Kamera dan lokasi minta izin browser, klik Allow.
- Kalau compile di Chrome gagal dengan ratusan error (Matrix4, GoogleFonts, dll): penyebabnya cache build rusak. Solusi: `flutter clean`, `flutter pub get`, lalu jalankan lagi dari folder `Simakin-Mobile` (huruf besar S dan M).

### Cara B: emulator atau HP Android
Butuh Android SDK lengkap (platforms, build-tools, emulator + image). Download beberapa GB, lisensi harus diterima sendiri:
```
$env:ANDROID_SDK_ROOT = "C:\Users\ACER\AppData\Local\Android\Sdk"; $env:ANDROID_HOME = $env:ANDROID_SDK_ROOT; $env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
& "C:\Users\ACER\AppData\Local\Android\Sdk\cmdline-tools\latest\bin\android.exe" --sdk="C:\Users\ACER\AppData\Local\Android\Sdk" sdk install emulator build-tools/36.1.0 platforms/android-36 system-images/android-36/google_apis/x86_64
flutter doctor --android-licenses
```
Kalau error `adb.exe` terkunci: `taskkill /F /IM adb.exe`, lalu ulang.
Ada variabel lama `ANDROID_SDK_ROOT = D:\AndroidSDK` (folder tidak ada), perbaiki permanen:
`[Environment]::SetEnvironmentVariable('ANDROID_SDK_ROOT', 'C:\Users\ACER\AppData\Local\Android\Sdk', 'User')`
Untuk HP fisik: satu WiFi dengan laptop, jalankan API pakai `--host=0.0.0.0`, isi IP laptop di `lib/config/app_config.dart` (`_physicalDeviceIp`). Emulator otomatis pakai `10.0.2.2:8000`.

---

## 5. Cara mengetes

1. Di mobile login `siswa` / `siswa123`.
2. Presensi: foto selfie + lokasi, lalu Kirim.
3. Di web admin (localhost:5173), menu **Presensi Siswa**, datanya harus muncul.
4. Pengajuan PKL dari mobile muncul di web menu **Pengajuan PKL**.

Akun lain: siswa NIS `0012345` dst. password `password123`. Siswa hasil import Excel: username dan sandi = NIS.
Akun seed `guru` tidak punya NIP, jadi halaman guru yang mencari guru lewat NIP (Dashboard, Presensi Siswa) kosong untuk akun ini. Guru hasil seeder lain login memakai NIP, sandi `password123`.

Data contoh untuk import: `data-siswa-import.xlsx` (20 siswa, kolom sesuai template). Aturan import siswa: NIS dan NISN diisi sebagai teks, `jurusan` memakai kode jurusan yang ada (mis. TJKT, DKV, TKR, TITL, TP, DPIB), `gelombang` harus persis sama dengan nama gelombang (mis. `Gelombang 1`), tanggal lahir teks `YYYY-MM-DD`, telepon sebagai teks berawalan 0.

---

## 6. Status integrasi (26 Nov 2026)

| Fitur | Mobile | API | Web |
|---|---|---|---|
| Profil siswa (konfirmasi) | tersambung | siap | - |
| Pengajuan PKL | tersambung | siap | tersambung |
| Presensi | tersambung | siap | tersambung |
| Home (tempat PKL, pembimbing) | tersambung | siap | - |
| Jurnal | UI saja | **belum ada endpoint** | **kosong** |
| Penilaian Bulanan, Nilai Akhir | belum ada (pesan "belum tersedia") | belum ada | - |

Sudah diperbaiki teman di `develop` (commit 25 Nov), belum diuji ulang end to end: import Excel tidak lagi ditolak, sandi akun import = NIS (siswa) dan NIP (guru), kuota dicek saat approve, presensi guru dibatasi ke siswa bimbingannya, `config/app.php` dan `.env.example` menyentuh timezone (`APP_TIMEZONE`). Cek hasilnya lewat UAT.

Yang belum dikerjakan atau belum dicek:
- Jurnal: butuh tabel + endpoint di API, lalu web dan mobile.
- Halaman guru "Siswa Bimbingan" (menu ada, route belum, per UAT 24 Nov).
- Verifikasi pengajuan di web: radio keputusan masih default "Diterima".
- Filter bidang usaha di mobile (data `bidang_usaha` sudah dikirim API).
- Jam masuk presensi: `config/app.php` API sekarang `Asia/Jakarta` (`.env` belum punya baris `APP_TIMEZONE`), jadi selisih 7 jam kemungkinan sudah beres. Cek sekali di presensi.

## 7. Data tes di database lokal (bukan di seeder)

- Akun `siswa` sudah terkonfirmasi, punya pengajuan yang di-approve, dan sudah presensi.
- Tanggal mulai praktik Gelombang 1 dimajukan ke 2026-11-01 (aslinya 2027-01-05).
- Reset ke data awal: `php artisan migrate:fresh --seed` di folder `simakin-api`. Setelah reset, presensi akan ditolak lagi karena periode praktik belum mulai.
- Sebelum eksperimen yang mengubah data, backup dulu:
  `C:\xampp\mysql\bin\mysqldump.exe -u root simakin > backup-simakin.sql`

## 8. Masalah yang sudah pernah terjadi

| Gejala | Penyebab | Solusi |
|---|---|---|
| `flutter` not recognized | Terminal/VS Code lama belum baca PATH baru | Paste `$env:Path += ";C:\Users\ACER\dev\flutter\bin"` atau tutup VS Code total lalu buka lagi |
| `npm error package.json` | Salah folder (di folder mobile) | `npm` hanya di `simakin-web` |
| Presensi ditolak "periode praktik tidak aktif" | Tanggal gelombang belum mulai | Majukan tanggal praktik di DB lokal |
| Android SDK tidak ketemu | SDK belum lengkap | Cara B atau pakai Chrome |
| CORS / CSRF di Chrome | Port web tidak diizinkan API | Pakai `--web-port 5555` |
| Web "Server tidak dapat dihubungi" setelah `npm run preview` | Preview jalan di port 4173, API hanya izinkan 5173 | `npm run preview -- --port 5173 --strictPort` (matikan `npm run dev` dulu) |
| Login 500 "Unknown column last_login_at" | Habis `git pull` belum `php artisan migrate` | `php artisan migrate` (bukan `migrate:fresh`) |
| Sistem lambat, tiap pindah halaman 9 sampai 16 detik | OPcache PHP mati (atau diubah di file yang salah), web pakai `npm run dev`, akses lewat `localhost` | Aktifkan OPcache di `php.ini` yang benar, pakai mode demo (`build` + `preview`), restart `php artisan serve` |
| OPcache tetap "BELUM" | Yang diedit `php.ini-development`, bukan `php.ini` | Edit `php.ini` (tanpa embel-embel), simpan, restart `php artisan serve` |
| App mobile di Chrome tidak bisa diklik atau tidak full | Extension simulator me-zoom tampilan, klik meleset | Pakai F12, Ctrl+Shift+M, pilih device, zoom 100%, F5 |
| Jam masuk salah 7 jam | Timezone API `UTC` | Set `APP_TIMEZONE=Asia/Jakarta` di `.env` dan cek `config/app.php` |
| Login web gagal | Pakai 127.0.0.1 | Pakai `localhost:5173` |
| Import siswa gagal per baris | Jurusan atau gelombang tidak ada di DB, telepon atau NISN sebagai angka | Pakai kode jurusan dan nama gelombang yang ada, isi sebagai teks (lihat bagian 5) |

## 9. Update kode, reset, dan keamanan

Update dari GitHub (per folder repo, jangan pindah branch kerja kamu):
- Web dan mobile: `git status` lalu `git pull`. Habis pull, kalau `package.json` berubah jalankan `npm install` (web), kalau `pubspec.yaml` berubah jalankan `flutter pub get` (mobile).
- API: `git stash`, `git pull`, `git stash pop`, lalu `php artisan migrate`. Kalau `composer.json` atau `composer.lock` berubah, jalankan `composer install`. `stash` menyimpan edit lokal `cors.php` sementara.

Lain-lain:
- Balikin CORS lokal: `cd simakin-api` lalu `git restore config/cors.php`.
- Lihat perubahan: `git status` di folder repo terkait.
- Jangan pakai `git reset --hard` atau `git checkout .` kalau ada kerjaan yang belum di-commit.
- Commit dan push kamu jalankan sendiri.

## 10. Dokumen lain

- `UAT-SIMAKIN-hasil.xlsx` (hasil UAT, 57 kasus) dan `UAT_SimakIn.xlsx` untuk pengujian bersama klien.
- `ANALISIS-DELAY-SIMAKIN.md` (analisis kenapa lambat dan solusinya).
- `PANDUAN-DEPLOY-HOSTINGER.md` (langkah deploy API, web, dan database ke Hostinger Business; mobile berupa APK atau Flutter web).
