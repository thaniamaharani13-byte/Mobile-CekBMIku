import 'package:equatable/equatable.dart';

class AppUser extends Equatable {
  const AppUser({
    required this.name,
    required this.email,
    required this.password,
    required int age,
    required this.gender,
    this.birthDate,
  }) : _legacyAge = age;

  final String name;
  final String email;
  final String password;
  final int _legacyAge;
  final String gender;
  final DateTime? birthDate;

  // Umur selalu dihitung ulang ketika dibaca, bukan disimpan sebagai angka tetap.
  // Data lama yang belum memiliki tanggal lahir tetap dapat dibaca.
  int get age => ageOn(DateTime.now());

  int ageOn(DateTime date) => birthDate == null
      ? _legacyAge
      : calculateAge(birthDate!, date);

  static int calculateAge(DateTime birthDate, DateTime date) {
    var years = date.year - birthDate.year;
    if (date.month < birthDate.month ||
        (date.month == birthDate.month && date.day < birthDate.day)) {
      years--;
    }
    return years < 0 ? 0 : years;
  }

  // Tanggal lahir adalah tanggal kalender, bukan waktu UTC.
  static String formatBirthDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static DateTime? parseBirthDate(Object? value) {
    if (value is! String) return null;
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})(?:$|T| )').firstMatch(value);
    if (match == null) return null;
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final date = DateTime(year, month, day);
    if (year < 1900 || date.year != year || date.month != month || date.day != day) {
      return null;
    }
    return date;
  }

  AppUser copyWith({
    String? name,
    int? age,
    String? gender,
    String? password,
    DateTime? birthDate,
  }) {
    return AppUser(
      name: name ?? this.name,
      email: email,
      password: password ?? this.password,
      age: age ?? _legacyAge,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'password': password,
        if (birthDate == null) 'age': _legacyAge,
        if (birthDate != null) 'birth_date': formatBirthDate(birthDate!),
        'gender': gender,
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        password: json['password'] as String? ?? '',
        age: (json['age'] as num?)?.toInt() ?? 0,
        gender: json['gender'] as String? ?? 'L',
        birthDate: parseBirthDate(json['birth_date'] ?? json['birthDate']),
      );

  @override
  List<Object?> get props => [name, email, password, gender, birthDate,
      if (birthDate == null) _legacyAge];
}

class BmiResult extends Equatable {
  const BmiResult({
    required this.id,
    required this.userEmail,
    required this.heightCm,
    required this.weightKg,
    required this.bmi,
    required this.idealWeight,
    required this.category,
    required this.gender,
    required this.createdAt,
  });

