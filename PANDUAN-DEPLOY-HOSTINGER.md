# Panduan Deploy SIMAKIN ke Hostinger Business

Contoh domain di panduan ini: **`domainmu.com`** (ganti dengan domain kamu).

| Bagian | Alamat online | Isi |
|---|---|---|
| API Laravel | `https://api.domainmu.com` | repo `simakin-api` |
| Web admin & guru | `https://simakin.domainmu.com` | hasil `npm run build` dari `simakin-web` |
| App siswa | APK Android (atau web: `https://siswa.domainmu.com`) | `Simakin-Mobile` |

Hostinger Business sudah punya: SSH, Git, Composer, PHP 8.x pilihan, MySQL, SSL gratis, Cron Job, LiteSpeed + OPcache (jadi jauh lebih cepat dari `php artisan serve` di laptop).

> Yang **tidak** ada di shared hosting: Node.js untuk build dan proses background yang jalan terus.
> Jadi web & mobile **di-build di laptop**, lalu hasilnya di-upload; antrian notifikasi dijalankan lewat Cron.

---

## 0. Persiapan di hPanel (sekali saja)

1. **Domain / subdomain**: hPanel → *Domains → Subdomains* → buat:
   - `api` → folder `public_html/api`
   - `simakin` → folder `public_html/simakin`
   - (opsional) `siswa` → folder `public_html/siswa`
2. **SSL**: hPanel → *Security → SSL* → pasang SSL gratis untuk domain + semua subdomain.
3. **PHP**: hPanel → *Advanced → PHP Configuration* → pilih **PHP 8.3** (minimal 8.2 untuk Laravel 12).
   Pastikan ekstensi aktif: `pdo_mysql`, `mbstring`, `openssl`, `fileinfo`, `zip`, **`gd`**, `intl`.
4. **Database**: hPanel → *Databases → MySQL Databases* → buat database + user + password.
   Catat: nama DB (mis. `u123456789_simakin`), user, password, host (biasanya `localhost`).
5. **SSH**: hPanel → *Advanced → SSH Access* → aktifkan, catat host, port (biasanya `65002`), username.

---

## 1. Deploy API (`simakin-api`)

### 1a. Ambil kode lewat SSH
Dari PowerShell di laptop:
```powershell
ssh -p 65002 u123456789@IP_SERVER_HOSTINGER
```
Di server:
```bash
cd ~
git clone -b develop https://github.com/Proyek-Aplikasi-Dasar/simakin-api.git
cd simakin-api
composer2 install --no-dev --optimize-autoloader
```
> Repo private? Saat `git clone` pakai GitHub username + **Personal Access Token** sebagai password.

### 1b. Arahkan subdomain `api` ke folder `public` Laravel
Kode Laravel **tidak boleh** seluruhnya ada di `public_html` (file `.env` bisa kebuka). Pakai symlink:
```bash
rm -rf ~/domains/domainmu.com/public_html/api
ln -s ~/simakin-api/public ~/domains/domainmu.com/public_html/api
```
> Cek path `public_html` kamu dengan `ls ~/domains/` (di sebagian akun path-nya `~/public_html`).

### 1c. Isi `.env` produksi
```bash
cp .env.example .env
nano .env
```
Ubah bagian ini (sisanya biarkan):
```env
APP_NAME=SIMAKIN
APP_ENV=production
APP_DEBUG=false
APP_URL=https://api.domainmu.com
APP_TIMEZONE=Asia/Jakarta

DB_CONNECTION=mysql
DB_HOST=localhost
DB_PORT=3306
DB_DATABASE=u123456789_simakin
DB_USERNAME=u123456789_simakin
DB_PASSWORD=password_dari_hpanel

FRONTEND_URL=https://simakin.domainmu.com
ADMIN_URL=https://simakin.domainmu.com
SANCTUM_STATEFUL_DOMAINS=simakin.domainmu.com
SESSION_DOMAIN=.domainmu.com
SESSION_SECURE_COOKIE=true

SESSION_DRIVER=file
CACHE_STORE=file
QUEUE_CONNECTION=database
LOG_LEVEL=error
```
Simpan (`Ctrl+O`, Enter, `Ctrl+X`).

### 1d. Inisialisasi
```bash
php artisan key:generate
php artisan migrate --force          # database baru, kosong
php artisan db:seed --force          # OPSIONAL: data contoh (akun admin/guru/siswa). Jangan dipakai kalau import data asli.
php artisan storage:link
php artisan config:cache
php artisan route:cache
php artisan view:cache
chmod -R 775 storage bootstrap/cache
```

