<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\NotificationResource;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class NotificationController extends Controller
{
    /** GET /api/v1/notifications — hanya milik pengguna yang login (pengguna baru = kosong) */
    public function index(Request $request): JsonResponse
    {
        $items = $request->user()->userNotifications()->orderByDesc('id')->get();

        return response()->json([
            'data' => NotificationResource::collection($items)->resolve($request),
            'unreadCount' => $items->where('is_read', false)->count(),
        ]);
    }

    /** PATCH /api/v1/notifications/{id}/read */
    public function markRead(Request $request, int $id): JsonResponse
    {
        $item = $request->user()->userNotifications()->findOrFail($id);
        $item->update(['is_read' => true, 'read_at' => now()]);

        return response()->json(['data' => (new NotificationResource($item))->resolve($request)]);
    }

    /** POST /api/v1/notifications/read-all */
    public function markAllRead(Request $request): JsonResponse
    {
        $request->user()->userNotifications()->where('is_read', false)
            ->update(['is_read' => true, 'read_at' => now()]);

        return response()->json(['message' => 'Semua notifikasi ditandai sudah dibaca.']);
    }

    /** DELETE /api/v1/notifications/{id} — hapus satu notifikasi milik sendiri */
    public function destroy(Request $request, int $id): JsonResponse
    {
        $request->user()->userNotifications()->findOrFail($id)->delete();

        return response()->json(['message' => 'Notifikasi dihapus.']);
    }

    /** DELETE /api/v1/notifications — hapus semua notifikasi milik sendiri */
    public function clear(Request $request): JsonResponse
    {
        $request->user()->userNotifications()->delete();

        return response()->json(['message' => 'Semua notifikasi dihapus.']);
    }
}
