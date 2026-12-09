<?php

namespace App\Models;

use App\Models\Concerns\HasBmiData;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasBmiData;

    protected $fillable = [
        'name',
        'email',
        'password',
        'age',
        'birth_date',
        'gender',
        'profile_photo',
        'role',
    ];

    protected $hidden = ['password'];

    protected function casts(): array
    {
        return [
            'password' => 'hashed',
            'age' => 'integer',
            'birth_date' => 'date:Y-m-d',
        ];
    }

    // Menghitung umur otomatis berdasarkan tanggal lahir
    public function getAgeAttribute($value)
    {
        if ($this->birth_date !== null) {
            return (int) $this->birth_date->age;
        }

        return $value !== null ? (int) $value : null;
    }
}
