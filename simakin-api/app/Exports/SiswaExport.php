<?php

namespace App\Exports;

use Illuminate\Support\Collection;
use Maatwebsite\Excel\Concerns\FromCollection;
use Maatwebsite\Excel\Concerns\ShouldAutoSize;
use Maatwebsite\Excel\Concerns\WithHeadings;
use Maatwebsite\Excel\Concerns\WithMapping;

class SiswaExport implements FromCollection, ShouldAutoSize, WithHeadings, WithMapping
{
    private int $row = 0;

    public function __construct(private Collection $items) {}

    public function collection(): Collection
    {
        return $this->items instanceof Collection
            ? $this->items
            : collect($this->items);
    }

    public function headings(): array
    {
        return [
            'No', 'NIS', 'Nama', 'Kelas', 'Jurusan', 'Gelombang', 'Jenis Kelamin',
            'Telp', 'Email', 'Alamat', 'Nama Ortu', 'Telp Ortu', 'Alamat Ortu',
            'Profil Terkonfirmasi', 'Status Aktif',
        ];
    }

    public function map($siswa): array
    {
        return [
            ++$this->row,
            $siswa->nis,
            $siswa->user?->name,
            $siswa->kelas,
            $siswa->jurusan?->nama,
            $siswa->gelombang?->nama,
            $siswa->jenis_kelamin,
            $siswa->telp,
            $siswa->user?->email,
            $siswa->alamat,
            $siswa->nama_ortu,
            $siswa->telp_ortu,
            $siswa->alamat_ortu,
            $siswa->profil_confirmed_at ? 'Ya' : 'Belum',
            $siswa->is_active ? 'Aktif' : 'Nonaktif',
        ];
    }
}
