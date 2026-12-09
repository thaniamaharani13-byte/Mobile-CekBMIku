<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class DeviceTokenController extends Controller
{
    /**
     * POST /api/v1/device-tokens — daftarkan token FCM perangkat untuk akun yang login.
     * Token yang sama otomatis dipindah ke akun terbaru (mis. ganti akun di HP yang sama).
     */
    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'token' => ['required', 'string', 'max:255'],
            'platform' => ['nullable', 'string', 'max:20'],
        ]);

        $now = now();
        DB::table('device_tokens')->updateOrInsert(
            ['token' => $data['token']],
            [
                'user_id' => $request->user()->id,
                'platform' => $data['platform'] ?? 'android',
                'updated_at' => $now,
                'created_at' => $now,
            ],
        );

        return response()->json(['message' => 'Token perangkat tersimpan.']);
    }

    /**
     * POST /api/v1/device-tokens/revoke — lepas token saat pengguna keluar akun.
     * Tanpa login (token sesi sudah dihapus saat logout); yang dihapus hanya token
     * perangkat itu sendiri, sehingga aman.
     */
    public function revoke(Request $request): JsonResponse
    {
        $data = $request->validate([
            'token' => ['required', 'string', 'max:255'],
        ]);

        DB::table('device_tokens')->where('token', $data['token'])->delete();

        return response()->json(['message' => 'Token perangkat dilepas.']);
    }
}
