<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\AboutContent;
use App\Models\Faq;
use Illuminate\Http\JsonResponse;

class ContentController extends Controller
{
    /** GET /api/v1/faqs */
    public function faqs(): JsonResponse
    {
        $items = Faq::orderBy('id')->get()->map(fn (Faq $f) => [
            'id' => (string) $f->id,
            'question' => $f->question,
            'answer' => $f->answer,
        ]);

        return response()->json(['data' => $items]);
    }

    /** GET /api/v1/about */
    public function about(): JsonResponse
    {
        $about = AboutContent::first();

        return response()->json(['data' => $about ? [
            'title' => $about->title,
            'opening' => $about->opening,
            'goal' => $about->goal,
            'features' => $about->features,
            'email' => $about->email,
            'image' => $about->image ?? '',
        ] : null]);
    }
}
