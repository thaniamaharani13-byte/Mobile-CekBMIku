<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\BmiResultResource;
use App\Models\BmiResult;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class BmiAdminController extends Controller
{
    /** GET /api/v1/admin/bmi — seluruh riwayat BMI semua pengguna (untuk statistik admin) */
    public function index(Request $request): JsonResponse
    {
        $items = BmiResult::with(['category', 'user'])
            ->orderByDesc('checked_at')
            ->orderByDesc('id')
            ->get();

        return response()->json([
            'data' => BmiResultResource::collection($items)->resolve($request),
        ]);
    }
}
