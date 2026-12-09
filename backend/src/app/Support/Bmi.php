<?php

namespace App\Support;

use App\Models\BmiCategory;

/**
 * Rumus & pemetaan kategori yang sama dengan aplikasi Flutter
 * (bmi_bloc.dart dan broca_calculator.dart).
 */
final class Bmi
{
    /** Label di aplikasi => nama kategori di database tim. */
    private const LABEL_TO_DB = [
        'Kurus' => 'Kurus',
        'Normal' => 'Normal',
        'Kelebihan Berat Badan' => 'Berat Badan Berlebih',
        'Obesitas' => 'Obesitas',
    ];

    public static function category(float $bmi): string
    {
        if ($bmi < 18.5) {
            return 'Kurus';
        }
        if ($bmi < 25) {
            return 'Normal';
        }
        if ($bmi < 30) {
            return 'Kelebihan Berat Badan';
        }

        return 'Obesitas';
    }

    /** Berat ideal (Broca). 0 jika tinggi <= 100 cm atau jenis kelamin tidak diketahui. */
    public static function idealWeight(float $heightCm, ?string $gender): float
    {
        if ($heightCm <= 100 || ! in_array($gender, ['L', 'P'], true)) {
            return 0.0;
        }
        $base = $heightCm - 100;
        $reduction = $gender === 'L' ? 0.10 : 0.15;

        return round($base - ($reduction * $base), 2);
    }

    public static function dbName(string $label): string
    {
        return self::LABEL_TO_DB[$label] ?? $label;
    }

    public static function label(?string $dbName): string
    {
        $flip = array_flip(self::LABEL_TO_DB);

        return $flip[$dbName] ?? ($dbName ?? '');
    }

    public static function categoryId(string $label): ?int
    {
        $id = BmiCategory::where('category_name', self::dbName($label))->value('id');

        return $id === null ? null : (int) $id;
    }

    public static function labels(): array
    {
        return array_keys(self::LABEL_TO_DB);
    }
}
