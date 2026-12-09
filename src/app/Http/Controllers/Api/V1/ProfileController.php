<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\UserResource;
use Carbon\Carbon;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Validation\ValidationException;

class ProfileController extends Controller
{
    /** PUT /api/v1/profile — Edit Profil (nama, tanggal lahir, jenis kelamin) */
    public function update(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['sometimes', 'required', 'string', 'max:100'],
            'age' => ['sometimes', 'nullable', 'integer', 'between:1,120'],
            'birth_date' => [
                'sometimes',
                'required',
                'date_format:Y-m-d',
                'before_or_equal:today',
            ],
            'gender' => ['sometimes', 'nullable', 'in:L,P'],
        ], [
            'birth_date.required' => 'Tanggal lahir wajib diisi.',
            'birth_date.date_format' => 'Format tanggal lahir tidak valid.',
            'birth_date.before_or_equal' => 'Tanggal lahir tidak boleh melebihi hari ini.',
        ]);

        $user = $request->user();

        if (isset($data['name'])) {
            $data['name'] = trim($data['name']);
        }

        // Menghitung umur otomatis berdasarkan tanggal lahir.
        if (isset($data['birth_date'])) {
            $birthDate = Carbon::parse($data['birth_date']);
            $age = (int) $birthDate->age;

            // Memastikan umur pengguna berada dalam rentang yang valid.
            if ($age < 1 || $age > 120) {
                throw ValidationException::withMessages([
                    'birth_date' => [
                        'Umur pengguna harus antara 1 sampai 120 tahun.',
                    ],
                ]);
            }

            $data['age'] = $age;
        } elseif ($user->birth_date !== null) {
            // Menggunakan tanggal lahir yang sudah tersimpan.
            $data['age'] = (int) $user->birth_date->age;
        }

        $user->update($data);

        return response()->json([
            'message' => 'Profil diperbarui.',
            'user' => (new UserResource($user->fresh()))->resolve(),
        ]);
    }

    /**
     * POST /api/v1/profile/photo — ganti foto profil (multipart, field "photo").
     * Setiap unggahan memakai nama file baru, jadi foto bisa diganti berkali-kali
     * dan aplikasi tidak menampilkan foto lama dari cache.
     */
    public function uploadPhoto(Request $request): JsonResponse
    {
        $request->validate([
            'photo' => ['required', 'file', 'image', 'mimes:jpg,jpeg,png,webp', 'max:3072'],
        ], [
            'photo.required' => 'Pilih foto terlebih dahulu.',
            'photo.image' => 'File harus berupa gambar.',
            'photo.mimes' => 'Format foto harus JPG, PNG, atau WEBP.',
            'photo.max' => 'Ukuran foto maksimal 3 MB.',
        ]);

        $user = $request->user();
        $old = $user->profile_photo;

        $path = $request->file('photo')->store('profile-photos', 'public');
        $user->update(['profile_photo' => $path]);

        $this->deleteStored($old);

        return response()->json([
            'message' => 'Foto profil diperbarui.',
            'user' => (new UserResource($user->fresh()))->resolve(),
        ]);
    }

    /** DELETE /api/v1/profile/photo — kembali ke foto bawaan */
    public function deletePhoto(Request $request): JsonResponse
    {
        $user = $request->user();
        $old = $user->profile_photo;

        $user->update(['profile_photo' => null]);
        $this->deleteStored($old);

        return response()->json([
            'message' => 'Foto profil dihapus.',
            'user' => (new UserResource($user->fresh()))->resolve(),
        ]);
    }

    /** Hapus berkas lama hanya bila berada di penyimpanan kita (bukan tautan/asset). */
    private function deleteStored(?string $path): void
    {
        if (! $path || str_starts_with($path, 'http') || str_starts_with($path, 'assets/')) {
            return;
        }

        Storage::disk('public')->delete($path);
    }
}
