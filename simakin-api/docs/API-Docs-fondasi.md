# API Docs untuk Fondasi

## Informasi Umum

| Item | Nilai |
|---|---|
| Variabel `base_url` | `http://localhost:8000/api` |
| URL CSRF cookie (khusus web) | `http://localhost:8000/sanctum/csrf-cookie` |
| Format data | JSON |

**role_id:** 1 (admin), 2 (guru), 3 (siswa)

**Identitas login: `username` (bukan email).** Aturan username: siswa = NIS, guru = NIP, admin = username kustom.

**Header untuk semua request:**

```
Accept: application/json
X-Client: mobile
```

> `X-Client: mobile` hanya dikirim oleh klien mobile. Request web tidak mengirim header ini (lihat bagian B).

---

## A. Mobile

### 1. Login

#### a. Login biasa dengan akun yang tersedia

```
POST {{base_url}}/login
```

**Headers:**

```
Accept: application/json
X-Client: mobile
```

**Body (raw, JSON):**

```json
{
  "username": "siswa",
  "password": "siswa123"
}
```

> Untuk akun siswa, `username` = **NIS** (contoh: `0012345`). Akun demo `siswa/siswa123` tetap tersedia; siswa hasil import/bulk upload login memakai NIS masing-masing.

**Output:** `200 OK`

```json
{
  "user": {
    "id": 4,
    "name": "Siswa Teladan",
    "username": "siswa",
    "role_id": 3,
    "created_at": "2026-09-30T04:02:08.000000Z",
    "updated_at": "2026-09-30T04:02:08.000000Z"
  },
  "token": "<token-hasil-login>"
}
```

### 2. Ambil data user yang sudah login

#### a. Dengan token dari hasil login sebelumnya

```
GET {{base_url}}/user
```

**Headers:**

```
Accept: application/json
X-Client: mobile
```

**Authorization:** Bearer Token → `{{token}}` (didapat dari hasil `POST /login` sebelumnya)

**Output:** `200 OK`

```json
{
  "id": 4,
  "name": "Siswa Teladan",
  "username": "siswa",
  "role_id": 3,
  "created_at": "2026-09-30T04:02:08.000000Z",
  "updated_at": "2026-09-30T04:02:08.000000Z"
}
```

#### b. Tanpa token

**Output:** `401 Unauthorized`

```json
{
  "message": "Unauthenticated."
}
```

### 3. Logout

#### a. Logout

```
POST {{base_url}}/logout
```

**Headers:**

```
Accept: application/json
X-Client: mobile
```

**Authorization:** Bearer Token → `{{token}}` (didapat dari hasil `POST /login` sebelumnya)

**Output:** `200 OK`

```json
{
  "message": "Berhasil logout."
}
```

#### b. Ambil data user yang sudah logout

```
GET {{base_url}}/user
```

**Headers:**

```
Accept: application/json
X-Client: mobile
```

**Authorization:** Bearer Token → `{{token}}` (didapat dari hasil `POST /login` sebelumnya)

**Output:** `401 Unauthorized`

```json
{
  "message": "Unauthenticated."
}
```

---

## B. Web

### 1. Mengambil token CSRF

```
GET http://localhost:8000/sanctum/csrf-cookie
```

**Header:** `Accept: application/json`

**Output:** `204 No Content`

Di tab Cookies terdapat `XSRF-TOKEN` dengan value berupa string base64 yang diakhiri `%3D`, misalnya:

```
eyJpdiI6Ii...<dipotong>...dGFnIjoiIn0%3D
```

### 2. Login dengan token CSRF

```
POST {{base_url}}/login
```

**Headers:**

```
Accept: application/json
Origin: http://localhost:5173
X-XSRF-TOKEN: <nilai cookie XSRF-TOKEN yang di-decode>
```

> Cara decode: tanda `%3D` di akhir diganti dengan `=`.

**Body:**

```json
{
  "username": "guru",
  "password": "guru123"
}
```

**Output:** `200 OK`

```json
{
  "user": {
    "id": 3,
    "name": "Guru Pengajar",
    "username": "guru",
    "role_id": 2,
    "created_at": "2026-09-30T04:02:08.000000Z",
    "updated_at": "2026-09-30T04:02:08.000000Z"
  }
}
```

**Cookies:** server menyetel cookie session (nilai base64 berakhiran `%3D`) yang dikirim otomatis pada request berikutnya.

### 3. Mengambil data user yang login (tanpa Authorization)

```
GET {{base_url}}/user
```

**Headers:**

```
Accept: application/json
Origin: http://localhost:5173
```

