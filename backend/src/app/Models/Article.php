<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

class Article extends Model
{
    protected $table = 'articles';

    protected $fillable = [
        'category_id', 'topic_category', 'title', 'content', 'source_url',
        'image_path', 'status', 'published_at',
    ];

    protected function casts(): array
    {
        return ['published_at' => 'datetime'];
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(BmiCategory::class, 'category_id');
    }

    public function favoritedBy(): BelongsToMany
    {
        return $this->belongsToMany(User::class, 'article_favorites')->withTimestamps();
    }

    /** Hanya artikel yang sudah diterbitkan oleh admin. */
    public function scopePublished(Builder $query): Builder
    {
        return $query->where('status', 'published');
    }
}
