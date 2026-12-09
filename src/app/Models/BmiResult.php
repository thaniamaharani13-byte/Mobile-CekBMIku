<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class BmiResult extends Model
{
    protected $table = 'bmi_results';

    // Tabel ini memakai kolom checked_at, bukan created_at/updated_at.
    public $timestamps = false;

    protected $fillable = [
        'user_id', 'category_id', 'height_cm', 'weight_kg', 'bmi_value', 'gender', 'checked_at',
    ];

    protected function casts(): array
    {
        return [
            'height_cm' => 'float',
            'weight_kg' => 'float',
            'bmi_value' => 'float',
            'checked_at' => 'datetime',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(BmiCategory::class, 'category_id');
    }
}
