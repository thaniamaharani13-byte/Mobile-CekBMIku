<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** Bentuk sama dengan AppNotice.fromJson di Flutter. */
class NotificationResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => (string) $this->id,
            'title' => $this->title,
            'message' => $this->message,
            'createdAt' => ($this->created_at ?? now())->toIso8601String(),
            // 'article' = kabar artikel baru dari admin; selain itu ikon lonceng biasa
            'icon' => $this->notification_type === 'article' ? 'article' : 'bell',
            'unread' => ! $this->is_read,
            'type' => $this->notification_type,
            'articleId' => $this->article_id === null ? null : (string) $this->article_id,
        ];
    }
}
