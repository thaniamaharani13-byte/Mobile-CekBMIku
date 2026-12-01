import '../models/models.dart';

const aboutTitle = 'Tentang CekBMIKu';
const aboutOpening =
    'CekBMIKu membantu pengguna mengetahui indeks massa tubuh dengan cepat dan memahami kondisi berat badan melalui informasi yang sederhana.';
const aboutGoal =
    'Membantu pengguna memantau kondisi berat badan, menyimpan riwayat pengecekan, serta memperoleh edukasi dasar mengenai pola hidup sehat.';
const aboutFeatures =
    'Kalkulator BMI, estimasi berat ideal, riwayat hasil, rekomendasi makanan dan vitamin, artikel kesehatan, FAQ, profil, serta masukan pengguna.';

const defaultFaqs = <FaqItem>[
  FaqItem(
    id: 'faq1',
    question: 'Apa itu BMI?',
    answer: 'BMI atau Body Mass Index adalah perbandingan berat badan dan tinggi badan yang digunakan sebagai indikator umum status berat badan orang dewasa.',
  ),
  FaqItem(
    id: 'faq2',
    question: 'Bagaimana cara menghitung BMI?',
    answer: 'BMI dihitung dengan rumus berat badan dalam kilogram dibagi kuadrat tinggi badan dalam meter.',
  ),
  FaqItem(
    id: 'faq3',
    question: 'Apakah BMI merupakan diagnosis kesehatan?',
    answer: 'Tidak. BMI merupakan indikator skrining umum dan bukan pengganti pemeriksaan atau diagnosis dari tenaga kesehatan.',
  ),
  FaqItem(
    id: 'faq4',
    question: 'Mengapa hasil BMI perlu disimpan?',
    answer: 'Riwayat membantu pengguna melihat perubahan BMI dari waktu ke waktu sehingga perkembangan dapat dipantau dengan lebih mudah.',
  ),
];

const defaultArticles = <ArticleItem>[
  ArticleItem(
    id: 'a1',
    title: 'Cara Sehat Menaikkan Berat Badan',
    description: 'Fokus pada asupan bergizi padat energi, protein cukup, pola makan teratur, tidur yang baik, dan latihan kekuatan secara bertahap.',
    image: 'assets/images/articles/kurus1.jpg',
    category: 'Kurus',
  ),
  ArticleItem(
    id: 'a2',
    title: 'Menjaga Berat Badan Tetap Ideal',
    description: 'Pertahankan pola makan seimbang, aktivitas fisik rutin, cukup tidur, hidrasi, serta pemantauan berat badan secara berkala.',
    image: 'assets/images/articles/normal1.jpg',
    category: 'Normal',
  ),
  ArticleItem(
    id: 'a3',
    title: 'Langkah Awal Mengelola Berat Badan Berlebih',
    description: 'Mulai dari perubahan kecil yang konsisten seperti mengatur porsi, memperbanyak sayur, memilih sumber protein, dan bergerak lebih aktif.',
    image: 'assets/images/articles/kelebihan1.png',
    category: 'Kelebihan Berat Badan',
  ),
  ArticleItem(
    id: 'a4',
    title: 'Mengenal Risiko Obesitas dan Pencegahannya',
    description: 'Obesitas berkaitan dengan berbagai risiko kesehatan. Pendekatan yang aman meliputi pola makan seimbang, aktivitas fisik, dan konsultasi profesional bila diperlukan.',
    image: 'assets/images/articles/obesitas1.jpg',
    category: 'Obesitas',
  ),
  ArticleItem(
    id: 'a5',
    title: 'Pentingnya Aktivitas Fisik untuk Kesehatan',
    description: 'Aktivitas fisik membantu menjaga kebugaran, komposisi tubuh, kualitas tidur, dan kesehatan secara keseluruhan.',
    image: 'assets/images/articles/normal2.jpg',
    category: 'Normal',
  ),
];

String foodSuggestion(String category) {
  switch (category) {
    case 'Kurus':
      return 'Tambahkan sumber protein, karbohidrat kompleks, lemak sehat, susu atau olahannya, serta camilan bergizi agar asupan energi meningkat secara bertahap.';
    case 'Normal':
      return 'Pertahankan pola makan seimbang berisi sayur, buah, protein, karbohidrat kompleks, dan lemak sehat dengan porsi yang sesuai kebutuhan.';
    case 'Kelebihan Berat Badan':
      return 'Utamakan sayur, buah utuh, protein tanpa lemak, biji-bijian utuh, serta kurangi makanan tinggi gula dan lemak jenuh.';
    case 'Obesitas':
      return 'Pilih makanan tinggi serat dan protein, atur porsi, batasi minuman manis dan makanan ultra-proses. Pertimbangkan konsultasi ahli gizi untuk rencana yang sesuai.';
    default:
      return 'Jaga pola makan seimbang dan cukup cairan.';
  }
}

