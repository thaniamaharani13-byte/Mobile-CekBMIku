<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\GoalResource;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

class GoalController extends Controller
{
    private function current(User $user)
    {
        return $user->bmiTargets()->latest('id')->first();
    }

    /** GET /api/v1/goal — null bila belum ada target */
    public function show(Request $request): JsonResponse
    {
        $goal = $this->current($request->user());

        return response()->json([
            'data' => $goal ? (new GoalResource($goal))->resolve($request) : null,
        ]);
    }

    /** PUT /api/v1/goal — Body sama dengan BmiGoal.toJson di Flutter */
    public function update(Request $request): JsonResponse
    {
        $data = $request->validate([
            'kind' => ['required', 'in:weight,bmi'],
            'value' => ['required', 'numeric', 'gt:0', 'max:9999'],
            'startDate' => ['nullable', 'date'],
            'deadline' => ['required', 'date'],
            'baselineValue' => ['nullable', 'numeric', 'max:9999'],
            'heightAtCreation' => ['nullable', 'numeric', 'between:50,250'],
        ]);

        $start = isset($data['startDate']) ? Carbon::parse($data['startDate'])->startOfDay() : now()->startOfDay();
        $deadline = Carbon::parse($data['deadline'])->startOfDay();
        if ($deadline->lt($start)) {
            throw ValidationException::withMessages([
                'deadline' => ['Tenggat harus sama atau setelah tanggal mulai.'],
            ]);
        }

        $user = $request->user();
        $values = [
            'target_type' => $data['kind'],
            'target_value' => $data['value'],
            'start_date' => $start->toDateString(),
            'target_date' => $deadline->toDateString(),
            'baseline_value' => $data['baselineValue'] ?? null,
            'height_at_creation_cm' => $data['heightAtCreation'] ?? null,
            'status' => 'aktif',
            // status notifikasi dihitung ulang untuk target yang baru
            'progress_status' => null,
            'last_notified_status' => null,
            'target_achieved_notified_at' => null,
        ];

        // Menyimpan target = membuat target baru (created_at = sekarang), seperti di aplikasi:
        // progres dihitung dari pemeriksaan setelah target dibuat.
        $user->bmiTargets()->delete();
        $goal = $user->bmiTargets()->create($values);

        return response()->json([
            'message' => 'Target disimpan.',
            'data' => (new GoalResource($goal->fresh()))->resolve($request),
        ]);
    }

    /** DELETE /api/v1/goal */
    public function destroy(Request $request): JsonResponse
    {
        $request->user()->bmiTargets()->delete();

        return response()->json(['message' => 'Target dihapus.']);
    }
}