**Mau pakai data dari laptop?** (bukan seed)
Di laptop:
```powershell
C:\xampp\mysql\bin\mysqldump.exe -uroot simakin > simakin.sql
```
Lalu hPanel → *Databases → phpMyAdmin* → pilih database → *Import* → `simakin.sql` (lewati `migrate`/`db:seed` di atas).
Foto presensi lama: upload isi `simakin-api\storage\app\public\` ke `~/simakin-api/storage/app/public/`.

### 1e. Cron Job (antrian notifikasi & scheduler)
hPanel → *Advanced → Cron Jobs* → tambah 2 job, **setiap menit** (`* * * * *`):
```
/usr/bin/php /home/u123456789/simakin-api/artisan schedule:run
/usr/bin/php /home/u123456789/simakin-api/artisan queue:work --stop-when-empty --tries=3
```
(ganti `u123456789` dengan username kamu; cek path PHP dengan `which php` di SSH)

### 1f. Tes
Buka `https://api.domainmu.com/up` → harus tampil halaman "Application up".

---

## 2. Deploy Web admin & guru (`simakin-web`)

### 2a. Build di laptop
Di `simakin-web\.env` (atau buat `.env.production`):
```env
VITE_API_URL=https://api.domainmu.com
```
Lalu:
```powershell
cd "D:\MEEE\TRPL\sem 3\PAD1\dev\simakin-web"
npm run build
```
Hasilnya di folder `dist\`.

### 2b. Upload
hPanel → *Files → File Manager* → `public_html/simakin` → upload **isi** folder `dist` (bukan foldernya).

### 2c. `.htaccess` (wajib, biar refresh halaman tidak 404)
Buat file `public_html/simakin/.htaccess`:
```apache
<IfModule mod_rewrite.c>
  RewriteEngine On
  RewriteBase /
  RewriteRule ^index\.html$ - [L]
  RewriteCond %{REQUEST_FILENAME} !-f
  RewriteCond %{REQUEST_FILENAME} !-d
  RewriteRule . /index.html [L]
</IfModule>
```

### 2d. Tes
Buka `https://simakin.domainmu.com` → login admin/guru.

---

## 3. App siswa (`Simakin-Mobile`)

### 3a. Arahkan ke API online
`lib/config/app_config.dart` → ganti `baseUrl` agar semua platform memakai:
```
https://api.domainmu.com/api
```

### Pilihan A — APK Android (untuk HP siswa)
```powershell
flutter build apk --release
```
File: `build\app\outputs\flutter-apk\app-release.apk` → bagikan ke siswa.
> Butuh Android SDK lengkap di laptop (platform & build-tools — saat ini belum terpasang).

### Pilihan B — versi web (untuk demo di browser)
```powershell
flutter build web --release
```
Upload isi `build\web\` ke `public_html/siswa` (+ `.htaccess` sama seperti 2c).
> Perlu izin CORS untuk `https://siswa.domainmu.com` di API. `config/cors.php` saat ini hanya membaca **satu** origin (`FRONTEND_URL`),
> jadi perlu perubahan kecil di `config/cors.php` (mis. membaca daftar origin dari `.env`). Jangan deploy perubahan `cors.php` lokal (port 5555/5556) — itu khusus tes di laptop.

---

## 4. Update setelah ada perubahan kode

**API** (SSH):
```bash
cd ~/simakin-api
git pull
composer2 install --no-dev --optimize-autoloader
php artisan migrate --force
php artisan config:cache && php artisan route:cache && php artisan view:cache
```
**Web**: `npm run build` di laptop → upload ulang isi `dist` (timpa).
**Mobile**: build APK baru → bagikan.

---

## 5. Checklist keamanan & masalah umum

- [ ] `APP_DEBUG=false` di server (kalau `true`, error menampilkan isi `.env` ke publik).
- [ ] `.env` **tidak** ikut di-commit/push.
- [ ] Semua alamat pakai **https**.
- [ ] Login web gagal / "CSRF token mismatch" → cek `SANCTUM_STATEFUL_DOMAINS`, `SESSION_DOMAIN=.domainmu.com`, `FRONTEND_URL`, lalu `php artisan config:cache` ulang.
- [ ] "Server tidak dapat dihubungi" di web → cek `VITE_API_URL` saat build dan izin CORS (`FRONTEND_URL`).
- [ ] Foto presensi tidak muncul → `php artisan storage:link` sudah dijalankan & folder `storage` bisa ditulis.
- [ ] Error 500 setelah ubah `.env` → jalankan `php artisan config:clear` lalu `config:cache`.
- [ ] Notifikasi tidak terkirim → cek Cron Job `queue:work` jalan.