**Output:** `200 OK`

```json
{
  "id": 3,
  "name": "Guru Pengajar",
  "username": "guru",
  "role_id": 2,
  "created_at": "2026-09-30T04:02:08.000000Z",
  "updated_at": "2026-09-30T04:02:08.000000Z"
}
```

**Cookies:** nilai cookie `XSRF-TOKEN` diperbarui oleh server pada response ini.

### 4. Logout user, kemudian ambil data user

#### a. Logout

```
POST {{base_url}}/logout
```

**Headers:**

```
Accept: application/json
Origin: http://localhost:5173
X-XSRF-TOKEN: <nilai cookie XSRF-TOKEN dari langkah 3, di-decode>
```

> Cara decode: tanda `%3D` di akhir diganti dengan `=`.

**Output:** `200 OK`

```json
{
  "message": "Berhasil logout."
}
```

#### b. Ambil data user

```
GET {{base_url}}/user
```

**Headers:**

```
Accept: application/json
Origin: http://localhost:5173
```

**Output:** `401 Unauthorized`

```json
{
  "message": "Unauthenticated."
}
```

---

## C. Registrasi (Web)

> Hanya admin yang dapat mendaftarkan pengguna baru. Akun siswa dibuat melalui menu data siswa.

### 1. Registrasi pengguna baru

```
POST {{base_url}}/register
```

**Headers:**

```
Accept: application/json
Origin: http://localhost:5173
```

**Authorization:** Session/Bearer admin yang sudah login.

**Body (raw, JSON):**

```json
{
  "name": "Guru Baru",
  "username": "guru.baru",
  "password": "password123",
  "password_confirmation": "password123",
  "role_id": 2
}
```

> `username` wajib unik (guru = NIP, admin = username kustom). `role_id` hanya boleh `1` (admin) atau `2` (guru). Password minimal 8 karakter.

**Output:** `201 Created`

```json
{
  "message": "Pengguna berhasil didaftarkan.",
  "data": {
    "id": 5,
    "name": "Guru Baru",
    "username": "guru.baru",
    "role_id": 2,
    "role": { "id": 2, "nama": "guru" },
    "created_at": "2026-10-16T02:00:00.000000Z",
    "updated_at": "2026-10-16T02:00:00.000000Z"
  }
}
```

**Kemungkinan error:**

| Status | Kondisi |
|---|---|
| `401` | Belum login |
| `403` | Bukan admin |
| `422` | Username duplikat, `role_id` bukan admin/guru, atau password tidak valid |

---

## D. Ubah Kata Sandi

> Berlaku untuk web (admin/guru) dan mobile (siswa). Setelah berhasil, semua token mobile lain dan sesi web lain dicabut (kecuali sesi saat ini).

### 1. Ubah kata sandi

```
PUT {{base_url}}/user/password
```

**Headers:**

```
Accept: application/json
Authorization: Bearer {token}   (mobile)
```

**Body (raw, JSON):**

```json
{
  "current_password": "lama12345",
  "password": "baru12345",
  "password_confirmation": "baru12345"
}
```

> Password baru minimal 8 karakter dan berbeda dari kata sandi saat ini.

**Output:** `200 OK`

```json
{
  "message": "Kata sandi berhasil diubah."
}
```

**Kemungkinan error:**

| Status | Kondisi |
|---|---|
| `401` | Belum login |
| `422` | Kata sandi saat ini salah, konfirmasi tidak cocok, atau kurang dari 8 karakter |

---

## E. Tes Kasus Gagal

### 1. Login dengan password yang salah

```
POST {{base_url}}/login   (Mobile)
```

**Headers:**

```
Accept: application/json
X-Client: mobile
```

**Body:**

```json
{
  "username": "siswa",
  "password": "asikinaja"
}
```

**Output:** `422 Unprocessable Entity`

```json
{
  "message": "Kredensial tidak valid.",
  "errors": {
    "username": [
      "Kredensial tidak valid."
    ]
  }
}
```

### 2. Login dengan username tidak terdaftar

```
POST {{base_url}}/login   (Mobile)
```

**Headers:**

```
Accept: application/json
X-Client: mobile
```

**Body:**

```json
{
  "username": "siswateladan",
  "password": "siswa123"
}
```

**Output:** `422 Unprocessable Entity`

```json
{
  "message": "Kredensial tidak valid.",
  "errors": {
    "username": [
      "Kredensial tidak valid."
    ]
  }
}
```

### 3. Login dengan field kosong

```
POST {{base_url}}/login   (Mobile)
```

**Headers:**

