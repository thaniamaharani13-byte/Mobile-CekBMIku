import 'package:cekbmiku/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final user = AppUser(
    name: 'Test',
    email: 'test@example.com',
    password: '',
    age: 18,
    gender: 'L',
    birthDate: DateTime(2006, 12, 7),
  );

  test('age changes on birthday, not at start of calendar year', () {
    expect(user.ageOn(DateTime(2026, 1, 1)), 19);
    expect(user.ageOn(DateTime(2026, 12, 6)), 19);
    expect(user.ageOn(DateTime(2026, 12, 7)), 20);
    expect(user.ageOn(DateTime(2027, 12, 7)), 21);
  });

  test('leap-day birthday uses month and day comparison', () {
    final birth = DateTime(2004, 2, 29);
    expect(AppUser.calculateAge(birth, DateTime(2025, 2, 28)), 20);
    expect(AppUser.calculateAge(birth, DateTime(2025, 3, 1)), 21);
    expect(AppUser.calculateAge(birth, DateTime(2028, 2, 29)), 24);
  });

  test('date is saved and restored without a fixed age', () {
    final json = user.toJson();
    expect(json['birth_date'], '2006-12-07');
    expect(json.containsKey('age'), isFalse);
    expect(AppUser.fromJson(json), user);
    expect(AppUser.fromJson(json).ageOn(DateTime(2027, 12, 7)), 21);
  });

  test('legacy age does not fabricate a birth date', () {
    final legacy = AppUser.fromJson({'age': 20});
    expect(legacy.birthDate, isNull);
    expect(legacy.age, 20);
    expect(legacy.toJson()['age'], 20);
    final updated = legacy.copyWith(birthDate: DateTime(2006, 12, 7));
    expect(updated.ageOn(DateTime(2026, 12, 6)), 19);
  });

  test('invalid calendar date is rejected and API date is read', () {
    expect(AppUser.parseBirthDate('2025-02-29'), isNull);
    expect(AppUser.parseBirthDate('2000-13-01'), isNull);
    expect(AppUser.parseBirthDate('2004-02-29T00:00:00.000000Z'),
        DateTime(2004, 2, 29));
    expect(AppUser.calculateAge(DateTime(2030, 1, 1), DateTime(2026, 12, 7)), 0);
  });
}
