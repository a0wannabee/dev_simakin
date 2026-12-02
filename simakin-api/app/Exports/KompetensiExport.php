<?php

namespace App\Exports;

use Illuminate\Support\Collection;
use Maatwebsite\Excel\Concerns\FromCollection;
use Maatwebsite\Excel\Concerns\ShouldAutoSize;
use Maatwebsite\Excel\Concerns\WithHeadings;
use Maatwebsite\Excel\Concerns\WithMapping;

class KompetensiExport implements FromCollection, ShouldAutoSize, WithHeadings, WithMapping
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
        return ['No', 'Jurusan', 'Nama', 'Kode', 'Status Aktif'];
    }

    public function map($kompetensi): array
    {
        return [
            ++$this->row,
            $kompetensi->jurusan?->nama,
            $kompetensi->nama,
            $kompetensi->kode,
            $kompetensi->is_active ? 'Aktif' : 'Nonaktif',
        ];
    }
}