```
Accept: application/json
X-Client: mobile
```

**Body:**

```json
{}
```

**Output:** `422 Unprocessable Entity`

```json
{
  "message": "The username field is required. (and 1 more error)",
  "errors": {
    "username": [
      "The username field is required."
    ],
    "password": [
      "The password field is required."
    ]
  }
}
```

### 4. Akses tanpa login

```
GET {{base_url}}/user   (Mobile)
```

**Headers:**

```
Accept: application/json
X-Client: mobile
```

Abaikan Authorization. **Body:** `{}`

**Output:** `401 Unauthorized`

```json
{
  "message": "Unauthenticated."
}
```

---

## E2. Akun & Peran (Follow-up 20 Nov)

**GET /api/user** mengembalikan (selain data user biasa):

| Field | Keterangan |
|---|---|
| `last_login_at` | Waktu login terakhir (`Y-m-d H:i:s`, WIB). `null` jika belum pernah login. |
| `status` | `"Aktif"` (belum soft-delete) / `"Nonaktif"` (soft-deleted). |

Login (mobile & web) mencatat `last_login_at` otomatis.

---

## F. Data Master

32 endpoint data master sudah tersedia. Semua endpoint memerlukan login (`auth:sanctum`):

- **Baca** (`GET`): semua role (admin, guru, siswa)
- **Tulis** (`POST`, `PUT`, `DELETE`): hanya **admin** (guru/siswa → `403`)

Header mobile:

```
Accept: application/json
Authorization: Bearer {{admin_token}}
```

### 1. Ringkasan Endpoint

| Resource | Method & Endpoint | Akses |
|---|---|---|
| Jurusan | GET `/jurusan`, GET `/jurusan/{id}`, GET `/jurusan/{id}/kompetensi` | semua role |
| | POST `/jurusan`, PUT `/jurusan/{id}`, DELETE `/jurusan/{id}` | admin |
| Kompetensi | GET `/kompetensi`, GET `/kompetensi/{id}` | semua role |
| | POST `/kompetensi`, PUT `/kompetensi/{id}`, DELETE `/kompetensi/{id}` | admin |
| Gelombang | GET `/gelombang`, GET `/gelombang/{id}` | semua role |
| | POST `/gelombang`, PUT `/gelombang/{id}`, DELETE `/gelombang/{id}` | admin |
| Perusahaan | GET `/perusahaan`, GET `/perusahaan/{id}` | semua role |
| | POST `/perusahaan`, PUT `/perusahaan/{id}`, DELETE `/perusahaan/{id}` | admin |
| | POST `/perusahaan/{id}/jurusan`, DELETE `/perusahaan/{id}/jurusan/{jurusanId}` | admin |
| Sikap | GET `/sikap`, GET `/sikap/{id}` | semua role |
| | POST `/sikap`, PUT `/sikap/{id}`, DELETE `/sikap/{id}` | admin |
| Waktu Absen | GET `/waktu-absen` | semua role |
| | POST `/waktu-absen`, PUT `/waktu-absen/{id}`, DELETE `/waktu-absen/{id}` | admin |

**Catatan:** waktu absen tidak punya endpoint detail (`GET /waktu-absen/{id}`). Bulk upload kompetensi/perusahaan belum tersedia (Sprint 2).

### 2. Format Respons Standar

**List (paginated):** `GET {{base_url}}/jurusan`

```json
{
  "data": [
    { "id": 7, "nama": "Teknik Otomotif", "kode": "TKR" }
  ],
  "links": {
    "first": "http://localhost:8000/api/jurusan?page=1",
    "last": "http://localhost:8000/api/jurusan?page=1",
    "prev": null,
    "next": null
  },
  "meta": {
    "current_page": 1,
    "per_page": 20,
    "total": 10
  }
}
```

**Detail:** `{ "data": { ... } }`

**Create:** `201 Created`

```json
{
  "message": "Jurusan berhasil disimpan.",
  "data": { "id": 11, "nama": "Teknik Otomotif", "kode": "TKR" }
}
```

**Update:** `200 OK` → `{ "message": "Jurusan berhasil diperbarui.", "data": { ... } }`

**Delete:** `200 OK` → `{ "message": "Jurusan berhasil dihapus." }`

**Validasi gagal:** `422 Unprocessable Entity`

```json
{
  "message": "The nama field is required.",
  "errors": {
    "nama": ["The nama field is required."]
  }
}
```

### 3. Jurusan (6 endpoint)

**GET** `/jurusan` - query: `search` (nama/kode)

