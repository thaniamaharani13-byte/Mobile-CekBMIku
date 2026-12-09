<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class UserResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'email' => $this->email,
            'age' => $this->age,
            'birth_date' => $this->birth_date?->format('Y-m-d'),
            'gender' => $this->gender,
            'role' => $this->role,
            // Path relatif di penyimpanan publik (mis. profile-photos/abc.jpg).
            // Aplikasi menyusun alamat lengkapnya dari alamat API yang dipakainya.
            'profile_photo' => $this->profile_photo,
            'createdAt' => $this->created_at?->toIso8601String(),
        ];
    }
}
