<?php

namespace App\Http\Resources;

use App\Support\Bmi;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** Bentuk sama dengan BmiResult.fromJson di Flutter. */
class BmiResultResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $gender = $this->gender ?? ($this->relationLoaded('user') ? $this->user?->gender : $request->user()?->gender);

        return [
            'id' => (string) $this->id,
            'userEmail' => ($this->relationLoaded('user') ? $this->user?->email : $request->user()?->email) ?? '',
            'heightCm' => (float) $this->height_cm,
            'weightKg' => (float) $this->weight_kg,
            'bmi' => (float) $this->bmi_value,
            'idealWeight' => Bmi::idealWeight((float) $this->height_cm, $gender),
            'category' => Bmi::label($this->category?->category_name),
            'gender' => in_array($gender, ['L', 'P'], true) ? $gender : 'L',
            'createdAt' => $this->checked_at?->toIso8601String(),
        ];
    }
}
