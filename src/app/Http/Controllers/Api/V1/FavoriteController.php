<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\Article;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class FavoriteController extends Controller
{
    /** GET /api/v1/favorites — daftar id artikel favorit (string, seperti Set<String> di Flutter) */
    public function index(Request $request): JsonResponse
    {
        $ids = $request->user()->favoriteArticles()
            ->pluck('articles.id')
            ->map(fn ($id) => (string) $id)
            ->values();

        return response()->json(['data' => $ids]);
    }

    /** PUT /api/v1/favorites/{articleId} — body {"favorite": true|false}; tanpa body = toggle */
    public function update(Request $request, int $articleId): JsonResponse
    {
        $request->validate(['favorite' => ['nullable', 'boolean']]);

        $article = Article::published()->findOrFail($articleId);
        $relation = $request->user()->favoriteArticles();
        $current = $relation->where('articles.id', $article->id)->exists();
        $want = $request->has('favorite') ? $request->boolean('favorite') : ! $current;

        if ($want && ! $current) {
            $request->user()->favoriteArticles()->attach($article->id);
        } elseif (! $want && $current) {
            $request->user()->favoriteArticles()->detach($article->id);
        }

        return response()->json(['favorite' => $want]);
    }
}