  final String id;
  final String userEmail;
  final double heightCm;
  final double weightKg;
  final double bmi;
  final double idealWeight;
  final String category;
  final String gender;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'userEmail': userEmail,
        'heightCm': heightCm,
        'weightKg': weightKg,
        'bmi': bmi,
        'idealWeight': idealWeight,
        'category': category,
        'gender': gender,
        'createdAt': createdAt.toIso8601String(),
      };

  factory BmiResult.fromJson(Map<String, dynamic> json) => BmiResult(
        id: json['id'] as String,
        userEmail: json['userEmail'] as String,
        heightCm: (json['heightCm'] as num).toDouble(),
        weightKg: (json['weightKg'] as num).toDouble(),
        bmi: (json['bmi'] as num).toDouble(),
        idealWeight: (json['idealWeight'] as num).toDouble(),
        category: json['category'] as String,
        gender: json['gender'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  @override
  List<Object?> get props => [
        id,
        userEmail,
        heightCm,
        weightKg,
        bmi,
        idealWeight,
        category,
        gender,
        createdAt,
      ];
}

class FeedbackItem extends Equatable {
  const FeedbackItem({
    required this.id,
    required this.userEmail,
    required this.userName,
    required this.message,
    required this.createdAt,
  });

  final String id;
  final String userEmail;
  final String userName;
  final String message;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'userEmail': userEmail,
        'userName': userName,
        'message': message,
        'createdAt': createdAt.toIso8601String(),
      };

  factory FeedbackItem.fromJson(Map<String, dynamic> json) => FeedbackItem(
        id: json['id'] as String,
        userEmail: json['userEmail'] as String,
        userName: json['userName'] as String,
        message: json['message'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  @override
  List<Object?> get props => [id, userEmail, userName, message, createdAt];
}

class ArticleItem extends Equatable {
  const ArticleItem({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    required this.category,
    this.sourceUrl,
    this.imageUrl,
    this.publishedAt,
    this.topicCategory,
  });

  final String id;
  final String title;
  final String description;

  /// Gambar bawaan aplikasi (asset). Dipakai bila artikel tidak punya gambar di server.
  final String image;
  final String category;

  /// Tautan sumber/bacaan lengkap dari database (kolom source_url).
  final String? sourceUrl;

  /// Alamat lengkap gambar yang diunggah admin ke server (null = pakai [image]).
  final String? imageUrl;

  /// Waktu artikel dipublikasikan admin (kolom published_at).
  final DateTime? publishedAt;

  /// Topik artikel dari database, mis. Olahraga / Nutrisi (kolom topic_category).
  final String? topicCategory;

  /// Perkiraan waktu baca dari panjang isi artikel (200 kata per menit).
  int get readMinutes {
    final words = description
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;
    final minutes = (words / 200).ceil();
    return minutes < 1 ? 1 : (minutes > 60 ? 60 : minutes);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'image': image,
        'category': category,
        'sourceUrl': sourceUrl,
        'imageUrl': imageUrl,
        'publishedAt': publishedAt?.toIso8601String(),
        'topicCategory': topicCategory,
      };

  factory ArticleItem.fromJson(Map<String, dynamic> json) => ArticleItem(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        image: json['image'] as String,
        category: json['category'] as String,
        sourceUrl: json['sourceUrl'] as String?,
        imageUrl: json['imageUrl'] as String?,
        publishedAt: DateTime.tryParse(json['publishedAt'] as String? ?? ''),
        topicCategory: json['topicCategory'] as String?,
      );

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        image,
        category,
        sourceUrl,
        imageUrl,
        publishedAt,
        topicCategory,
      ];
}

class FaqItem extends Equatable {
  const FaqItem({required this.id, required this.question, required this.answer});

  final String id;
  final String question;
  final String answer;

  Map<String, dynamic> toJson() => {
        'id': id,
        'question': question,
        'answer': answer,
      };

  factory FaqItem.fromJson(Map<String, dynamic> json) => FaqItem(
        id: json['id'] as String,
        question: json['question'] as String,
        answer: json['answer'] as String,
      );

  @override
  List<Object?> get props => [id, question, answer];
}

class AboutContent extends Equatable {
  const AboutContent({
    required this.title,
    required this.opening,
    required this.goal,
    required this.features,
    required this.email,
    this.image = 'assets/images/banner_tentang_kami.jpg',
  });

  final String title;
  final String opening;
  final String goal;
  final String features;
  final String email;
  final String image;

  Map<String, dynamic> toJson() => {
        'title': title,
        'opening': opening,
        'goal': goal,
        'features': features,
        'email': email,
        'image': image,
      };

  factory AboutContent.fromJson(Map<String, dynamic> json) => AboutContent(
        title: json['title'] as String? ?? 'Tentang CekBMIKu',
        opening: json['opening'] as String? ?? '',
        goal: json['goal'] as String? ?? '',
        features: json['features'] as String? ?? '',
        email: json['email'] as String? ?? 'cekbmiku@gmail.com',
        image: json['image'] as String? ?? 'assets/images/banner_tentang_kami.jpg',
      );

  @override
  List<Object?> get props => [title, opening, goal, features, email, image];
}

/// Notifikasi milik satu pengguna (tabel notifications di database).
class AppNotice extends Equatable {
  const AppNotice({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.icon,
    this.unread = false,
    this.type,
    this.articleId,
  });

  final String id;
  final String title;
  final String message;
  final DateTime createdAt;
  final String icon;
  final bool unread;

  /// Jenis notifikasi dari database, mis. "article".
  final String? type;

  /// Artikel yang dimaksud (bila notifikasi artikel baru).
  final String? articleId;

  AppNotice copyWith({bool? unread}) => AppNotice(
        id: id,
        title: title,
        message: message,
        createdAt: createdAt,
        icon: icon,
        unread: unread ?? this.unread,
        type: type,
        articleId: articleId,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'createdAt': createdAt.toIso8601String(),
        'icon': icon,
        'unread': unread,
        'type': type,
        'articleId': articleId,
      };

  factory AppNotice.fromJson(Map<String, dynamic> json) => AppNotice(
        id: json['id'] as String,
        title: json['title'] as String,
        message: json['message'] as String,
        createdAt:
            DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
        icon: json['icon'] as String? ?? 'bell',
        unread: json['unread'] as bool? ?? false,
        type: json['type'] as String?,
        articleId: json['articleId'] as String?,
      );

  @override
  List<Object?> get props =>
      [id, title, message, createdAt, icon, unread, type, articleId];
}

