# Analisis Delay Perpindahan Halaman — SIMAKIN

Tanggal ukur: 25 Nov 2026 · Lingkungan: laptop Windows 11, PHP 8.3 (WinGet), MariaDB XAMPP 10.4,
`php artisan serve` (API, 127.0.0.1:8000), `npm run dev` (web, localhost:5173), Flutter web debug (mobile, localhost:5555).
Semua pengukuran **read-only**: tidak ada kode/config yang diubah, server pembanding dijalankan sementara di port lain lalu dimatikan.

---

## 1. Ringkasan Eksekutif

Delay bukan berasal dari satu halaman tertentu, melainkan dari **biaya dasar setiap request ke API yang sangat mahal (±1,2–2 detik per request)**, lalu **dilipatgandakan** karena:

1. **OPcache PHP tidak aktif** → setiap request mengompilasi ulang seluruh framework Laravel. *(penyebab terbesar, terbukti)*
2. **`php artisan serve` di Windows hanya melayani 1 request dalam satu waktu** → 3–5 request per halaman diproses bergiliran (antre).
3. **Web memanggil API lewat `localhost`**, padahal API hanya mendengar `127.0.0.1` (IPv4) → tiap koneksi mencoba IPv6 dulu (+±200 ms, kadang jauh lebih lama saat server sibuk).
4. **Web dijalankan dengan `npm run dev` (Vite dev server)** → kunjungan pertama ke tiap halaman menunggu 6–8,5 detik untuk kompilasi modul on-demand.

Database **bukan** penyebab utama (3–13 query per request, data masih kecil).

**Dampak terukur di browser (sebelum perbaikan):**

| Aksi | Total | Rincian |
|---|---|---|
| Login admin | **±22,4 dtk** | `csrf-cookie` 13,6 dtk + `login` 8,8 dtk |
| Dashboard admin (setelah login) | **±12 dtk** | 3 request selesai bergiliran di dtk 8,5 / 10,6 / 12,1 |
| Pindah ke Presensi Siswa (pertama) | **16,3 dtk** | Vite dev 6,2 dtk + 5 request API ±10 dtk |
| Pindah ke Pengajuan PKL (pertama) | **12,4 dtk** | Vite dev 8,5 dtk + 2 request API ±3,8 dtk |
| Presensi Siswa (kunjungan kedua) | **9,0 dtk** | Vite sudah cache, tinggal API 3 request ±9 dtk |

**Dengan OPcache aktif (uji pembanding, server yang sama):** per request turun dari **1,2–2,4 dtk → 0,08–0,3 dtk** (5–10× lebih cepat).

---

## 2. Tabel Pengukuran

### 2a. Waktu respons API per request (detik, 5× ukur, data sama, token admin)

| Endpoint | `artisan serve` (saat ini) | `php -S` **tanpa** OPcache (kontrol) | `php -S` **dengan** OPcache | Payload | Query/request |
|---|---|---|---|---|---|
| `/up` (tanpa DB) | 0,68 – 1,55 (pertama 4,27) | 0,40 – 2,05 | **0,12 – 0,23** | 1,8 KB | 0 |
| `/api/user` | 1,19 – 1,56 | 0,53 – 2,44 | **0,09 – 0,23** | 0,4 KB | 3 |
| `/api/pengajuan-pkl` | 0,85 – 1,62 | 1,21 – 1,36 | **0,17 – 0,46** | 3,8 KB | 10 |
| `/api/siswa` | 0,82 – 1,49 | 1,27 – 1,86 | **0,17 – 0,35** | 14,9 KB | 7 |
| `/api/absensi?tanggal=…` | 1,27 – 2,02 | 1,66 – 2,18 | **0,17 – 0,26** | 0,5 KB | 9 |
| `/api/lokasi-pkl` | 1,98 | – | **0,15 – 0,51** (pertama 1,28) | 3,5 KB | 10 |
| `/api/guru` | 2,89 | – | **0,08 – 0,11** | 2,4 KB | 5 |
| `/api/dashboard/admin` | 1,51 | – | **0,08 – 0,12** | 0,2 KB | 4 |
| `/api/absensi/rekap` | 2,54 | – | – | 0,6 KB | 13 |
| `/api/perusahaan` | 1,43 – 1,81 | – | **0,08 – 0,12** | 6,3 KB | 5 |
| `/api/waktu-absen` | 3,02 – 4,33 | – | **0,07 – 0,14** | 0,6 KB | – |
| Siswa `/api/siswa/me` | 6,81 | – | – | 0,5 KB | – |
| Siswa `/api/pengajuan-pkl` | 7,96 | – | – | 1,5 KB | – |