**GET** `/jurusan/{id}/kompetensi` - daftar kompetensi milik jurusan

**POST** `/jurusan` - body:

```json
{ "nama": "Teknik Otomotif", "kode": "TKR" }
```

**PUT** `/jurusan/{id}` - body sama seperti POST.

**DELETE** `/jurusan/{id}` - kompetensi terkait ikut terhapus (`CASCADE`).

### 4. Kompetensi (5 endpoint)

**GET** `/kompetensi` - query: `jurusan_id`, `search` (nama/kode)

**POST** `/kompetensi` - body:

```json
{ "jurusan_id": 7, "nama": "Perawatan Mesin Kendaraan", "kode": "PMK" }
```

### 5. Gelombang (5 endpoint)

**GET** `/gelombang` - query: `search` (nama/tahun ajaran)

**POST** `/gelombang` - body:

```json
{
  "tahun_ajaran": "2026/2027",
  "nama": "Gelombang 1",
  "daftar_mulai": "2026-11-01",
  "daftar_selesai": "2026-11-30",
  "praktik_mulai": "2027-01-05",
  "praktik_selesai": "2027-06-30"
}
```

**Validasi:** `daftar_mulai <= daftar_selesai` dan `praktik_mulai <= praktik_selesai`.

### 6. Perusahaan (7 endpoint)

**GET** `/perusahaan` - query: `jurusan_id`, `search` (nama/alamat). Filter `kuota_tersedia` menyusul Sprint 3.

**POST** `/perusahaan` - body:

```json
{
  "nama": "PT Contoh Industri",
  "alamat": "Jl. Contoh No. 1, Magelang",
  "latitude": -7.4698,
  "longitude": 110.2177,
  "pimpinan": "Budi Santoso",
  "telp": "081234567890",
  "email": "hrd@contoh.co.id",
  "deskripsi": "Perusahaan manufaktur",
  "kuota": 10,
  "jurusan_ids": [7, 6]
}
```

**POST** `/perusahaan/{id}/jurusan` - body: `{ "jurusan_id": 7 }` → `{ "message": "Jurusan berhasil ditambahkan ke perusahaan.", "data": { ... } }`

**DELETE** `/perusahaan/{id}/jurusan/{jurusanId}` → `{ "message": "Jurusan berhasil dilepas dari perusahaan." }` (404 jika relasi tidak ada)

### 7. Sikap (5 endpoint)

**GET** `/sikap` - query: `search` (nama)

**POST** `/sikap` - body:

```json
{ "nama": "Disiplin", "deskripsi": "Tepat waktu hadir dan menyelesaikan tugas." }
```

### 8. Waktu Absen (4 endpoint)

**GET** `/waktu-absen` - tanpa endpoint detail

**POST** `/waktu-absen` - body:

```json
{ "mulai": "06:00", "selesai": "22:00", "keterangan": "Jam kerja normal" }
```

**Validasi:** `mulai`/`selesai` format `H:i`, `selesai` harus lebih besar dari `mulai`.

**Response resource:** `{ "id": 1, "mulai": "06:00", "selesai": "22:00", "keterangan": "..." }`

### 9. Error Umum

| Status | Kapan |
|---|---|
| `401` | Belum login / token tidak valid |
| `403` | Guru atau siswa mencoba menulis data |
| `404` | ID tidak ditemukan (atau relasi pivot tidak ada) |
| `422` | Validasi gagal |

### 10. Data Seeder & Fondasi Import

`php artisan migrate:fresh --seed` mengisi:

| Tabel | Jumlah |
|---|---|
| `jurusan` | 10 |
| `kompetensi` | 5 per jurusan |
| `gelombang` | 2 |
| `perusahaan` | 12 (+ relasi jurusan) |
| `sikap` | 10 |
| `waktu_absen` | 1 (06:00–22:00) |

Fondasi import Excel (`maatwebsite/excel` v4 + `app/Imports/Concerns/ImportsRows`) sudah tersedia dan teruji, tetapi endpoint bulk upload baru dibuka di Sprint 2. Format respons import nanti:

```json
{
  "message": "Import berhasil: 15 data. Gagal: 2 data.",
  "success": 15,
  "failed": 2,
  "errors": [
    { "row": 3, "error": "Nama jurusan wajib diisi." }
  ]
}
```

---

## F2. Data Guru (Sprint 2)

**Auth:** `Authorization: Bearer {token}` (mobile) atau session (web). Write: **admin** only.