String vitaminSuggestion(String category) {
  switch (category) {
    case 'Kurus':
      return 'Penuhi vitamin dan mineral dari makanan beragam. Suplemen sebaiknya digunakan bila memang diperlukan dan sesuai saran tenaga kesehatan.';
    case 'Normal':
      return 'Pertahankan asupan vitamin dari buah dan sayur beragam. Cukup tidur dan aktivitas fisik juga penting untuk menjaga kebugaran.';
    case 'Kelebihan Berat Badan':
      return 'Utamakan mikronutrien dari makanan utuh. Hindari mengandalkan suplemen penurun berat badan tanpa rekomendasi tenaga kesehatan.';
    case 'Obesitas':
      return 'Pastikan asupan vitamin dan mineral tetap cukup selama pengaturan kalori. Konsultasikan suplemen tertentu dengan tenaga kesehatan.';
    default:
      return 'Penuhi kebutuhan vitamin dari makanan yang bervariasi.';
  }
}


// Materi rekomendasi berikut mengikuti dokumen yang disertakan pengguna:
// "SARAN MAKANAN DAN VITAMIN HASIL CEK BMI.docx".
// Produk suplemen dan obat resep yang disebut dalam dokumen tidak dijadikan
// rekomendasi otomatis karena BMI saja tidak menentukan kebutuhannya.
typedef BmiRecommendation = ({String title, String description});

List<BmiRecommendation> bmiFoodRecommendations(String category) {
  switch (category) {
    case 'Kurus':
      return const [
        (title: 'Sumber karbohidrat', description: 'Nasi, kentang, ubi, roti gandum, dan oatmeal untuk membantu memenuhi kebutuhan energi.'),
        (title: 'Makanan tinggi protein', description: 'Telur, ikan, ayam tanpa kulit, daging, tahu, tempe, dan kacang-kacangan untuk pembentukan otot.'),
        (title: 'Sumber lemak sehat', description: 'Alpukat, kacang almond, selai kacang, dan minyak zaitun sebagai tambahan kalori sehat.'),
        (title: 'Buah dan sayuran', description: 'Pisang, mangga, alpukat, wortel, bayam, dan brokoli untuk vitamin dan mineral.'),
        (title: 'Camilan bergizi', description: 'Yoghurt, susu, keju, kacang-kacangan, dan smoothies buah sebagai tambahan energi.'),
        (title: 'Minuman bernutrisi', description: 'Susu, jus buah tanpa tambahan gula, atau smoothies dengan campuran yoghurt.'),
      ];
    case 'Normal':
      return const [
        (title: 'Sumber karbohidrat', description: 'Nasi, kentang, ubi, roti gandum, dan oatmeal untuk memenuhi kebutuhan energi.'),
        (title: 'Makanan tinggi protein', description: 'Telur, ikan, ayam tanpa kulit, daging, tahu, tempe, dan kacang-kacangan untuk menjaga jaringan otot.'),
        (title: 'Sumber lemak sehat', description: 'Alpukat, almond, kenari, biji-bijian, dan minyak zaitun.'),
        (title: 'Buah dan sayuran', description: 'Pisang, apel, jeruk, pepaya, wortel, bayam, dan brokoli sebagai sumber vitamin, mineral, serta serat.'),
        (title: 'Camilan bergizi', description: 'Yoghurt, susu, keju, kacang-kacangan, atau buah potong.'),
        (title: 'Minuman bernutrisi', description: 'Air putih, susu, jus buah tanpa tambahan gula, atau smoothies buah.'),
      ];
    case 'Kelebihan Berat Badan':
      return const [
        (title: 'Sup sayuran', description: 'Wortel, brokoli, bayam, kentang, dan dada ayam.'),
        (title: 'Sumber protein', description: 'Telur, ikan, dada ayam, tahu, tempe, dan kacang-kacangan untuk menjaga massa otot.'),
        (title: 'Karbohidrat kompleks', description: 'Nasi merah, quinoa, kentang, dan roti gandum yang membantu memberi rasa kenyang lebih lama.'),
        (title: 'Salad sayuran', description: 'Selada, tomat, mentimun, wortel, serta dada ayam dengan sedikit minyak zaitun.'),
        (title: 'Buah-buahan', description: 'Apel, pepaya, jeruk, pir, dan buah beri sebagai sumber vitamin dan serat.'),
        (title: 'Olahan bergizi dengan porsi terkontrol', description: 'Spaghetti gandum dengan saus tomat, brokoli, bayam, dan tambahan ayam atau tahu.'),
      ];
    case 'Obesitas':
      return const [
        (title: 'Makanan tinggi protein', description: 'Telur, ikan, ayam tanpa kulit, tahu, tempe, dan yoghurt rendah gula untuk membantu rasa kenyang.'),
        (title: 'Karbohidrat kompleks', description: 'Nasi merah, kentang, jagung, oatmeal, dan roti gandum.'),
        (title: 'Sayuran tinggi serat', description: 'Brokoli, bayam, wortel, dan buncis untuk membantu pencernaan serta rasa kenyang.'),
        (title: 'Buah-buahan', description: 'Apel, pepaya, jambu biji, dan jeruk sebagai sumber vitamin, mineral, serta serat.'),
        (title: 'Protein nabati', description: 'Kacang-kacangan, tahu, dan tempe.'),
        (title: 'Pilihan rendah lemak dan gula', description: 'Ikan kukus, ayam rebus, sayuran kukus, dan makanan yang diolah dengan sedikit minyak.'),
      ];
    default:
      return const [(title: 'Makan seimbang', description: 'Pilih makanan beragam sesuai kebutuhan tubuh.')];
  }
}

