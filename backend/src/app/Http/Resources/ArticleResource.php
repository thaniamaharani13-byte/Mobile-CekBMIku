<?php

namespace App\Http\Resources;

use App\Support\Bmi;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** Bentuk sama dengan ArticleItem.fromJson di Flutter, ditambah beberapa kolom dari database tim. */
class ArticleResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $path = $this->image_path;
        $imageUrl = null;
        if ($path) {
            $imageUrl = (str_starts_with($path, 'http') || str_starts_with($path, 'assets/'))
                ? $path
                : url('storage/'.ltrim($path, '/'));
        }

        return [
            'id' => (string) $this->id,
            'title' => $this->title,
            'description' => $this->content,
            'image' => $path ?? '',
            'category' => Bmi::label($this->category?->category_name),
            // tambahan (diabaikan Flutter bila tidak dipakai)
            'imageUrl' => $imageUrl,
            'topicCategory' => $this->topic_category,
            'sourceUrl' => $this->source_url,
            'status' => $this->status,
            'publishedAt' => $this->published_at?->toIso8601String(),
        ];
    }
}
