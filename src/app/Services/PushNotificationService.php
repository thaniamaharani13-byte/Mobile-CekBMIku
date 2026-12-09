<?php

namespace App\Services;

use Illuminate\Support\Facades\DB;

/**
 * Mengirim push notification lewat Firebase Cloud Messaging (FCM).
 *
 * Aman dipakai walau Firebase belum disiapkan: bila paket kreait/laravel-firebase
 * belum terpasang atau berkas kredensial belum ada, semua pengiriman dilewati
 * tanpa error (notifikasi di dalam aplikasi tetap berjalan seperti biasa).
 */
class PushNotificationService
{
    /** Sama dengan channel yang dibuat aplikasi Flutter. */
    public const CHANNEL = 'cekbmiku_new_articles';

    public function enabled(): bool
    {
        if (! class_exists(\Kreait\Laravel\Firebase\Facades\Firebase::class)) {
            return false;
        }

        $name = config('firebase.default', 'app');
        $credentials = config("firebase.projects.{$name}.credentials");

        if (is_array($credentials)) {
            return ! empty($credentials);
        }
        if (! is_string($credentials) || $credentials === '') {
            return false;
        }
        if (str_starts_with(ltrim($credentials), '{')) {
            return true;
        }

        return is_file($credentials) || is_file(base_path($credentials));
    }

    /**
     * Kirim ke semua perangkat milik $userIds.
     *
     * @param  array<int,int|string>  $userIds
     * @param  array<string,scalar|null>  $data  nilai akan dijadikan string (syarat FCM)
     * @return int jumlah push yang berhasil dikirim
     */
    public function sendToUsers(array $userIds, string $title, string $body, array $data = []): int
    {
        if ($userIds === [] || ! $this->enabled()) {
            return 0;
        }

        $tokens = DB::table('device_tokens')
            ->whereIn('user_id', $userIds)
            ->pluck('token')
            ->all();

        return $this->sendToTokens($tokens, $title, $body, $data);
    }

    /**
     * @param  array<int,string>  $tokens
     * @param  array<string,scalar|null>  $data
     */
    public function sendToTokens(array $tokens, string $title, string $body, array $data = []): int
    {
        if ($tokens === [] || ! $this->enabled()) {
            return 0;
        }

        @set_time_limit(120);

        $payload = [];
        foreach ($data as $key => $value) {
            $payload[(string) $key] = (string) ($value ?? '');
        }

        $messaging = \Kreait\Laravel\Firebase\Facades\Firebase::messaging();
        $message = \Kreait\Firebase\Messaging\CloudMessage::new()
            ->withNotification(\Kreait\Firebase\Messaging\Notification::create($title, $body))
            ->withData($payload)
            ->withAndroidConfig(\Kreait\Firebase\Messaging\AndroidConfig::fromArray([
                'priority' => 'high',
                'notification' => ['channel_id' => self::CHANNEL],
            ]));

        $sent = 0;
        foreach (array_unique($tokens) as $token) {
            try {
                $messaging->send($message->withToken($token));
                $sent++;
            } catch (\Kreait\Firebase\Exception\Messaging\NotFound $e) {
                // Aplikasi sudah dihapus / token kedaluwarsa: bersihkan dari database.
                DB::table('device_tokens')->where('token', $token)->delete();
            } catch (\Throwable $e) {
                report($e);
            }
        }

        return $sent;
    }
}
