<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** Bentuk sama dengan FeedbackItem.fromJson di Flutter. */
class FeedbackResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => (string) $this->id,
            'userEmail' => $this->user_email,
            'userName' => $this->user_name,
            'message' => $this->message,
            'createdAt' => ($this->created_at ?? now())->toIso8601String(),
        ];
    }
}
