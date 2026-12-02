# Catatan untuk FE (dari hasil cek integrasi FE ↔ BE) — 27 Nov 2026

Semua endpoint BE yang sudah ada sudah dipakai FE dengan benar. Yang tersisa: membersihkan hal kecil sekarang, dan menyambungkan layar yang menunggu BE.

## A. Bisa dikerjakan sekarang (tanpa menunggu BE)
1. `SiswaListView.vue` — teks dialog hapus: "presensi dan jurnal akan terhapus permanen". BE memakai **soft delete**, ubah teks (mis. "Siswa dinonaktifkan dari sistem; riwayat tetap tersimpan").
2. `LokasiDetailPage.vue` — `toDelete`, `confirmDelete`, dan `ConfirmDialog` "Hapus penempatan?" tidak pernah dipicu (kode mati). Hapus, atau pasang tombolnya jika memang diinginkan. FE sekarang memakai status `cancelled`.
3. `PresensiSiswaView` / detail presensi — admin belum punya aksi **hapus presensi** padahal BE punya `DELETE /api/absensi/{id}` (role admin). Putuskan: tambah tombol, atau biarkan hanya koreksi.
4. `LokasiFormPage.vue` — cek "siswa sudah punya penempatan" menolak status non-`cancelled`; BE hanya menolak `active`. Tunggu keputusan BE lalu samakan.
5. `PengaturanSistemView` — dua pesan placeholder ("Menunggu kolom dari BE") tetap, sampai BE menambah `wajib_selfie`.
6. Performa: `SiswaListView`, `GuruListView`, `LokasiPenempatanView` memakai `fetchAllPages` (list 20/halaman → puluhan request untuk ~700 siswa). Pertimbangkan pagination/search server-side bila terasa lambat.

## B. Menunggu BE — titik sambung yang sudah disiapkan
Saat endpoint tersedia, yang perlu diganti:

| Fitur | File | Yang diubah |
|---|---|---|
| Jurnal | `JurnalHarianView`, `JurnalHarianFormPage` (`submit`), `JurnalHarianDetailPage`, `SiswaJurnalPage`, `guru/JurnalHarianView` (kini hanya "PAD 2"), `RekapPresensiJurnal*` (kolom Jurnal), `GuruDashboard` | Isi `rows`/`ringkasan`, ganti toast peringatan dengan `api.post/put`, aktifkan tombol & filter yang `disabled` |
| Penilaian | `PenilaianView.load()`, `PenilaianDetailPage.load()/loadPenilaian()`, `PenilaianBulananFormPage.submit()/loadTersimpan()`, `NilaiAkhirFormPage.submit()/loadTersimpan()`, `SiswaPenilaianPage`, `PenilaianBulananSettings` | Fungsi-fungsi ini masih kosong/`void payload`. Payload FE saat ini `{siswa_id, bulan_ke, sikap[], kompetensi[]}` — **sesuaikan setelah kontrak dengan BE final** |
| Notifikasi | `NotifikasiView` (`apiReady = false`), kartu notifikasi `GuruDashboard` | Ubah `apiReady` ke `true` setelah route tersedia, isi `load()`, `tandaiSemua()`, `kirim()`; hapus `void payload` |
| Dashboard guru | `GuruDashboard.load()` | Ganti agregasi manual (lokasi-pkl + siswa + rekap) dengan `GET /api/dashboard/guru/{id}` |
| Export | `ExportImportPage` (`exportData`, `exportReports`), tombol di `PengajuanPklView`, `LokasiPenempatanView`, `PenilaianView`, `JurnalHarianView` | Isi properti `endpoint` + `file`; `downloadExport()` sudah siap pakai |
| Akun | `AkunPeranView` (tab Nonaktif & filter status), `ProfilView`/`EditProfilPage` (telp) | Aktifkan setelah BE menambah filter status & kolom `telp` |
| Kompetensi | `DataMasterView` kolom `jurnal_count` | Ganti `BELUM_ADA` dengan nilai dari BE |
| Presensi libur | `PresensiSiswaDetailPage` "Kategori Libur" | Aktifkan setelah ada field `kategori_libur` |

## C. Catatan perilaku BE yang perlu FE ingat
- List dipaginasi 20 per halaman (`meta.last_page`); sudah ditangani `fetchAllPages`.
- Cache `dashboard/admin` 10 menit: angka bisa tertinggal setelah approve/tambah data.
- Endpoint siswa mobile (`siswa/me*`, `POST /pengajuan-pkl`, `POST/PUT /absensi`, `upload-foto`) bukan untuk web; web hanya role admin & guru.
- Guru tidak boleh memanggil `GET /api/guru` (khusus admin); gunakan `GET /api/guru/{id}` atau data dari `lokasi-pkl`.

## D. Cakupan pengecekan
Dibaca: `api.js`, store, utils, komponen utama, dan hampir semua view admin + `GuruDashboard`, `guru/JurnalHarianView`, `guru/RekapPresensiJurnalPage`.
Belum dibaca: `GuruFormPage`, `GuruDetailPage`, `SiswaFormPage`, `SiswaDetailPage`, `Login.vue`, layout, `guru/PresensiSiswa*`, `guru/RiwayatPresensiSiswaPage`, `guru/SiswaBimbingan*`.