| Method | Endpoint | Role | Keterangan |
|---|---|---|---|
| GET | `/guru` | admin, guru | List guru (query: `search`) |
| GET | `/guru/{id}` | admin, guru | Detail guru + user (termasuk `email` dari `users.email`) |
| POST | `/guru` | admin | Create guru + user (`username` = NIP) |
| PUT | `/guru/{id}` | admin | Update (NIP disinkronkan ke `users.username`) |
| DELETE | `/guru/{id}` | admin | Hard delete guru + user (token dicabut) |
| POST | `/guru/bulk-upload` | admin | Import Excel (`nip`, `nama`; password default = NIP) |

**POST /guru** body:
```json
{ "name": "Nama Guru", "nip": "198701012010011001", "password": "password123", "password_confirmation": "password123" }
```

**GET /guru/{id}/siswa-bimbingan** — menyusul Sprint 3 (bergantung `lokasi_pkl`).

---

## F3. Data Siswa (Sprint 2)

**Auth:** `Authorization: Bearer {token}`. Read: admin/guru; Write: admin.

| Method | Endpoint | Role | Keterangan |
|---|---|---|---|
| GET | `/siswa` | admin, guru | List (query: `search`, `jurusan_id`, `gelombang_id`, `kelas`) |
| GET | `/siswa/{id}` | admin, guru | Detail siswa + user + jurusan + gelombang |
| POST | `/siswa` | admin | Create siswa + user (`username` = NIS); field profil opsional |
| PUT | `/siswa/{id}` | admin | Update user & profil; sync `username` jika NIS berubah; tidak reset `profil_confirmed_at` |
| DELETE | `/siswa/{id}` | admin | Soft delete siswa (user tetap ada, token dicabut) |
| POST | `/siswa/bulk-upload` | admin | Import Excel (`nis`, `nama` + profil opsional) |

**POST /siswa** body (minimal):
```json
{ "name": "Nama Siswa", "nis": "0012345", "password": "password123", "password_confirmation": "password123" }
```

---

## F4. Manajemen User (Admin, Sprint 2)

**Auth:** `Authorization: Bearer {token}` (admin).

| Method | Endpoint | Keterangan |
|---|---|---|
| GET | `/users` | List (query: `role_id`, `search`, `page`, `per_page`) |
| GET | `/users/{id}` | Detail + relasi `role`, `guru`, `siswa` |
| PUT | `/users/{id}` | Update `name`/`username`/`email`/`role_id` |
| PUT | `/users/{id}/password` | Reset password (jalur lupa sandi); cabut semua token & sesi user |
| DELETE | `/users/{id}` | Soft delete; tidak boleh hapus akun sendiri → `422 CANNOT_DELETE_SELF` |

---

## F5. Pengajuan PKL (Sprint 3)

**Auth:** `Authorization: Bearer {token}`.

| Method | Endpoint | Role | Keterangan |
|---|---|---|---|
| GET | `/pengajuan-pkl` | admin, guru, siswa | List (query: `status`, `siswa_id`, `perusahaan_id`, `gelombang_id`, `page`). Siswa hanya miliknya. |
| GET | `/pengajuan-pkl/{id}` | admin, guru, siswa | Detail. Siswa hanya miliknya. |
| POST | `/pengajuan-pkl` | siswa (profil confirmed) | Ajukan PKL. Body: `{ "perusahaan_id", "gelombang_id" }`. |
| PUT | `/pengajuan-pkl/{id}/approve` | admin, guru | Approve + opsional `guru_pembimbing_id`; auto-create `lokasi_pkl` (active). |
| PUT | `/pengajuan-pkl/{id}/reject` | admin, guru | Reject + wajib `alasan_penolakan`. |
| PUT | `/pengajuan-pkl/bulk-approve` | admin, guru | Bulk approve `{ "ids": [...], "guru_pembimbing_id" }`. |
| DELETE | `/pengajuan-pkl/{id}` | siswa | Cancel (hanya jika status `pending` & miliknya). |

**Validasi pengajuan:** gelombang aktif (`GELOMBANG_NOT_ACTIVE`), siswa belum placed (`SISWA_ALREADY_PLACED`), belum ada pengajuan pending (`PENGAJUAN_DUPLICATE`), jurusan sesuai, kuota perusahaan (`PERUSAHAAN_KUOTA_PENUH`).

**Field tambahan (Follow-up 20 Nov):** `sumber_pilihan` (`daftar_perusahaan_mitra` / `daftar_perusahaan_siswa`, nullable) dan `created_at` (tanggal pengajuan, format `Y-m-d H:i:s`, WIB) dikirim di response.

**Notifikasi:** approve/reject mengirim database notification ke siswa (`pengajuan-approved` / `pengajuan-rejected`).

