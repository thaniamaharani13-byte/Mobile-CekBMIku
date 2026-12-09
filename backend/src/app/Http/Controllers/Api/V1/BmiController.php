<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\BmiResultResource;
use App\Support\Bmi;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class BmiController extends Controller
{
    /** GET /api/v1/bmi — riwayat pengecekan, terbaru di atas */
    public function index(Request $request): JsonResponse
    {
        $items = $request->user()->bmiResults()
            ->with('category')
            ->orderByDesc('checked_at')
            ->orderByDesc('id')
            ->get();

        return response()->json([
            'data' => BmiResultResource::collection($items)->resolve($request),
        ]);
    }

    /** POST /api/v1/bmi — hitung & simpan. Body: heightCm, weightKg, gender (L|P) */
    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'heightCm' => ['required', 'numeric', 'between:50,250'],
            'weightKg' => ['required', 'numeric', 'between:10,300'],
            'gender' => ['nullable', 'in:L,P'],
        ]);

        $user = $request->user();
        $gender = $data['gender'] ?? $user->gender;
        if (! in_array($gender, ['L', 'P'], true)) {
            return response()->json(['message' => 'Silakan pilih Pria atau Wanita.'], 422);
        }

        $height = (float) $data['heightCm'];
        $weight = (float) $data['weightKg'];
        $bmi = $weight / (($height / 100) ** 2);

        $label = Bmi::category($bmi);
        $categoryId = Bmi::categoryId($label);
        if ($categoryId === null) {
            return response()->json(['message' => 'Kategori BMI belum tersedia di database.'], 422);
        }

        $result = $user->bmiResults()->create([
            'category_id' => $categoryId,
            'height_cm' => $height,
            'weight_kg' => $weight,
            'bmi_value' => round($bmi, 2),
            'gender' => $gender,
            'checked_at' => now(),
        ])->load('category');

        return response()->json([
            'message' => 'Hasil BMI disimpan.',
            'data' => (new BmiResultResource($result))->resolve($request),
        ], 201);
    }

    /** GET /api/v1/bmi/{id} */
    public function show(Request $request, int $id): JsonResponse
    {
        $result = $request->user()->bmiResults()->with('category')->findOrFail($id);

        return response()->json(['data' => (new BmiResultResource($result))->resolve($request)]);
    }

    /** DELETE /api/v1/bmi/{id} */
    public function destroy(Request $request, int $id): JsonResponse
    {
        $request->user()->bmiResults()->findOrFail($id)->delete();

        return response()->json(['message' => 'Riwayat dihapus.']);
    }
}
