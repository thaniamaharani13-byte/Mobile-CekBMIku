<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class LifestyleSuggestion extends Model
{
    protected $table = 'lifestyle_suggestions';

    protected $fillable = ['category_id', 'title', 'content', 'source_url', 'image_path', 'type'];

    public function category(): BelongsTo
    {
        return $this->belongsTo(BmiCategory::class, 'category_id');
    }
}
