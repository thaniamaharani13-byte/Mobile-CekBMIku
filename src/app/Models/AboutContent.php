<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class AboutContent extends Model
{
    protected $fillable = ['title', 'opening', 'goal', 'features', 'email', 'image'];
}
