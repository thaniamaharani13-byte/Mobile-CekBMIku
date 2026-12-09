<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\ArticleResource;
use App\Models\Article;
use App\Support\Bmi;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ArticleController extends Controller
{
    /** GET /api/v1/articles?category=Kurus — hanya artikel berstatus published */
    public function index(Request $request): JsonResponse
    {
        $query = Article::published()->with('category')->orderByDesc('id');

        if ($label = $request->query('category')) {
            $query->whereHas('category', fn ($q) => $q->where('category_name', Bmi::dbName((string) $label)));
        }

        return response()->json([
            'data' => ArticleResource::collection($query->get())->resolve($request),
        ]);
    }

    /** GET /api/v1/articles/{id} */
    public function show(Request $request, int $id): JsonResponse
    {
        $article = Article::published()->with('category')->findOrFail($id);

        return response()->json(['data' => (new ArticleResource($article))->resolve($request)]);
    }
}