> Kolom kontrol membuktikan perbedaannya karena **OPcache**, bukan karena beda cara menjalankan server.
> Angka 6–8 dtk pada request siswa terjadi saat server sedang melayani request lain (antre).

### 2b. Koneksi `localhost` vs `127.0.0.1` (curl ke `/up`)

| Host | Waktu connect | Total |
|---|---|---|
| `localhost:8000` | **0,20 – 0,22 dtk** | 4,9 – 15,6 dtk (saat server sibuk) |
| `127.0.0.1:8000` | **0,001 dtk** | 1,1 – 3,6 dtk |

### 2c. Request per halaman web (rekaman browser asli)

| Halaman | Request API | Modul Vite (dev) | Catatan |
|---|---|---|---|
| Login | 2 (`csrf-cookie`, `login`) | – | berurutan (wajib) |
| Dashboard admin | 3 + `rekap` per program studi (loop) | – | `AdminDashboard.vue:546` memanggil `/api/absensi/rekap` **sekali per jurusan** |
| Presensi Siswa | 5 (`lokasi-pkl`, `siswa` hal.1, `absensi`, `waktu-absen`, lalu `siswa` hal.2) | 9 | `siswa` hal.2 baru diminta setelah hal.1 selesai (waterfall) |
| Pengajuan PKL | 2 | 6 | |

### 2d. Build produksi web (`vite build`, ke folder temp)

Total **1,2 MB** (89 file). JS utama **121 KB (45 KB gzip)**, Leaflet (peta) sudah dipisah **149 KB (43 KB gzip)**, CSS 45 KB. → Ukuran bundle **bukan** masalah; yang lambat adalah **mode dev**.

---

## 3. Akar Masalah (diurutkan dari dampak terbesar)

### #1 — OPcache PHP tidak aktif  ·  Dampak: SANGAT TINGGI
- **Bukti:** `php -r extension_loaded("Zend OPcache")` → `no`. File `php_opcache.dll` ada di folder ekstensi tapi tidak di-load di
  `C:\Users\ACER\AppData\Local\Microsoft\WinGet\Packages\PHP.PHP.8.3_…\php.ini`. Uji pembanding: 1,2–2,4 dtk → 0,08–0,3 dtk.
- **Kenapa berat:** tanpa OPcache, PHP membaca & mengompilasi ±ratusan file Laravel di **setiap** request.
- **Solusi (tanpa ubah kode):** di `php.ini` tambahkan:
  ```ini
  zend_extension=opcache
  opcache.enable=1
  opcache.enable_cli=1
  opcache.memory_consumption=128
  opcache.validate_timestamps=1   ; tetap baca perubahan kode saat development
  ```
  lalu restart `php artisan serve`.
- **Effort:** 5 menit · **Perkiraan hasil:** tiap request 5–10× lebih cepat.

