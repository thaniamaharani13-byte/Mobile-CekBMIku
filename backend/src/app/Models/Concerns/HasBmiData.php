<?php

namespace App\Models\Concerns;

use App\Models\Article;
use App\Models\BmiResult;
use App\Models\BmiTarget;
use App\Models\Feedback;
use App\Models\Reminder;
use App\Models\UserNotification;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * Relasi data CekBMIKu untuk model User.
 */
trait HasBmiData
{
    public function bmiResults(): HasMany
    {
        return $this->hasMany(BmiResult::class);
    }

    public function bmiTargets(): HasMany
    {
        return $this->hasMany(BmiTarget::class);
    }

    public function reminders(): HasMany
    {
        return $this->hasMany(Reminder::class);
    }

    public function userNotifications(): HasMany
    {
        return $this->hasMany(UserNotification::class);
    }

    public function favoriteArticles(): BelongsToMany
    {
        return $this->belongsToMany(Article::class, 'article_favorites')->withTimestamps();
    }

    public function feedbacks(): HasMany
    {
        return $this->hasMany(Feedback::class);
    }

    public function isAdmin(): bool
    {
        return $this->role === 'admin';
    }
}
