<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Reminder extends Model
{
    protected $table = 'reminders';

    protected $fillable = [
        'user_id', 'reminder_day', 'reminder_time', 'frequency', 'interval_days', 'is_enabled',
    ];

    protected function casts(): array
    {
        return [
            'reminder_day' => 'integer',
            'interval_days' => 'integer',
            'is_enabled' => 'boolean',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
