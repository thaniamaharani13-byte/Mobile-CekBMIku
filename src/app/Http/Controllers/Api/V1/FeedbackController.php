<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\FeedbackResource;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class FeedbackController extends Controller
{
    /** POST /api/v1/feedback */
    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'message' => ['required', 'string', 'max:2000'],
        ]);

        $user = $request->user();
        $item = $user->feedbacks()->create([
            'user_name' => $user->name,
            'user_email' => $user->email,
            'message' => trim($data['message']),
        ]);

        return response()->json([
            'message' => 'Terima kasih atas masukanmu.',
            'data' => (new FeedbackResource($item))->resolve($request),
        ], 201);
    }
}
