<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        // Nonaktifkan semua gelombang kecuali satu yang aktif.
        // Prioritas pemilihan gelombang yang tetap aktif:
        //   1. periode praktik sedang berjalan (praktik_mulai <= today <= praktik_selesai)
        //   2. periode pendaftaran sedang berjalan (daftar_mulai <= today <= daftar_selesai)
        //   3. gelombang aktif dengan id tertinggi
        //   4. jika tidak ada yang aktif, aktifkan gelombang terbaru.

        $today = now()->toDateString();

        $activeId = DB::table('gelombang')
            ->where('is_active', true)
            ->where('praktik_mulai', '<=', $today)
            ->where('praktik_selesai', '>=', $today)
            ->orderByDesc('id')
            ->value('id');

        if (! $activeId) {
            $activeId = DB::table('gelombang')
                ->where('is_active', true)
                ->where('daftar_mulai', '<=', $today)
                ->where('daftar_selesai', '>=', $today)
                ->orderByDesc('id')
                ->value('id');
        }

        if (! $activeId) {
            $activeId = DB::table('gelombang')
                ->where('is_active', true)
                ->orderByDesc('id')
                ->value('id');
        }

        if ($activeId) {
            DB::table('gelombang')
                ->where('id', '!=', $activeId)
                ->update(['is_active' => false]);
        } else {
            $latestId = DB::table('gelombang')->orderByDesc('id')->value('id');
            if ($latestId) {
                DB::table('gelombang')->where('id', $latestId)->update(['is_active' => true]);
                DB::table('gelombang')->where('id', '!=', $latestId)->update(['is_active' => false]);
            }
        }
    }

    public function down(): void
    {
        // Tidak ada rollback yang aman.
    }
};
