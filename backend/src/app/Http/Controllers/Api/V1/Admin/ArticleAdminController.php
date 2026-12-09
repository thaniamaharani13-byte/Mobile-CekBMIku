<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\ArticleResource;
use App\Models\Article;
use App\Services\ArticleNotificationService;
use App\Support\Bmi;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ArticleAdminController extends Controller
{
    private function rules(bool $creating): array
    {
        $req = $creating ? 'required' : 'sometimes';

        return [
            'title' => [$req, 'string', 'max:200'],
            'description' => [$req, 'string'],
            'image' => ['nullable', 'string', 'max:255'],
            'category' => [$req, 'in:'.implode(',', Bmi::labels())],
            'topicCategory' => ['nullable', 'string', 'max:30'],
            'sourceUrl' => ['nullable', 'url', 'max:2048'],
            'status' => ['nullable', 'in:draft,published'],
        ];
    }

    /** Petakan nama field aplikasi -> kolom tabel tim (hanya field yang dikirim). */
    private function columns(array $data): array
    {
        $out = [];
        if (array_key_exists('title', $data)) {
            $out['title'] = trim($data['title']);
        }
        if (array_key_exists('description', $data)) {
            $out['content'] = $data['description'];
        }
        if (array_key_exists('image', $data)) {
            $out['image_path'] = $data['image'];
        }
        if (array_key_exists('topicCategory', $data)) {
            $out['topic_category'] = $data['topicCategory'];
        }
        if (array_key_exists('sourceUrl', $data)) {
            $out['source_url'] = $data['sourceUrl'];
        }
        if (array_key_exists('status', $data) && $data['status'] !== null) {
            $out['status'] = $data['status'];
        }
        if (array_key_exists('category', $data)) {
            $out['category_id'] = Bmi::categoryId($data['category']);
        }

        return $out;
    }

    /**
     * Kirim notifikasi "artikel baru" ke pengguna yang kategori BMI terbarunya sama.
     * Mengikuti saklar CEKBMIKU_ARTICLE_PUBLISHING_ENABLED yang juga dipakai web admin,
     * dan tidak pernah menggagalkan penyimpanan artikel bila notifikasi bermasalah.
     */
    private function notifyUsers(Article $article): void
    {
        if (! config('cekbmiku.article_publishing_enabled')) {
            return;
        }

        try {
            app(ArticleNotificationService::class)->createNotificationsForArticle($article->id);
        } catch (\Throwable $e) {
            report($e);
        }
    }

    /** GET /api/v1/admin/articles — semua status */
    public function index(Request $request): JsonResponse
    {
        $items = Article::with('category')->orderByDesc('id')->get();

        return response()->json(['data' => ArticleResource::collection($items)->resolve($request)]);
    }

    /** POST /api/v1/admin/articles */
    public function store(Request $request): JsonResponse
    {
        $data = $request->validate($this->rules(true));
        $cols = $this->columns($data);

        if (empty($cols['category_id'])) {
            return response()->json(['message' => 'Kategori BMI belum tersedia di database.'], 422);
        }
        $cols['status'] = $cols['status'] ?? 'published';
        $cols['published_at'] = $cols['status'] === 'published' ? now() : null;

        $article = Article::create($cols)->load('category');

        if ($article->status === 'published') {
            $this->notifyUsers($article);
        }

        return response()->json([
            'message' => 'Artikel ditambahkan.',
            'data' => (new ArticleResource($article))->resolve($request),
        ], 201);
    }

    /** PUT /api/v1/admin/articles/{id} */
    public function update(Request $request, int $id): JsonResponse
    {
        $article = Article::findOrFail($id);
        $cols = $this->columns($request->validate($this->rules(false)));

        if (array_key_exists('category_id', $cols) && empty($cols['category_id'])) {
            return response()->json(['message' => 'Kategori BMI belum tersedia di database.'], 422);
        }
        if (($cols['status'] ?? null) === 'published' && $article->published_at === null) {
            $cols['published_at'] = now();
        }

        $wasPublished = $article->status === 'published';
        $article->update($cols);

        if (! $wasPublished && $article->fresh()->status === 'published') {
            $this->notifyUsers($article);
        }

        return response()->json([
            'message' => 'Artikel diperbarui.',
            'data' => (new ArticleResource($article->fresh('category')))->resolve($request),
        ]);
    }

    /** DELETE /api/v1/admin/articles/{id} */
    public function destroy(int $id): JsonResponse
    {
        Article::findOrFail($id)->delete();

        return response()->json(['message' => 'Artikel dihapus.']);
    }
}
