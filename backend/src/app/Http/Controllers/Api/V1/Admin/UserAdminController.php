<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\JsonResponse;

class UserAdminController extends Controller
{
    /** GET /api/v1/admin/users — daftar pengguna aplikasi (bukan admin) */
    public function index(): JsonResponse
    {
        $users = User::where('role', 'user')->withCount('bmiResults')->orderBy('id')->get()
            ->map(fn (User $u) => [
                'id' => $u->id,
                'name' => $u->name,
                'email' => $u->email,
                'age' => $u->age,
                'gender' => $u->gender,
                'bmiCount' => $u->bmi_results_count,
                'createdAt' => $u->created_at?->toIso8601String(),
            ]);

        return response()->json(['data' => $users]);
    }

    /** DELETE /api/v1/admin/users/{id} — hanya akun pengguna, bukan admin */
    public function destroy(int $id): JsonResponse
    {
        $user = User::where('role', 'user')->findOrFail($id);
        $user->tokens()->delete();
        $user->delete();

        return response()->json(['message' => 'Pengguna dihapus.']);
    }
}
