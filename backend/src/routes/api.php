<?php

use App\Http\Controllers\Api\V1\Admin\AboutAdminController;
use App\Http\Controllers\Api\V1\Admin\ArticleAdminController;
use App\Http\Controllers\Api\V1\Admin\BmiAdminController;
use App\Http\Controllers\Api\V1\Admin\FaqAdminController;
use App\Http\Controllers\Api\V1\Admin\FeedbackAdminController;
use App\Http\Controllers\Api\V1\Admin\UserAdminController;
use App\Http\Controllers\Api\V1\ArticleController;
use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\BmiController;
use App\Http\Controllers\Api\V1\ContentController;
use App\Http\Controllers\Api\V1\DeviceTokenController;
use App\Http\Controllers\Api\V1\FavoriteController;
use App\Http\Controllers\Api\V1\FeedbackController;
use App\Http\Controllers\Api\V1\GoalController;
use App\Http\Controllers\Api\V1\NotificationController;
use App\Http\Controllers\Api\V1\ProfileController;
use App\Http\Controllers\Api\V1\RecommendationController;
use App\Http\Controllers\Api\V1\ReminderController;
use App\Http\Middleware\EnsureUserIsAdmin;
use App\Http\Middleware\ForceJsonResponse;
use Illuminate\Support\Facades\Route;

// Laravel otomatis menambah awalan /api, jadi alamat akhirnya /api/v1/...
Route::prefix('v1')->middleware(ForceJsonResponse::class)->group(function () {

    Route::get('/ping', fn () => response()->json([
        'status' => 'ok',
        'app' => 'CekBMIKu API',
        'version' => 'v1',
    ]));

    // ---- Autentikasi ----
    Route::prefix('auth')->group(function () {
        Route::post('/register', [AuthController::class, 'register'])->middleware('throttle:10,1');
        Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:10,1');

        Route::middleware('auth:sanctum')->group(function () {
            Route::post('/logout', [AuthController::class, 'logout']);
            Route::get('/me', [AuthController::class, 'me']);
        });
    });

    // Lepas token push saat keluar akun (sesi sudah dihapus, jadi tanpa login).
    Route::post('/device-tokens/revoke', [DeviceTokenController::class, 'revoke'])->middleware('throttle:30,1');

    // ---- Konten publik (tanpa login) ----
    Route::get('/articles', [ArticleController::class, 'index']);
    Route::get('/articles/{id}', [ArticleController::class, 'show'])->whereNumber('id');
    Route::get('/faqs', [ContentController::class, 'faqs']);
    Route::get('/about', [ContentController::class, 'about']);
    Route::get('/recommendations', [RecommendationController::class, 'index']);

    // ---- Butuh login ----
    Route::middleware('auth:sanctum')->group(function () {
        Route::put('/profile', [ProfileController::class, 'update']);
        Route::post('/profile/photo', [ProfileController::class, 'uploadPhoto']);
        Route::delete('/profile/photo', [ProfileController::class, 'deletePhoto']);

        Route::get('/bmi', [BmiController::class, 'index']);
        Route::post('/bmi', [BmiController::class, 'store']);
        Route::get('/bmi/{id}', [BmiController::class, 'show'])->whereNumber('id');
        Route::delete('/bmi/{id}', [BmiController::class, 'destroy'])->whereNumber('id');

        Route::get('/goal', [GoalController::class, 'show']);
        Route::put('/goal', [GoalController::class, 'update']);
        Route::delete('/goal', [GoalController::class, 'destroy']);

        Route::get('/favorites', [FavoriteController::class, 'index']);
        Route::put('/favorites/{articleId}', [FavoriteController::class, 'update'])->whereNumber('articleId');

        Route::post('/feedback', [FeedbackController::class, 'store']);

        Route::get('/notifications', [NotificationController::class, 'index']);
        Route::post('/notifications/read-all', [NotificationController::class, 'markAllRead']);
        Route::patch('/notifications/{id}/read', [NotificationController::class, 'markRead'])->whereNumber('id');
        Route::delete('/notifications/{id}', [NotificationController::class, 'destroy'])->whereNumber('id');
        Route::delete('/notifications', [NotificationController::class, 'clear']);

        Route::post('/device-tokens', [DeviceTokenController::class, 'store']);

        Route::get('/reminder', [ReminderController::class, 'show']);
        Route::put('/reminder', [ReminderController::class, 'update']);

        // ---- Khusus admin ----
        Route::prefix('admin')->middleware(EnsureUserIsAdmin::class)->group(function () {
            Route::get('/articles', [ArticleAdminController::class, 'index']);
            Route::post('/articles', [ArticleAdminController::class, 'store']);
            Route::put('/articles/{id}', [ArticleAdminController::class, 'update'])->whereNumber('id');
            Route::delete('/articles/{id}', [ArticleAdminController::class, 'destroy'])->whereNumber('id');

            Route::post('/faqs', [FaqAdminController::class, 'store']);
            Route::put('/faqs/{id}', [FaqAdminController::class, 'update'])->whereNumber('id');
            Route::delete('/faqs/{id}', [FaqAdminController::class, 'destroy'])->whereNumber('id');

            Route::put('/about', [AboutAdminController::class, 'update']);

            Route::get('/users', [UserAdminController::class, 'index']);
            Route::delete('/users/{id}', [UserAdminController::class, 'destroy'])->whereNumber('id');

            Route::get('/feedback', [FeedbackAdminController::class, 'index']);
            Route::get('/bmi', [BmiAdminController::class, 'index']);
        });
    });
});
