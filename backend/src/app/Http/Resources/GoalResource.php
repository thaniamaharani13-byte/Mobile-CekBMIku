<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** Bentuk sama dengan BmiGoal.fromJson di Flutter. */
class GoalResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'kind' => $this->target_type,
            'value' => (float) $this->target_value,
            'createdAt' => ($this->created_at ?? now())->toIso8601String(),
            'startDate' => $this->start_date?->format('Y-m-d'),
            'deadline' => $this->target_date?->format('Y-m-d'),
            'baselineValue' => $this->baseline_value === null ? null : (float) $this->baseline_value,
            'heightAtCreation' => $this->height_at_creation_cm === null ? null : (float) $this->height_at_creation_cm,
            'status' => $this->status,
            'progressStatus' => $this->progress_status,
        ];
    }
}
