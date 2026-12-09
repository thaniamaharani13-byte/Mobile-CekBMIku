<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class MakananVitamin extends Model
{
    protected $table = 'makanan_vitamin';

    protected $fillable = ['category_id', 'saran_makanan', 'saran_vitamin'];

    public function category(): BelongsTo
    {
        return $this->belongsTo(BmiCategory::class, 'category_id');
    }
}
