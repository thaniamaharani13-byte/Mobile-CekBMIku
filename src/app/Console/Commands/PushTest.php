<?php

namespace App\Console\Commands;

use App\Services\PushNotificationService;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;

/**
 * Uji kirim push ke satu akun, tanpa perlu membuat artikel:
 *   docker compose exec app php artisan cekbmiku:push-test email@contoh.com
 */
class PushTest extends Command
{
    protected $signature = 'cekbmiku:push-test {email : Email akun pengguna yang sudah login di HP}';

    protected $description = 'Kirim push notification percobaan ke perangkat milik satu akun';

    public function handle(PushNotificationService $push): int
    {
        if (! $push->enabled()) {
            $this->error('Firebase belum siap: paket kreait/laravel-firebase belum terpasang atau FIREBASE_CREDENTIALS belum diisi / berkasnya tidak ditemukan.');

            return self::FAILURE;
        }

        $user = DB::table('users')->where('email', $this->argument('email'))->first();
        if (! $user) {
            $this->error('Akun dengan email itu tidak ditemukan.');

            return self::FAILURE;
        }

        $count = DB::table('device_tokens')->where('user_id', $user->id)->count();
        if ($count === 0) {
            $this->error('Akun ini belum punya token perangkat. Masuk dulu di aplikasi (izinkan notifikasi), lalu coba lagi.');

            return self::FAILURE;
        }

        $sent = $push->sendToUsers([$user->id], 'Uji Notifikasi CekBMIKu', 'Kalau pesan ini muncul, push notification sudah berfungsi.', [
            'type' => 'test',
        ]);

        $sent > 0
            ? $this->info("Terkirim ke {$sent} perangkat.")
            : $this->warn('Tidak ada yang terkirim. Lihat storage/logs/laravel.log untuk alasannya.');

        return $sent > 0 ? self::SUCCESS : self::FAILURE;
    }
}
