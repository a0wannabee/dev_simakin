<?php

namespace App\Exports;

use Illuminate\Support\Collection;
use Maatwebsite\Excel\Concerns\FromCollection;
use Maatwebsite\Excel\Concerns\ShouldAutoSize;
use Maatwebsite\Excel\Concerns\WithHeadings;
use Maatwebsite\Excel\Concerns\WithMapping;

class SikapExport implements FromCollection, ShouldAutoSize, WithHeadings, WithMapping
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
        return ['No', 'Nama', 'Deskripsi', 'Status Aktif'];
    }

    public function map($sikap): array
    {
        return [
            ++$this->row,
            $sikap->nama,
            $sikap->deskripsi,
            $sikap->is_active ? 'Aktif' : 'Nonaktif',
        ];
    }
}