### #2 — `php artisan serve` (built-in server PHP) memproses 1 request sekaligus  ·  Dampak: TINGGI
- **Bukti:** 3 request Dashboard yang dikirim bersamaan selesai **bergiliran** (8,5 → 10,6 → 12,1 dtk); di halaman Presensi 4 request paralel selesai 3,5 → 5,3 → 6,8 → 7,9 dtk.
- **Catatan:** `PHP_CLI_SERVER_WORKERS` (multi-worker) **tidak didukung di Windows** (hanya Linux/macOS) — jadi tidak bisa jadi solusi di laptop ini. *(tidak diuji karena memang tidak tersedia di Windows)*
- **Solusi:**
  - Jangka pendek: OPcache (#1) membuat antrean ini pendek (5 × 0,2 dtk ≈ 1 dtk, bukan 10 dtk).
  - Untuk UAT/demo yang lebih stabil: jalankan API lewat **Apache XAMPP** (sudah terpasang, mendukung banyak request paralel) atau Laragon/Laravel Herd, dengan OPcache aktif.
- **Effort:** 0 (setelah #1) s/d 30–60 menit (Apache vhost) · **Hasil:** request per halaman tidak lagi antre.

### #3 — Web memanggil API via `localhost`, API hanya listen di `127.0.0.1`  ·  Dampak: SEDANG
- **Bukti:** `simakin-web/.env` → `VITE_API_URL=http://localhost:8000`; `netstat` → API hanya `127.0.0.1:8000` (IPv4). Connect via `localhost` 0,2 dtk vs 0,001 dtk; saat server sibuk total bisa 5–15 dtk.
  Windows/Chrome mencoba `::1` (IPv6) dulu, gagal, lalu jatuh ke IPv4.
- **Solusi (pilih salah satu, tanpa ubah kode):**
  - Akses semuanya via `127.0.0.1`: web di `http://127.0.0.1:5173`, `VITE_API_URL=http://127.0.0.1:8000`, dan di API `.env`:
    `SANCTUM_STATEFUL_DOMAINS=127.0.0.1:5173`, `SESSION_DOMAIN=127.0.0.1`, `FRONTEND_URL=http://127.0.0.1:5173` (cookie login tetap jalan karena host-nya sama).
  - Atau jalankan API supaya juga mendengar IPv6 (mis. lewat Apache yang listen di `localhost`).
- **Effort:** 10 menit · **Hasil:** hilang ±0,2 dtk per koneksi + tidak ada lonjakan saat sibuk.

### #4 — Web dijalankan dalam mode dev (`npm run dev`)  ·  Dampak: SEDANG (kunjungan pertama tiap halaman)
- **Bukti:** pindah ke Presensi pertama kali menunggu **6,2 dtk** untuk 9 modul Vite; Pengajuan **8,5 dtk** untuk 6 modul. Kunjungan kedua: 0 modul.
- **Solusi untuk UAT:** pakai hasil build: `npm run build` lalu `npm run preview` (atau taruh `dist/` di Apache). Bundle produksi hanya 45 KB gzip, halaman berpindah instan dari sisi frontend.
- **Effort:** 2 menit · **Hasil:** hilang 6–8 dtk di kunjungan pertama tiap halaman.

### #5 — Session & cache memakai driver `database`, debug aktif  ·  Dampak: RENDAH
- **Bukti:** `.env`: `SESSION_DRIVER=database`, `CACHE_STORE=database`, `APP_DEBUG=true`, `LOG_LEVEL=debug`; request web bersifat *stateful* (`$middleware->statefulApi()` di `bootstrap/app.php:19`) sehingga tiap request web baca+tulis tabel `sessions`; `config/session.php:117` lottery 2% membersihkan sesi lama di tengah request.
- **Solusi:** `SESSION_DRIVER=file`, `CACHE_STORE=file`, `APP_DEBUG=false` saat demo; `php artisan config:cache` & `route:cache` (jalankan ulang tiap ganti `.env`/route).
- **Effort:** 5 menit · **Hasil:** puluhan ms per request (kecil dibanding #1–#4). *(config/route cache tidak diukur karena menulis file ke repo)*

### #6 — Pola pemanggilan API di frontend  ·  Dampak: RENDAH sekarang, NAIK saat data bertambah
- **Dashboard admin:** `simakin-web/src/views/admin/AdminDashboard.vue:546` memanggil `/api/absensi/rekap` **per program studi** (10 prodi = 10 request). → Gabungkan jadi 1 request yang mengembalikan rekap per jurusan.
- **Pagination berantai:** `src/utils/siswa.js:4-14` (`fetchAllPages`) mengambil halaman 1 dulu, baru halaman 2..n. Semua halaman `/api/siswa` diambil walau yang ditampilkan hanya 9 baris. → Sediakan endpoint ringkas/filter di backend atau naikkan `per_page`.
- **Sudah baik:** route di-lazy-load, `/api/user` hanya diambil sekali (`router/index.js:350`), ada cache request 60 dtk (`utils/requestCache`).

### #7 — Potensi lambat di backend saat data membesar  ·  Dampak: RENDAH sekarang (data kecil)
- **N+1 query:** `simakin-api/app/Http/Controllers/GuruController.php:184-185` (`siswaBimbingan`) menjalankan 1 query absensi **per siswa bimbingan**. → Ambil absensi semua siswa sekaligus (`whereIn('siswa_id', …)`).
- **Ambil semua baris:** `AbsensiSiswaController@rekap` memanggil `$query->get()` lalu mengelompokkan di PHP. → Gunakan `GROUP BY` + `COUNT` di SQL.
- **Index tidak terpakai:** filter `whereDate('tanggal', …)` (`AbsensiSiswaController.php:57-63`) membungkus kolom dengan fungsi sehingga index `absensi_unique_siswa_tanggal (siswa_id, tanggal)` tidak dipakai untuk filter tanggal saja. → Pakai `where('tanggal', $tgl)` + index tunggal `tanggal`. Kolom `status` di `pengajuan_pkl`/`lokasi_pkl` juga belum ber-index.
- **MariaDB XAMPP:** `innodb_buffer_pool_size` = **16 MB** (default kecil), `skip_name_resolve` = OFF. Belum berdampak dengan data sekarang; naikkan ke 256 MB+ dan aktifkan `skip-name-resolve` bila data besar.

### #8 — Aplikasi mobile (Flutter web)  ·  Dampak: SEDANG (khusus saat demo mobile)
- Jalan dalam **mode debug** (`flutter run`) → lebih lambat dari release.
- `lib/services/api_client.dart:45-46` mencetak seluruh body request/response ke console (`LogInterceptor`, hanya di debug).
- `google_fonts` mengunduh font Poppins dari internet saat pertama dibuka.
- Tiap layar memanggil API yang sama lambatnya (#1–#2). *(base URL mobile sudah `127.0.0.1`, jadi tidak kena masalah #3)*
- **Solusi demo:** `flutter run -d chrome --web-port 5555 --release`. Jangka menengah: bundle font Poppins sebagai asset.

---

## 4. Quick Win sebelum UAT dengan Client (tanpa ubah kode aplikasi)

| # | Langkah | Waktu | Perkiraan hasil |
|---|---|---|---|
| 1 | **Aktifkan OPcache** di `php.ini` (5 baris di atas), restart API | 5 mnt | Tiap request 1,2–2 dtk → 0,1–0,3 dtk |
| 2 | Web pakai **build**: `npm run build` → `npm run preview` | 2 mnt | Hilang 6–8 dtk saat pertama buka halaman |
| 3 | Samakan host ke **`127.0.0.1`** (web + `VITE_API_URL` + `SANCTUM_STATEFUL_DOMAINS`/`SESSION_DOMAIN`/`FRONTEND_URL`) | 10 mnt | Hilang delay IPv6 per koneksi |
| 4 | `.env` API: `APP_DEBUG=false`, `SESSION_DRIVER=file`, `CACHE_STORE=file`; lalu `php artisan config:cache` | 5 mnt | Sedikit lebih cepat, tampilan error tidak bocor ke client |
| 5 | Mobile demo pakai `--release` | 1 mnt | UI lebih responsif |
| 6 | Pastikan MySQL XAMPP sudah jalan & `php artisan migrate` sudah dijalankan sebelum demo | – | Mencegah error/timeout |

**Perkiraan setelah langkah 1–3:** login dari ±22 dtk → ±1 dtk; pindah halaman dari 9–16 dtk → **±1–2 dtk** (perhitungan: 3–5 request × 0,1–0,3 dtk, tanpa kompilasi Vite). *(estimasi berbasis pengukuran per-request di atas, belum diukur end-to-end di browser)*

---

## 5. Perbaikan Jangka Menengah & Panjang

**Menengah (1–2 sprint)**
- Jalankan API di web server sungguhan (Apache/Nginx + PHP-FPM, OPcache on) — juga untuk server UAT/produksi.
- Satukan request Dashboard (rekap per jurusan dalam 1 endpoint) dan sediakan endpoint ringkas untuk halaman yang kini menarik semua `/api/siswa`.
- Perbaiki N+1 di `GuruController@siswaBimbingan`, agregasi `rekap` di SQL, ganti `whereDate` + tambah index `absensi_siswa(tanggal)`, `pengajuan_pkl(status)`, `lokasi_pkl(status, guru_id)`.
- Mobile: bundle font sebagai asset, matikan body logging, build release untuk demo.

**Panjang**
- Session/cache pakai Redis; `php artisan optimize` di deploy.
- Monitoring performa (Laravel Telescope di dev, slow query log MariaDB).
- Skeleton/loading state per bagian supaya halaman langsung tampil sambil data dimuat.

---

## 6. Yang Tidak/Belum Bisa Diukur
- `PHP_CLI_SERVER_WORKERS` — tidak didukung PHP di Windows, jadi tidak diuji.
- Efek `php artisan config:cache`/`route:cache` dan perubahan `.env` (driver file, APP_DEBUG) — tidak diukur karena menulis file/konfigurasi di repo (analisis read-only).
- Rekaman jaringan headless (Playwright) — tidak dipakai; pengukuran browser dilakukan di Chrome bawaan aplikasi dengan Resource Timing API.
- Performa dengan data besar (ratusan siswa / ribuan presensi) — data uji sekarang kecil (±21 siswa, 7 presensi), dampak #6–#7 masih perkiraan.
- Kondisi jaringan/HP asli (Android) — belum diuji; analisis mobile berbasis pembacaan kode.
