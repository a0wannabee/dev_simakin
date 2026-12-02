<?php

namespace App\Exports;

use Illuminate\Support\Collection;
use Maatwebsite\Excel\Concerns\FromCollection;
use Maatwebsite\Excel\Concerns\ShouldAutoSize;
use Maatwebsite\Excel\Concerns\WithHeadings;
use Maatwebsite\Excel\Concerns\WithMapping;

class PerusahaanExport implements FromCollection, ShouldAutoSize, WithHeadings, WithMapping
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
            'No', 'Nama', 'Alamat', 'Latitude', 'Longitude', 'Pimpinan', 'Telp',
            'Email', 'Deskripsi', 'Kuota', 'Bidang Usaha', 'Jurusan', 'Status Aktif',
        ];
    }

    public function map($perusahaan): array
    {
        return [
            ++$this->row,
            $perusahaan->nama,
            $perusahaan->alamat,
            $perusahaan->latitude,
            $perusahaan->longitude,
            $perusahaan->pimpinan,
            $perusahaan->telp,
            $perusahaan->email,
            $perusahaan->deskripsi,
            $perusahaan->kuota,
            $perusahaan->bidang_usaha,
            $perusahaan->jurusan?->pluck('nama')->implode(', '),
            $perusahaan->is_active ? 'Aktif' : 'Nonaktif',
        ];
    }
}
