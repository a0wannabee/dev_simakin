# Panduan Git SIMAKIN (pull, commit, push, branch)

Dibuat 27 Nov 2026. Semua perintah dijalankan di terminal VS Code (PowerShell).

| Folder | Repo GitHub | Branch kerja |
|---|---|---|
| `simakin-api` | Proyek-Aplikasi-Dasar/simakin-api | `develop` |
| `simakin-web` | Proyek-Aplikasi-Dasar/simakin-web | `draft` |
| `Simakin-Mobile` | Proyek-Aplikasi-Dasar/Simakin-Mobile | `mobile-cek` |

Kondisi per 27 Nov: API ketinggalan 2 commit dari GitHub, web ketinggalan 1 commit. Jadi **pull dulu** sebelum ngoding.

> Aturan penting
> - Setiap repo itu terpisah. Selalu `cd` ke folder repo-nya dulu.
> - Jangan commit `simakin-api/config/cors.php` (edit lokal buat mobile di Chrome).
> - Jangan commit `Simakin-Mobile/android/build/` (hasil build, ukurannya besar).
> - Jangan pakai `git add .` di Simakin-Mobile. Sebutin file-nya satu per satu, atau pakai `git add lib assets pubspec.yaml pubspec.lock`.

---

## 1. Cek dulu (wajib sebelum pull atau commit)

```powershell
cd "D:\MEEE\TRPL\sem 3\PAD1\dev\simakin-api"
git status
git branch
```
- `git status` menampilkan file yang berubah (merah = belum di-add, hijau = sudah di-add).
- `git branch` menampilkan branch yang aktif (yang ada tanda `*`). Pastikan branch-nya sudah benar.

---

## 2. PULL (ambil update dari GitHub)

### API (ada edit lokal `cors.php`, jadi disimpan dulu pakai stash)
```powershell
cd "D:\MEEE\TRPL\sem 3\PAD1\dev\simakin-api"
git stash
git pull origin develop
git stash pop
composer install
php artisan migrate
php artisan optimize:clear
```
- `git stash` menyimpan sementara edit lokal, lalu `git stash pop` mengembalikannya.
- `composer install` cukup dijalankan kalau `composer.json`/`composer.lock` ikut berubah. Kalau error gd: `composer install --ignore-platform-req=ext-gd`.
- `php artisan migrate` **wajib** dijalankan. Kalau lupa, login bisa error 500.

### Web
```powershell
cd "D:\MEEE\TRPL\sem 3\PAD1\dev\simakin-web"
git pull origin draft
npm install
```
(`npm install` cukup dijalankan kalau `package.json` berubah.)

### Mobile
```powershell
cd "D:\MEEE\TRPL\sem 3\PAD1\dev\Simakin-Mobile"
git pull origin mobile-cek
flutter pub get
```

### Kalau pull ditolak: "Your local changes would be overwritten"
Kamu punya perubahan lokal yang bentrok dengan isi GitHub. Pilih salah satu:
- Mau disimpan: `git stash`, lalu `git pull`, lalu `git stash pop`.
- Mau dibuang (hati-hati, hilang permanen): `git restore nama-file`.

---

## 3. COMMIT + PUSH (kirim kerjaan ke GitHub)

```powershell
cd "D:\MEEE\TRPL\sem 3\PAD1\dev\simakin-web"
git status
git add src/views/admin/NamaFile.vue src/components/FileLain.vue
git commit -m "feat: tambah filter di daftar siswa"
git pull origin draft
git push origin draft
```
Urutannya: **status → add → commit → pull → push**.
- Pull sebelum push biar gak ditolak kalau ada teman yang push duluan.
- Format pesan commit biar rapi: `feat: ...` (fitur baru), `fix: ...` (perbaikan bug), `docs: ...` (dokumen), `style: ...` (tampilan). Timnya pakai prefix `[BE]`/`[FE]`, ikutin aja.

