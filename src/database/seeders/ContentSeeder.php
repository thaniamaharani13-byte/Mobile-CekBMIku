<?php

namespace Database\Seeders;

use App\Models\AboutContent;
use App\Models\Faq;
use Illuminate\Database\Seeder;

/**
 * Isi awal FAQ dan "Tentang CekBMIKu", sama dengan lib/data/app_content.dart di Flutter.
 * Artikel, kategori, dan akun admin sudah ada di database tim, jadi tidak di-seed.
 */
class ContentSeeder extends Seeder
{
    public function run(): void
    {
        if (Faq::count() === 0) {
            Faq::insert([
                ['question' => 'Apa itu BMI?', 'answer' => 'BMI atau Body Mass Index adalah perbandingan berat badan dan tinggi badan yang digunakan sebagai indikator umum status berat badan orang dewasa.', 'created_at' => now(), 'updated_at' => now()],
                ['question' => 'Bagaimana cara menghitung BMI?', 'answer' => 'BMI dihitung dengan rumus berat badan dalam kilogram dibagi kuadrat tinggi badan dalam meter.', 'created_at' => now(), 'updated_at' => now()],
                ['question' => 'Apakah BMI merupakan diagnosis kesehatan?', 'answer' => 'Tidak. BMI merupakan indikator skrining umum dan bukan pengganti pemeriksaan atau diagnosis dari tenaga kesehatan.', 'created_at' => now(), 'updated_at' => now()],
                ['question' => 'Mengapa hasil BMI perlu disimpan?', 'answer' => 'Riwayat membantu pengguna melihat perubahan BMI dari waktu ke waktu sehingga perkembangan dapat dipantau dengan lebih mudah.', 'created_at' => now(), 'updated_at' => now()],
            ]);
        }

        if (AboutContent::count() === 0) {
            AboutContent::create([
                'title' => 'Tentang CekBMIKu',
                'opening' => 'CekBMIKu membantu pengguna mengetahui indeks massa tubuh dengan cepat dan memahami kondisi berat badan melalui informasi yang sederhana.',
                'goal' => 'Membantu pengguna memantau kondisi berat badan, menyimpan riwayat pengecekan, serta memperoleh edukasi dasar mengenai pola hidup sehat.',
                'features' => 'Kalkulator BMI, estimasi berat ideal, riwayat hasil, rekomendasi makanan dan vitamin, artikel kesehatan, FAQ, profil, serta masukan pengguna.',
                'email' => 'cekbmiku@gmail.com',
                'image' => 'assets/images/banner_tentang_kami.jpg',
            ]);
        }
    }
}
