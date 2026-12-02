<?php

namespace App\Http\Controllers;

use App\Exports\GuruExport;
use App\Http\Requests\User\StoreGuruRequest;
use App\Http\Requests\User\UpdateGuruRequest;
use App\Http\Resources\GuruResource;
use App\Imports\GuruImport;
use App\Models\AbsensiSiswa;
use App\Models\Guru;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Maatwebsite\Excel\Facades\Excel;

class GuruController extends Controller
{
    public function index(Request $request)
    {
        $guru = Guru::query()
            ->with('user')
            ->when($request->filled('search'), function ($query) use ($request) {
                $search = $request->string('search')->toString();
                $query->where(function ($w) use ($search) {
                    $w->where('nip', 'like', "%{$search}%")
                        ->orWhereHas('user', fn ($u) => $u->where('name', 'like', "%{$search}%")->orWhere('username', 'like', "%{$search}%"));
                });
            })
            ->orderBy('nip')
            ->paginate(20);

        return GuruResource::collection($guru);
    }

    public function store(StoreGuruRequest $request)
    {
        $data = $request->validated();

        $guru = DB::transaction(function () use ($data) {
            // Identitas login guru selalu NIP (lihat AGENTS.md & 003-api-endpoints.md §9).
            $user = User::create([
                'name' => $data['name'],
                'username' => $data['nip'],
                'email' => $data['email'] ?? null,
                'password' => $data['password'],
                'role_id' => 2,
            ]);

            return Guru::create([
                'user_id' => $user->id,
                'nip' => $data['nip'],
                'telp' => $data['telp'] ?? null,
                'jurusan_id' => $data['jurusan_id'] ?? null,
                'kuota_bimbingan' => $data['kuota_bimbingan'] ?? null,
                'alamat' => $data['alamat'] ?? null,
                'is_active' => $data['is_active'] ?? true,
            ])->load('user');
        });

        return response()->json([
            'message' => 'Guru berhasil disimpan.',
            'data' => new GuruResource($guru),
        ], 201);
    }

    public function show(Guru $guru)
    {
        return new GuruResource($guru->load('user'));
    }

    public function update(UpdateGuruRequest $request, Guru $guru)
    {
        $data = $request->validated();

        $guru = DB::transaction(function () use ($data, $guru) {
            $user = $guru->user;
            $userData = [];

            if (array_key_exists('name', $data)) {
                $userData['name'] = $data['name'];
            }

            if (array_key_exists('email', $data)) {
                $userData['email'] = $data['email'];
            }

            // NIP adalah identitas login; username tidak boleh menyimpang dari NIP.
            if (array_key_exists('nip', $data) && ! empty($data['nip'])) {
                $userData['username'] = $data['nip'];
            }

            if (array_key_exists('password', $data) && ! empty($data['password'])) {
                $userData['password'] = $data['password'];
            }

            if (! empty($userData)) {
                $user->update($userData);
            }

            $guruData = [];

            if (array_key_exists('nip', $data)) {
                $guruData['nip'] = $data['nip'];
            }

            if (array_key_exists('telp', $data)) {
                $guruData['telp'] = $data['telp'];
            }

            if (array_key_exists('jurusan_id', $data)) {
                $guruData['jurusan_id'] = $data['jurusan_id'];
            }

            if (array_key_exists('kuota_bimbingan', $data)) {
                $guruData['kuota_bimbingan'] = $data['kuota_bimbingan'];
            }

            if (array_key_exists('alamat', $data)) {
                $guruData['alamat'] = $data['alamat'];
            }

            if (array_key_exists('is_active', $data)) {
                $guruData['is_active'] = $data['is_active'];
            }

            if (! empty($guruData)) {
                $guru->update($guruData);
            }

            return $guru->fresh()->load('user');
        });

        return response()->json([
            'message' => 'Guru berhasil diperbarui.',
            'data' => new GuruResource($guru),
        ]);
    }

    public function destroy(Guru $guru)
    {
        DB::transaction(function () use ($guru) {
            $user = $guru->user;

            $guru->delete();

            if ($user) {
                // Hard delete (tanpa soft delete) agar username/NIP bisa dipakai ulang.
                $user->tokens()->delete();
                if (method_exists($user, 'forceDelete')) {
                    $user->forceDelete();
                } else {
                    $user->delete();
                }
            }
        });

        return response()->json([
            'message' => 'Guru berhasil dihapus.',
        ]);
    }

    public function bulkUpload(Request $request)
    {
        $request->validate([
            'file' => ['required', 'file', 'mimes:xlsx,xls,csv', 'max:10240'],
        ]);

        $result = (new GuruImport)->import(
            $request->file('file')->getRealPath(),
            $request->file('file')->getClientOriginalExtension()
        );

        return response()->json($result->toArray());
    }

    /**
     * List siswa bimbingan guru (dari lokasi_pkl active).
     */
    public function siswaBimbingan(Guru $guru)
    {
        $tanggal = request()->input('tanggal', now()->toDateString());

        $lokasiList = $guru->lokasiPkl()->where('status', 'active')->with(['siswa.user', 'siswa.jurusan', 'perusahaan', 'gelombang'])->get();

        $data = $lokasiList->map(function ($lokasi) use ($tanggal) {
            $absensi = AbsensiSiswa::where('siswa_id', $lokasi->siswa->id)
                ->whereDate('tanggal', $tanggal)
                ->first();

            return [
                'siswa' => [
                    'id' => $lokasi->siswa->id,
                    'nis' => $lokasi->siswa->nis,
                    'nama' => $lokasi->siswa->user?->name,
                ],
                'perusahaan' => $lokasi->perusahaan?->nama,
                'presensi_hari_ini' => $absensi ? [
                    'status' => $absensi->status,
                    'jam_masuk' => $absensi->jam_masuk,
                ] : null,
                'jurnal_hari_ini' => null,
            ];
        });

        return response()->json(['data' => $data]);
    }

    public function export(Request $request)
    {
        $query = Guru::query()->with(['user', 'jurusan']);

        if ($request->filled('search')) {
            $search = $request->string('search')->toString();
            $query->where(function ($w) use ($search) {
                $w->where('nip', 'like', "%{$search}%")
                    ->orWhereHas('user', fn ($u) => $u->where('name', 'like', "%{$search}%"));
            });
        }
        if ($request->filled('is_active')) {
            $query->where('is_active', $request->boolean('is_active'));
        }

        $items = $query->orderBy('nip')->get();

        $filename = 'guru-'.now()->format('Y-m-d').'.xlsx';

        return Excel::download(
            new GuruExport($items),
            $filename,
            \Maatwebsite\Excel\Excel::XLSX,
            ['Content-Type' => 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet']
        );
    }
}
