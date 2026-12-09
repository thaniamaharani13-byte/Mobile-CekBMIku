<?php

namespace Database\Seeders;

use App\Models\Article;
use App\Support\Bmi;
use Illuminate\Database\Seeder;

/**
 * Artikel awal yang sama dengan defaultArticles di aplikasi Flutter.
 * Hanya dijalankan bila belum ada artikel berstatus published.
 * image_path dikosongkan: aplikasi memakai gambar bawaan sesuai kategori.
 */
class ArticleSeeder extends Seeder
{
    public function run(): void
    {
        if (Article::published()->exists()) {
            return;
        }

        $items = [
            ['Cara Sehat Menaikkan Berat Badan', 'Fokus pada asupan bergizi padat energi, protein cukup, pola makan teratur, tidur yang baik, dan latihan kekuatan secara bertahap.', 'Kurus'],
            ['Menjaga Berat Badan Tetap Ideal', 'Pertahankan pola makan seimbang, aktivitas fisik rutin, cukup tidur, hidrasi, serta pemantauan berat badan secara berkala.', 'Normal'],
            ['Langkah Awal Mengelola Berat Badan Berlebih', 'Mulai dari perubahan kecil yang konsisten seperti mengatur porsi, memperbanyak sayur, memilih sumber protein, dan bergerak lebih aktif.', 'Kelebihan Berat Badan'],
            ['Mengenal Risiko Obesitas dan Pencegahannya', 'Obesitas berkaitan dengan berbagai risiko kesehatan. Pendekatan yang aman meliputi pola makan seimbang, aktivitas fisik, dan konsultasi profesional bila diperlukan.', 'Obesitas'],
            ['Pentingnya Aktivitas Fisik untuk Kesehatan', 'Aktivitas fisik membantu menjaga kebugaran, komposisi tubuh, kualitas tidur, dan kesehatan secara keseluruhan.', 'Normal'],
        ];

        foreach ($items as [$title, $content, $label]) {
            $categoryId = Bmi::categoryId($label);
            if ($categoryId === null) {
                continue;
            }
            Article::create([
                'category_id' => $categoryId,
                'title' => $title,
                'content' => $content,
                'status' => 'published',
                'published_at' => now(),
            ]);
        }
    }
}
