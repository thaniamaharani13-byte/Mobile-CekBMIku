<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class BmiTarget extends Model
{
    protected $table = 'bmi_targets';

    protected $fillable = [
        'user_id', 'target_type', 'target_value', 'start_date', 'target_date',
        'baseline_value', 'height_at_creation_cm', 'status', 'progress_status',
        'last_notified_status', 'target_achieved_notified_at',
    ];

    protected function casts(): array
    {
        return [
            'target_value' => 'float',
            'baseline_value' => 'float',
            'height_at_creation_cm' => 'float',
            'start_date' => 'date',
            'target_date' => 'date',
            'target_achieved_notified_at' => 'datetime',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
