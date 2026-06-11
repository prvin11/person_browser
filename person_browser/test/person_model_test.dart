import 'package:flutter_test/flutter_test.dart';
import 'package:person_browser/features/home/data/models/person.dart';

void main() {
  test('Person.fromJson parses JSON correctly', () {
    final json = {
      'name': 'Alice',
      'email': 'alice@example.com',
      'gender': 'female',
      'location': 'Wonderland',
      'Role': 'Developer',
      'avatar': 'https://example.com/avatar.png',
    };

    final person = Person.fromJson(json);

    expect(person.name, 'Alice');
    expect(person.email, 'alice@example.com');
    expect(person.gender, 'female');
    expect(person.location, 'Wonderland');
    expect(person.profession, 'Developer');
    expect(person.imageUrl, 'https://example.com/avatar.png');
  });
}
