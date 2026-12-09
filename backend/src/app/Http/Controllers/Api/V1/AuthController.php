<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\UserResource;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    /** POST /api/v1/auth/register */
    public function register(Request $request): JsonResponse
    {
        // Layar Daftar di aplikasi hanya meminta nama, email, password.
        // Tanggal lahir & jenis kelamin dilengkapi nanti lewat PUT /profile.
        // Umur dihitung otomatis berdasarkan tanggal lahir.
        $data = $request->validate([
            'name' => ['required', 'string', 'max:100'],
            'email' => ['required', 'email', 'max:150', 'unique:users,email'],
            'password' => ['required', 'string', 'min:6', 'max:255'],
            'age' => ['nullable', 'integer', 'between:1,120'],
            'gender' => ['nullable', 'in:L,P'],
        ]);

        // role selalu 'user'; admin hanya dibuat dari database/admin Blade.
        $user = User::create([
            'name' => trim($data['name']),
            'email' => strtolower(trim($data['email'])),
            'password' => $data['password'], // di-hash otomatis oleh cast 'hashed'
            'age' => $data['age'] ?? null,
            'birth_date' => null,
            'gender' => $data['gender'] ?? null,
            'role' => 'user',
        ]);

        return response()->json([
            'message' => 'Registrasi berhasil.',
            'token' => $user->createToken('mobile')->plainTextToken,
            'user' => (new UserResource($user))->resolve(),
        ], 201);
    }

    /** POST /api/v1/auth/login */
    public function login(Request $request): JsonResponse
    {
        $data = $request->validate([
            'email' => ['required', 'string'],
            'password' => ['required', 'string'],
        ]);

        $user = User::where('email', strtolower(trim($data['email'])))->first();

        if (! $user || ! Hash::check($data['password'], $user->password)) {
            return response()->json(['message' => 'Email atau kata sandi salah.'], 401);
        }

        return response()->json([
            'message' => 'Login berhasil.',
            'token' => $user->createToken('mobile')->plainTextToken,
            'user' => (new UserResource($user))->resolve(),
        ]);
    }

    /** POST /api/v1/auth/logout — mencabut token yang sedang dipakai */
    public function logout(Request $request): JsonResponse
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json(['message' => 'Logout berhasil.']);
    }

    /** GET /api/v1/auth/me */
    public function me(Request $request): JsonResponse
    {
        return response()->json([
            'user' => (new UserResource($request->user()))->resolve(),
        ]);
    }
}
