<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Feedback extends Model
{
    protected $table = 'feedbacks';

    protected $fillable = ['user_id', 'user_name', 'user_email', 'message'];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
