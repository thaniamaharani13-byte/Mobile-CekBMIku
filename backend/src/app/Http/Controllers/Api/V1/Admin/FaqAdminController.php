<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Http\Controllers\Controller;
use App\Models\Faq;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class FaqAdminController extends Controller
{
    private function format(Faq $f): array
    {
        return ['id' => (string) $f->id, 'question' => $f->question, 'answer' => $f->answer];
    }

    /** POST /api/v1/admin/faqs */
    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'question' => ['required', 'string', 'max:255'],
            'answer' => ['required', 'string'],
        ]);

        return response()->json([
            'message' => 'FAQ ditambahkan.',
            'data' => $this->format(Faq::create($data)),
        ], 201);
    }

    /** PUT /api/v1/admin/faqs/{id} */
    public function update(Request $request, int $id): JsonResponse
    {
        $faq = Faq::findOrFail($id);
        $faq->update($request->validate([
            'question' => ['sometimes', 'required', 'string', 'max:255'],
            'answer' => ['sometimes', 'required', 'string'],
        ]));

        return response()->json(['message' => 'FAQ diperbarui.', 'data' => $this->format($faq->fresh())]);
    }

    /** DELETE /api/v1/admin/faqs/{id} */
    public function destroy(int $id): JsonResponse
    {
        Faq::findOrFail($id)->delete();

        return response()->json(['message' => 'FAQ dihapus.']);
    }
}
