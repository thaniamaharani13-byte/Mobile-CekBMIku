<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\FeedbackResource;
use App\Models\Feedback;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class FeedbackAdminController extends Controller
{
    /** GET /api/v1/admin/feedback */
    public function index(Request $request): JsonResponse
    {
        $items = Feedback::orderByDesc('id')->get();

        return response()->json(['data' => FeedbackResource::collection($items)->resolve($request)]);
    }
}
