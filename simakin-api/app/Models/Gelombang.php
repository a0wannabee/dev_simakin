<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;

#[Fillable([
    'tahun_ajaran',
    'nama',
    'daftar_mulai',
    'daftar_selesai',
    'praktik_mulai',
    'praktik_selesai',
    'is_active',
])]
class Gelombang extends Model
{
    /**
     * Default attributes for new instances.
     *
     * @var array<string, mixed>
     */
    protected $attributes = [
        'is_active' => false,
    ];

    /**
     * Nama tabel (singular, sesuai konvensi proyek).
     *
     * @var string
     */
    protected $table = 'gelombang';

    /**
     * The attributes that are mass assignable.
     *
     * @var array<int, string>
     */
    protected $fillable = [
        'tahun_ajaran',
        'nama',
        'daftar_mulai',
        'daftar_selesai',
        'praktik_mulai',
        'praktik_selesai',
        'is_active',
    ];

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'daftar_mulai' => 'date',
            'daftar_selesai' => 'date',
            'praktik_mulai' => 'date',
            'praktik_selesai' => 'date',
            'is_active' => 'boolean',
        ];
    }

    /**
     * Enforce single active gelombang: when a gelombang is saved as active,
     * deactivate all other gelombang records.
     */
    protected static function booted(): void
    {
        static::saving(function (Gelombang $gelombang) {
            if ($gelombang->is_active) {
                static::where('id', '!=', $gelombang->id)->update(['is_active' => false]);
            }
        });
    }
}