Contoh per repo:
```powershell
# API (cors.php JANGAN ikut)
git add app routes database
git commit -m "[BE] fix: validasi kuota"
git push origin develop
```
```powershell
# Mobile (android/build JANGAN ikut)
git add lib assets pubspec.yaml pubspec.lock
git commit -m "feat: tampilan home sesuai figma"
git push origin mobile-cek
```

Cek sebelum commit, pastikan file yang gak boleh ikut gak muncul hijau:
```powershell
git diff --cached --name-only
```
Kalau ada yang salah ke-add: `git restore --staged nama-file`.

---

## 4. BRANCH BARU

Bikin branch baru dari branch yang sekarang, lalu push pertama kali:
```powershell
git checkout -b fitur-jurnal
git push -u origin fitur-jurnal
```
Setelah itu cukup `git push` aja.

- Pindah branch: `git checkout nama-branch` (commit atau stash dulu perubahannya).
- Lihat semua branch, termasuk yang ada di GitHub: `git branch -a`.
- Ambil branch teman: `git fetch origin`, lalu `git checkout nama-branch-teman`.
- Hapus file di branch baru **tidak** menghapusnya di branch lama. Tiap branch punya isinya sendiri.

Gabung ke branch utama tim (`develop`/`master`/`main`) lewat **Pull Request di GitHub**, jangan langsung push ke branch utama kalau belum disepakati tim.

---

## 5. BATALIN / BALIKIN

| Mau apa | Perintah |
|---|---|
| Buang perubahan 1 file (belum di-add) | `git restore nama-file` |
| Batal add (file tetap berubah) | `git restore --staged nama-file` |
| Ganti pesan commit terakhir (belum di-push) | `git commit --amend -m "pesan baru"` |
| Batal commit terakhir, perubahan tetap ada (belum push) | `git reset --soft HEAD~1` |
| Balikin commit yang **sudah** di-push | `git revert <id-commit>` lalu push |
| Lihat riwayat commit | `git log --oneline -10` |

⚠️ Jangan pakai `git reset --hard`, `git checkout .`, atau `git push --force` kalau belum yakin. Kerjaan yang belum di-commit bisa hilang, dan push force bisa menimpa kerjaan teman.

---

## 6. KONFLIK (merge conflict)

Kalau pull/merge bilang `CONFLICT`:
1. Buka file yang konflik di VS Code. Nanti kelihatan blok `<<<<<<<`, `=======`, `>>>>>>>`.
2. Klik **Accept Current** (punyamu), **Accept Incoming** (dari GitHub), atau **Accept Both**, lalu rapikan sendiri.
3. Simpan, lalu:
```powershell
git add nama-file
git commit -m "fix: selesaikan konflik"
git push
```
Kalau bingung dan mau batal: `git merge --abort`.

---

## 7. MASALAH YANG PERNAH TERJADI

| Gejala | Penyebab | Solusi |
|---|---|---|
| Push `403 Permission denied` | Akun belum punya akses tulis ke repo | Minta owner organisasi/repo tambah kamu (Settings → Collaborators/Teams, role Write), terima undangannya di email/GitHub |
| Push 403 padahal udah diundang | Windows masih nyimpan login akun lain | Control Panel → Credential Manager → Windows Credentials → hapus `git:https://github.com`, lalu push lagi dan login akun kamu |
| Contributor di GitHub tetap nama teman | `user.name`/`user.email` git di laptop masih punya orang lain | `git config --global user.name "NamaKamu"` dan `git config --global user.email "email-github-kamu"`. Email harus sama dengan email di akun GitHub. Commit lama tetap atas nama lama |
| `rejected (fetch first)` | Teman push duluan | `git pull` dulu, lalu push lagi |
| `android/build` ikut ke-add | Pakai `git add .` | `git restore --staged android/build`, lalu add file-nya satu per satu |
| Habis pull API, login 500 | Belum migrate | `php artisan migrate` |

Cek identitas git kamu:
```powershell
git config --global user.name
git config --global user.email
```