---

## F6. Lokasi PKL / Penempatan (Sprint 3)

**Auth:** `Authorization: Bearer {token}`.

| Method | Endpoint | Role | Keterangan |
|---|---|---|---|
| GET | `/lokasi-pkl` | admin, guru | List (query: `status`, `siswa_id`, `guru_id`, `perusahaan_id`, `gelombang_id`, `search`, `page`) |
| GET | `/lokasi-pkl/{id}` | admin, guru, siswa | Detail (siswa hanya miliknya) |
| POST | `/lokasi-pkl` | admin | Assign siswa ke perusahaan |
| PUT | `/lokasi-pkl/{id}` | admin | Update `guru_id`, `perusahaan_id`, `gelombang_id`, `catatan` |
| PUT | `/lokasi-pkl/{id}/status` | admin | Update status. Flow: `pending` → `active`/`cancelled`; `active` → `completed`/`cancelled`. |
| DELETE | `/lokasi-pkl/{id}` | admin | Hapus penempatan |

**GET /api/guru/{id}/siswa-bimbingan** — daftar siswa bimbingan (status `active`), `presensi_hari_ini` & `jurnal_hari_ini` = `null` (Sprint 4/5).

**GET /api/siswa/{id}/lokasi-pkl** — lokasi PKL milik siswa (admin/guru semua; siswa hanya miliknya).

**Filter perusahaan:** `GET /api/perusahaan?kuota_tersedia=1` — perusahaan yang kuota belum penuh.

**Field tambahan (Follow-up 20 Nov):** `pembimbing_industri` (string, fallback `perusahaan.pimpinan`), `latitude` & `longitude` (fallback `perusahaan.latitude/longitude`) pada `lokasi_pkl`. Status default `POST /api/lokasi-pkl` (manual admin) = `active`.

---

## F7. Dashboard Admin (Sprint 3)

**Auth:** `Authorization: Bearer {token}` (admin).

| Method | Endpoint | Keterangan |
|---|---|---|
| GET | `/dashboard/admin` | Statistik: `total_siswa`, `total_guru`, `total_perusahaan`, `siswa_by_status`, `pengajuan_pending`, `presensi_hari_ini` (placeholder). Di-cache 10 menit. |

---

## F8. Presensi Harian (Sprint 4)

**Auth:** `Authorization: Bearer {token}`.

| Method | Endpoint | Role | Keterangan |
|---|---|---|---|
| GET | `/absensi` | admin, guru, siswa | List (query: `siswa_id`, `jurusan_id`, `search`, `tanggal`, `tanggal_mulai`, `tanggal_selesai`, `status`, `page`). Siswa hanya miliknya. |
| GET | `/absensi/rekap` | admin, guru | Rekap agregat per siswa (query: `gelombang_id`, `jurusan_id`, `tanggal_mulai`, `tanggal_selesai`) |
| GET | `/absensi/siswa/{id}/periode` | admin, guru, siswa | Rekap bulanan 1 siswa (`?bulan=`, `?tahun=`). Siswa hanya miliknya. |
| POST | `/absensi/upload-foto` | siswa | Retry upload foto (`absensi_id`, `foto_masuk`) |
| GET | `/absensi/{id}` | admin, guru, siswa | Detail (siswa hanya miliknya) |
| POST | `/absensi` | siswa (profil confirmed) | Check-in (multipart: `status`, `latitude`, `longitude`, `foto_masuk`, `keterangan`, `tanggal` opsional). Response menyertakan `next_action: /jurnal/create` jika `hadir`. |
| PUT | `/absensi/{id}` | siswa (profil confirmed) | Edit jika `status_submit = failed` (`ABSENSI_EDIT_BLOCKED` jika sudah success) |
| DELETE | `/absensi/{id}` | admin, siswa | Batalkan presensi |
| POST | `/absensi/{id}/koreksi` | admin, guru | Koreksi manual (`status`, `keterangan`, `jam_masuk` opsional) + notifikasi `absensi-corrected` |

**Validasi:** `hadir` wajib foto (kecuali partial save `failed`); `izin/sakit/libur` wajib `keterangan`. `GELOMBANG_NOT_ACTIVE` jika di luar periode praktik; `ABSENSI_DUPLICATE` jika sudah presensi hari ini; `ABSENSI_EDIT_BLOCKED` jika edit presensi yang sudah success.

