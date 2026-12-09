<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Http\Controllers\Controller;
use App\Models\AboutContent;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AboutAdminController extends Controller
{
    /** PUT /api/v1/admin/about */
    public function update(Request $request): JsonResponse
    {
        $data = $request->validate([
            'title' => ['required', 'string', 'max:255'],
            'opening' => ['required', 'string'],
            'goal' => ['required', 'string'],
            'features' => ['required', 'string'],
            'email' => ['required', 'email', 'max:255'],
            'image' => ['nullable', 'string', 'max:255'],
        ]);

        $about = AboutContent::first();
        $about ? $about->update($data) : ($about = AboutContent::create($data));

        return response()->json(['message' => 'Tentang Kami diperbarui.', 'data' => $about->fresh()->only(
            ['title', 'opening', 'goal', 'features', 'email', 'image']
        )]);
    }
}
