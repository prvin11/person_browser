import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:person_browser/features/home/data/datasources/person_local_cache.dart';
import 'package:person_browser/features/home/data/models/person.dart';
import 'package:person_browser/features/home/domain/failures/failure.dart';
import 'package:person_browser/features/home/domain/repository/person_repository.dart';
import 'package:person_browser/features/home/domain/services/person_api_services.dart';
import 'package:person_browser/features/home/presentation/bloc/person_data/person_data_bloc.dart';
import 'package:person_browser/features/home/presentation/bloc/person_data/person_data_event.dart';
import 'package:person_browser/features/home/presentation/bloc/person_data/person_data_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakePersonRepository extends PersonRepository {
  final Future<List<Person>> Function() callback;

  FakePersonRepository(this.callback, SharedPreferences preferences)
      : super(_FakePersonApiServices(), _FakePersonLocalCache(preferences));

  @override
  Future<List<Person>> fetchPersonData() {
    return callback();
  }
}

class _FakePersonApiServices extends PersonApiServices {
  _FakePersonApiServices() : super(Dio());

  @override
  Future<List<dynamic>> fetchMockPersonData() async {
    return [];
  }
}

class _FakePersonLocalCache extends PersonLocalCache {
  _FakePersonLocalCache(super.preferences);

  @override
  Future<void> cachePersonData(List<dynamic> personsJson) async {}

  @override
  List<dynamic>? getCachedPersonData() => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('PersonDataBloc emits loading and loaded when fetch succeeds', () async {
    final samplePersons = [
      Person(
        name: 'Alice',
        email: 'alice@example.com',
        gender: 'female',
        location: 'Wonderland',
        profession: 'Developer',
        imageUrl: 'https://example.com/avatar.png',
      )
    ];

    final preferences = await SharedPreferences.getInstance();
    final bloc = PersonDataBloc(FakePersonRepository(() async => samplePersons, preferences));

    final future = expectLater(
      bloc.stream,
      emitsInOrder([
        isA<PersonDataLoadingState>(),
        predicate<PersonDataLoadedState>((state) => state.persons.length == 1 && state.persons.first.name == 'Alice'),
      ]),
    );

    bloc.add(FetchPersonDataEvent());
    await future;
    await bloc.close();
  });

  test('PersonDataBloc emits loading and error when fetch fails', () async {
    final preferences = await SharedPreferences.getInstance();
    final bloc = PersonDataBloc(FakePersonRepository(() async {
      throw ServerFailure('Network failure');
    }, preferences));

    final future = expectLater(
      bloc.stream,
      emitsInOrder([
        isA<PersonDataLoadingState>(),
        predicate<PersonDataErrorState>((state) => state.errorDetail == 'Network failure'),
      ]),
    );

    bloc.add(FetchPersonDataEvent());
    await future;
    await bloc.close();
  });

  test('PersonDataBloc filters list on search query', () async {
    final samplePersons = [
      Person(
        name: 'Alice',
        email: 'alice@example.com',
        gender: 'female',
        location: 'Wonderland',
        profession: 'Developer',
        imageUrl: 'https://example.com/avatar.png',
      ),
      Person(
        name: 'Bob',
        email: 'bob@example.com',
        gender: 'male',
        location: 'Builderland',
        profession: 'Engineer',
        imageUrl: 'https://example.com/bob.png',
      ),
    ];

    final preferences = await SharedPreferences.getInstance();
    final bloc = PersonDataBloc(FakePersonRepository(() async => samplePersons, preferences));

    final future = expectLater(
      bloc.stream,
      emits(predicate<PersonDataLoadedState>((state) => state.persons.length == 1 && state.persons.first.name == 'Alice')),
    );

    bloc.add(SearchPersonDataEvent('Ali', samplePersons));
    await future;
    await bloc.close();
  });
}
