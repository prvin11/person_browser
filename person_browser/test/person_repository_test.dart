import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:person_browser/features/home/data/datasources/person_local_cache.dart';
import 'package:person_browser/features/home/data/models/person.dart';
import 'package:person_browser/features/home/domain/failures/failure.dart';
import 'package:person_browser/features/home/domain/repository/person_repository.dart';
import 'package:person_browser/features/home/domain/services/person_api_services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakePersonApiServices extends PersonApiServices {
  final Future<List<dynamic>> Function() callback;

  FakePersonApiServices(this.callback) : super(Dio());

  @override
  Future<List<dynamic>> fetchMockPersonData() {
    return callback();
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('fetchPersonData returns remote data and caches it locally', () async {
    final sampleJson = [
      {
        'name': 'Alice',
        'email': 'alice@example.com',
        'gender': 'female',
        'location': 'Wonderland',
        'Role': 'Developer',
        'avatar': 'https://example.com/avatar.png',
      }
    ];

    final preferences = await SharedPreferences.getInstance();
    final cache = PersonLocalCache(preferences);
    final api = FakePersonApiServices(() async => sampleJson);
    final repository = PersonRepository(api, cache);

    final people = await repository.fetchPersonData();

    expect(people, isA<List<Person>>());
    expect(people.length, 1);
    expect(people.first.name, 'Alice');

    final cachedValue = preferences.getString('cached_persons');
    expect(cachedValue, isNotNull);
    expect(jsonDecode(cachedValue!), sampleJson);
  });

  test('fetchPersonData returns cached data when remote call fails', () async {
    final cachedJson = [
      {
        'name': 'Bob',
        'email': 'bob@example.com',
        'gender': 'male',
        'location': 'Builderland',
        'Role': 'Engineer',
        'avatar': 'https://example.com/bob.png',
      }
    ];

    SharedPreferences.setMockInitialValues({
      'cached_persons': jsonEncode(cachedJson),
    });
    final preferences = await SharedPreferences.getInstance();
    final cache = PersonLocalCache(preferences);
    final api = FakePersonApiServices(() async {
      throw ServerFailure('offline');
    });
    final repository = PersonRepository(api, cache);

    final people = await repository.fetchPersonData();

    expect(people.length, 1);
    expect(people.first.name, 'Bob');
  });

  test('fetchPersonData throws when remote fails and no cache exists', () async {
    final preferences = await SharedPreferences.getInstance();
    final cache = PersonLocalCache(preferences);
    final api = FakePersonApiServices(() async {
      throw ServerFailure('offline');
    });
    final repository = PersonRepository(api, cache);

    expect(
      () async => repository.fetchPersonData(),
      throwsA(isA<Failure>()),
    );
  });
}
