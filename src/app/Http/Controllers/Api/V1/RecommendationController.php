<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\LifestyleSuggestion;
use App\Models\MakananVitamin;
use App\Support\Bmi;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class RecommendationController extends Controller
{
    /** GET /api/v1/recommendations?category=Kurus — saran makanan, vitamin, gaya hidup */
    public function index(Request $request): JsonResponse
    {
        $data = $request->validate([
            'category' => ['required', 'in:'.implode(',', Bmi::labels())],
        ]);

        $categoryId = Bmi::categoryId($data['category']);
        $mv = $categoryId ? MakananVitamin::where('category_id', $categoryId)->first() : null;

        $suggestions = $categoryId
            ? LifestyleSuggestion::where('category_id', $categoryId)->orderBy('id')->get()->map(fn ($s) => [
                'id' => (string) $s->id,
                'title' => $s->title,
                'content' => $s->content,
                'sourceUrl' => $s->source_url,
                'image' => $s->image_path ?? '',
                'type' => $s->type,
            ])
            : collect();

        $lines = fn (?string $text) => array_values(array_filter(array_map('trim', preg_split('/\r?\n/', (string) $text))));

        return response()->json(['data' => [
            'category' => $data['category'],
            'food' => $mv?->saran_makanan ?? '',
            'foodItems' => $lines($mv?->saran_makanan),
            'vitamin' => $mv?->saran_vitamin ?? '',
            'vitaminItems' => $lines($mv?->saran_vitamin),
            'suggestions' => $suggestions,
        ]]);
    }
}
