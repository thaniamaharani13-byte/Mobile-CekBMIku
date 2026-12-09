<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class BmiCategory extends Model
{
    protected $table = 'bmi_categories';

    public $timestamps = false;

    protected $fillable = ['category_name', 'description'];

    public function articles(): HasMany
    {
        return $this->hasMany(Article::class, 'category_id');
    }

    public function results(): HasMany
    {
        return $this->hasMany(BmiResult::class, 'category_id');
    }
}