**Integrasi:**
- `GET /api/guru/{id}/siswa-bimbingan` mengisi `presensi_hari_ini` (`status`, `jam_masuk`) berdasarkan query `?tanggal=` (default hari ini).
- `GET /api/dashboard/admin` mengisi `presensi_hari_ini` (`hadir`, `izin`, `sakit`, `tidak_absen`) nyata.

### Tambah Presensi Manual & Export Excel (Admin/Guru)

**POST /api/absensi/manual** (admin/guru) - Body:
```json
{
  "siswa_id": 1,
  "tanggal": "2026-10-15",
  "status": "hadir",
  "jam_masuk": "08:00",
  "jam_shift_mulai": "07:00",
  "jam_shift_selesai": "15:00",
  "keterangan": "Keterangan (wajib jika status != hadir)"
}
```
**Logic:** Validasi siswa punya lokasi PKL active & tanggal dalam periode praktik. Cek duplikat siswa+tanggal. Set `dikoreksi_oleh = auth()->id()`, `status_submit = 'success'`. Kirim notifikasi `absensi-corrected` ke siswa.

**GET /api/absensi/export** (admin/guru) - Query: `tanggal`, `tanggal_mulai`, `tanggal_selesai`, `jurusan_id`, `gelombang_id`, `status`, `siswa_id`, `search`
Response: File download (`.xlsx`), Content-Type: `application/vnd.openxmlformats-officedocument.spreadsheetml.sheet`, filename `presensi-siswa-{YYYY-MM-DD}.xlsx`.

Kolom Excel: No, Tanggal, NIS, Nama Siswa, Kelas, Jurusan, Perusahaan PKL, Status, Waktu Kirim (Jam Masuk), Jam Shift, Keterangan, Dikoreksi Oleh.

**Filter list:** `GET /api/absensi` mendukung `search` (nama/NIS siswa) dan `jurusan_id`. Response memuat `siswa.kelas`, `siswa.jurusan`, `siswa.perusahaan`.

---

## F9. Export & Impor Excel Data Master (Follow-up 20 Nov)

Admin dapat mengunduh template dan melakukan bulk import/export untuk `jurusan` & `gelombang` (selain modul lain yang sudah ada).

| Method | Endpoint | Role | Keterangan |
|---|---|---|---|
| POST | `/jurusan/bulk-upload` | admin | Import Excel (`nama`, `kode`, `bidang_keahlian`) |
| GET | `/jurusan/export` | admin, guru | Export `.xlsx` |
| POST | `/gelombang/bulk-upload` | admin | Import Excel (`tahun_ajaran`, `nama`, `daftar_mulai`, `daftar_selesai`, `praktik_mulai`, `praktik_selesai`) |
| GET | `/gelombang/export` | admin, guru | Export `.xlsx` |
| GET | `/templates/jurusan` | admin | Download template `template-jurusan.xlsx` |
| GET | `/templates/gelombang` | admin | Download template `template-gelombang.xlsx` |

---

## G. Onboarding Profil Siswa (Mobile)

**Prasyarat:** sudah login mobile (`X-Client: mobile`). Semua request memakai header:

```
Accept: application/json
Authorization: Bearer {token}
```

**Identitas:** siswa login dengan `username` = **NIS**. NIS di onboarding bersifat **read-only** (diambil dari `users.username`).

**Data yang dilengkapi:** data diri (nama lengkap, NIS, jenis kelamin, no HP/WA, email aktif, alamat domisili), akademik (kelas, jurusan, tahun ajaran dari gelombang), dan orang tua/wali (nama, no HP/WA, alamat).

### 1. Ambil Profil Sendiri

```
GET {{base_url}}/siswa/me
```

**Output:** `200 OK`

```json
{
  "data": {
    "user": {
      "id": 4,
      "name": "Siswa Teladan",
      "username": "0012345",
      "email": null
    },
    "siswa": {
      "id": 1,
      "nis": "0012345",
      "jenis_kelamin": null,
      "kelas": null,
      "telp": null,
      "alamat": null,
      "nama_ortu": null,
      "telp_ortu": null,
      "alamat_ortu": null
    },
    "akademik": {
      "jurusan": null,
      "gelombang": null
    },
    "profil_confirmed_at": null,
    "profil_terkonfirmasi": false,
    "profil_lengkap": false
  }
}
```

> `akademik.gelombang` memuat `tahun_ajaran` (tidak ada kolom tahun ajaran terpisah). `profil_lengkap` bernilai `true` jika seluruh field wajib konfirmasi sudah terisi.

### 2. Lengkapi / Ubah Profil

```
PUT {{base_url}}/siswa/me/profil
```

**Body (raw, JSON)** — partial, semua field opsional:

