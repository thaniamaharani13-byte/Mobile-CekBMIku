<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\Reminder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ReminderController extends Controller
{
    /** Bentuk sama dengan ReminderSettings di Flutter: enabled, hour, minute, weekday. */
    private function format(?Reminder $r): array
    {
        if (! $r) {
            return ['enabled' => false, 'hour' => 8, 'minute' => 0, 'weekday' => null];
        }
        [$h, $m] = array_map('intval', explode(':', substr((string) $r->reminder_time, 0, 5)));

        return [
            'enabled' => (bool) $r->is_enabled,
            'hour' => $h,
            'minute' => $m,
            'weekday' => $r->reminder_day === null ? null : (int) $r->reminder_day,
        ];
    }

    /** GET /api/v1/reminder */
    public function show(Request $request): JsonResponse
    {
        $r = $request->user()->reminders()->latest('id')->first();

        return response()->json(['data' => $this->format($r)]);
    }

    /** PUT /api/v1/reminder */
    public function update(Request $request): JsonResponse
    {
        $data = $request->validate([
            'enabled' => ['required', 'boolean'],
            'hour' => ['required', 'integer', 'between:0,23'],
            'minute' => ['required', 'integer', 'between:0,59'],
            'weekday' => ['nullable', 'integer', 'between:1,7'],
        ]);

        $weekday = $data['weekday'] ?? null;
        $values = [
            'reminder_day' => $weekday,
            'reminder_time' => sprintf('%02d:%02d:00', $data['hour'], $data['minute']),
            'frequency' => $weekday === null ? 'daily' : 'weekly',
            'interval_days' => $weekday === null ? 1 : 7,
            'is_enabled' => $data['enabled'],
        ];

        $user = $request->user();
        $r = $user->reminders()->latest('id')->first();
        $r = $r ? tap($r)->update($values) : $user->reminders()->create($values);

        return response()->json(['message' => 'Pengingat disimpan.', 'data' => $this->format($r->fresh())]);
    }
}
