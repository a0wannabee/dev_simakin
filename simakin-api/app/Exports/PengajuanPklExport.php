<?php

namespace App\Exports;

use Illuminate\Support\Collection;
use Maatwebsite\Excel\Concerns\FromCollection;
use Maatwebsite\Excel\Concerns\ShouldAutoSize;
use Maatwebsite\Excel\Concerns\WithHeadings;
use Maatwebsite\Excel\Concerns\WithMapping;

class PengajuanPklExport implements FromCollection, ShouldAutoSize, WithHeadings, WithMapping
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
            'No', 'Siswa', 'NIS', 'Perusahaan', 'Gelombang', 'Status',
            'Sumber Pilihan', 'Tanggal Pengajuan', 'Alasan Penolakan',
            'Diverifikasi Oleh', 'Tanggal Verifikasi',
        ];
    }

    public function map($pengajuan): array
    {
        return [
            ++$this->row,
            $pengajuan->siswa?->user?->name,
            $pengajuan->siswa?->nis,
            $pengajuan->perusahaan?->nama,
            $pengajuan->gelombang?->nama,
            $pengajuan->status,
            $pengajuan->sumber_pilihan,
            $pengajuan->created_at?->format('Y-m-d H:i:s'),
            $pengajuan->alasan_penolakan,
            $pengajuan->verifier?->name,
            $pengajuan->verified_at?->format('Y-m-d H:i:s'),
        ];
    }
}