```json
{
  "name": "Siswa Teladan",
  "jenis_kelamin": "L",
  "telp": "081234567890",
  "email": "siswa@example.com",
  "alamat": "Jl. Contoh No. 1, Magelang",
  "kelas": "XII TJKT 1",
  "jurusan_id": 7,
  "gelombang_id": 1,
  "nama_ortu": "Budi Santoso",
  "telp_ortu": "081234567891",
  "alamat_ortu": "Jl. Contoh No. 1, Magelang"
}
```

**Output:** `200 OK`

```json
{
  "message": "Profil berhasil diperbarui.",
  "data": { "...": "sama seperti GET /siswa/me" }
}
```

**Aturan:**

- `name` disimpan ke `users.name`; `email` ke `users.email` (unik, bukan identitas login).
- `nis` dan `username` **tidak diterima** dari siswa.
- Hanya bisa dilakukan sebelum profil dikonfirmasi. Setelah konfirmasi → `422 PROFIL_SUDAH_DIKONFIRMASI` (hubungi admin).

### 3. Konfirmasi Profil

```
PUT {{base_url}}/siswa/me/konfirmasi
```

Tanpa body. Validasi kelengkapan: `name`, `jenis_kelamin`, `telp`, `email`, `alamat`, `kelas`, `jurusan_id`, `gelombang_id`, `nama_ortu`, `telp_ortu`, `alamat_ortu`.

**Output sukses:** `200 OK`

```json
{
  "message": "Profil berhasil dikonfirmasi.",
  "data": { "...": "profil dengan profil_terkonfirmasi = true" }
}
```

**Belum lengkap:** `422 Unprocessable Entity`

```json
{
  "message": "Profil belum lengkap.",
  "code": "PROFIL_BELUM_LENGKAP",
  "errors": {
    "email": ["Email wajib diisi."],
    "alamat": ["Alamat wajib diisi."]
  }
}
```

**Sudah pernah dikonfirmasi:** `200 OK` → `{ "message": "Profil sudah dikonfirmasi sebelumnya." }`

### 4. Error Onboarding

| Code | HTTP | Kapan |
|---|---|---|
| `PROFIL_BELUM_KONFIRMASI` | `403` | Mengakses endpoint transaksional sebelum konfirmasi (Sprint 3+) |
| `PROFIL_BELUM_LENGKAP` | `422` | Konfirmasi saat masih ada field wajib kosong |
| `PROFIL_SUDAH_DIKONFIRMASI` | `422` | Siswa mengubah profil setelah konfirmasi |

### 5. Template Excel Bulk Upload

Admin dapat mengunduh template siap pakai untuk import data via `GET /api/templates/{type}` (auth: `admin`, header `Authorization: Bearer {token}` atau session).

| Tipe | File | Kolom | Keterangan |
|---|---|---|---|
| `guru` | `template-guru.xlsx` | `nip`, `nama` | Wajib diisi. `nip` dinormalisasi (hindari notasi ilmiah), jadi username/login. |
| `siswa` | `template-siswa.xlsx` | `nis`, `nama`, `jenis_kelamin`, `kelas`, `jurusan`, `gelombang`, `telp`, `email`, `alamat`, `nama_ortu`, `telp_ortu`, `alamat_ortu` | `nis` & `nama` wajib. `jenis_kelamin` `L`/`P` atau `Laki-laki`/`Perempuan`. `jurusan` bisa kode/nama (case-insensitive). `gelombang` berdasarkan nama. Kolom profil boleh kosong → diisi saat onboarding. |
| `perusahaan` | `template-perusahaan.xlsx` | `nama`, `alamat`, `latitude`, `longitude`, `pimpinan`, `telp`, `email`, `deskripsi`, `kuota`, `jurusan_kode` | Ikuti aturan import perusahaan. |
| `kompetensi` | `template-kompetensi.xlsx` | `jurusan_kode`, `nama`, `kode` | `jurusan_kode` wajib merujuk jurusan valid. |

> Password default hasil import: NIP (guru) / NIS (siswa).

### 6. Alur Aplikasi Mobile

```
Login (username = NIS)
  → GET /siswa/me
  → profil_terkonfirmasi == false ? tampilkan onboarding
      → PUT /siswa/me/profil (isi bertahap)
      → PUT /siswa/me/konfirmasi
  → masuk ke halaman utama
```

Setelah konfirmasi, siswa **tidak bisa** mengubah data diri/akademik/orang tua/wali. Perubahan hanya oleh admin (validasi sekolah); siswa tetap bisa mengubah kata sandi lewat `PUT /api/user/password`.