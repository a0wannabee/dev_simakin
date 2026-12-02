<?php

namespace App\Exports;

use Illuminate\Support\Collection;
use Maatwebsite\Excel\Concerns\FromCollection;
use Maatwebsite\Excel\Concerns\ShouldAutoSize;
use Maatwebsite\Excel\Concerns\WithHeadings;
use Maatwebsite\Excel\Concerns\WithMapping;

class GuruExport implements FromCollection, ShouldAutoSize, WithHeadings, WithMapping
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
            'No', 'NIP', 'Nama', 'Email', 'Jurusan', 'Kuota Bimbingan', 'Telp',
            'Alamat', 'Status Aktif',
        ];
    }

    public function map($guru): array
    {
        return [
            ++$this->row,
            $guru->nip,
            $guru->user?->name,
            $guru->user?->email,
            $guru->jurusan?->nama,
            $guru->kuota_bimbingan,
            $guru->telp,
            $guru->alamat,
            $guru->is_active ? 'Aktif' : 'Nonaktif',
        ];
    }
}