List<BmiRecommendation> bmiVitaminRecommendations(String category) {
  switch (category) {
    case 'Kurus':
      return const [
        (title: 'Vitamin B kompleks', description: 'Mendukung metabolisme energi dan pemanfaatan makanan menjadi energi.'),
        (title: 'Vitamin A', description: 'Mendukung sistem kekebalan tubuh dan kesehatan jaringan.'),
        (title: 'Vitamin D', description: 'Membantu penyerapan kalsium dan menjaga kesehatan tulang.'),
        (title: 'Vitamin C', description: 'Antioksidan yang mendukung daya tahan tubuh dan penyerapan zat besi.'),
        (title: 'Vitamin B1, B2, B6, dan B12', description: 'Berperan dalam metabolisme zat gizi dan menjaga fungsi tubuh.'),
        (title: 'L-Lysine', description: 'Asam amino esensial yang berperan dalam pertumbuhan dan pemanfaatan protein.'),
      ];
    case 'Normal':
      return const [
        (title: 'Serat (fiber)', description: 'Membantu pencernaan dan menjaga kesehatan usus.'),
        (title: 'Vitamin B kompleks', description: 'Mendukung metabolisme energi dan fungsi tubuh.'),
        (title: 'Vitamin C', description: 'Antioksidan yang membantu menjaga daya tahan tubuh.'),
        (title: 'Vitamin D', description: 'Membantu penyerapan kalsium dan menjaga kesehatan tulang.'),
        (title: 'Vitamin E', description: 'Antioksidan yang membantu melindungi sel tubuh.'),
        (title: 'Probiotik', description: 'Membantu menjaga keseimbangan bakteri baik di saluran pencernaan.'),
      ];
    case 'Kelebihan Berat Badan':
      return const [
        (title: 'Vitamin B kompleks', description: 'Mendukung metabolisme energi. Sumber: daging, telur, ayam, susu, kacang-kacangan, dan sayuran hijau.'),
        (title: 'Vitamin D', description: 'Mendukung kesehatan otot dan tulang. Sumber: ikan berlemak, kuning telur, hati sapi, keju, serta susu yang diperkaya.'),
        (title: 'Vitamin C', description: 'Antioksidan dan membantu penyerapan zat besi. Sumber: jeruk, stroberi, paprika, bayam, tomat, dan brokoli.'),
        (title: 'Magnesium', description: 'Mendukung fungsi otot dan metabolisme. Sumber: bayam, brokoli, kacang-kacangan, biji-bijian, susu, dan ikan.'),
        (title: 'Zinc (seng)', description: 'Mendukung daya tahan tubuh dan fungsi enzim. Sumber: daging sapi, ayam, udang, kepiting, biji labu, kacang tanah, dan lentil.'),
      ];
    case 'Obesitas':
      return const [
        (title: 'Kalsium', description: 'Mendukung kesehatan tulang dan gigi. Sumber: susu rendah lemak, yoghurt, keju rendah lemak, dan sayuran hijau.'),
        (title: 'Vitamin D', description: 'Mendukung kesehatan tulang. Sumber: ikan berlemak, kuning telur, hati sapi, keju, dan susu yang diperkaya.'),
        (title: 'Protein', description: 'Membantu menjaga massa otot dan rasa kenyang. Sumber: telur, ikan, ayam tanpa kulit, daging tanpa lemak, tahu, tempe, serta kacang-kacangan.'),
        (title: 'Omega-3', description: 'Lemak penting yang dapat diperoleh dari ikan salmon, sarden, tuna, dan minyak ikan.'),
        (title: 'Polifenol', description: 'Senyawa antioksidan. Sumber: teh hijau, buah beri, apel, anggur, dan sayuran berwarna.'),
      ];
    default:
      return const [(title: 'Vitamin dan mineral', description: 'Utamakan makanan beragam untuk memenuhi kebutuhan gizi.')];
  }
}

String categorySubtitle(String category) {
  switch (category) {
    case 'Kurus':
      return 'Berat kurang dari normal';
    case 'Normal':
      return 'Berat badan dalam kisaran sehat';
    case 'Kelebihan Berat Badan':
      return 'Sedikit di atas normal';
    case 'Obesitas':
      return 'Berat terlalu berlebih';
    default:
      return '-';
  }
}

const defaultAbout = AboutContent(
  title: aboutTitle,
  opening: aboutOpening,
  goal: aboutGoal,
  features: aboutFeatures,
  email: 'cekbmiku@gmail.com',
);
