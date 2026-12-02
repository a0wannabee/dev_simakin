<?php

namespace App\Exports;

use Illuminate\Support\Collection;
use Maatwebsite\Excel\Concerns\FromCollection;
use Maatwebsite\Excel\Concerns\ShouldAutoSize;
use Maatwebsite\Excel\Concerns\WithHeadings;
use Maatwebsite\Excel\Concerns\WithMapping;

class LokasiPklExport implements FromCollection, ShouldAutoSize, WithHeadings, WithMapping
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
            'No', 'Siswa', 'NIS', 'Guru Pembimbing', 'Perusahaan', 'Gelombang',
            'Status', 'Pembimbing Industri', 'Latitude', 'Longitude', 'Catatan',
            'Tanggal Mulai', 'Tanggal Selesai',
        ];
    }

    public function map($lokasi): array
    {
        return [
            ++$this->row,
            $lokasi->siswa?->user?->name,
            $lokasi->siswa?->nis,
            $lokasi->guru?->user?->name,
            $lokasi->perusahaan?->nama,
            $lokasi->gelombang?->nama,
            $lokasi->status,
            $lokasi->pembimbing_industri,
            $lokasi->latitude,
            $lokasi->longitude,
            $lokasi->catatan,
            $lokasi->tanggal_mulai?->format('Y-m-d'),
            $lokasi->tanggal_selesai?->format('Y-m-d'),
        ];
    }
}
