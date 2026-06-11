import 'package:person_browser/features/home/data/datasources/person_local_cache.dart';
import 'package:person_browser/features/home/data/models/person.dart';
import 'package:person_browser/features/home/domain/failures/failure.dart';
import 'package:person_browser/features/home/domain/services/person_api_services.dart';

class PersonRepository {
  final PersonApiServices personApi;
  final PersonLocalCache localCache;

  PersonRepository(this.personApi, this.localCache);

  Future<List<Person>> fetchPersonData() async {
    try {
      final jsonData = await personApi.fetchMockPersonData();
      await localCache.cachePersonData(jsonData);
      return jsonData.map((json) => Person.fromJson(json)).toList();
    } on Failure {
      final cachedJson = localCache.getCachedPersonData();
      if (cachedJson != null) {
        return cachedJson.map((json) => Person.fromJson(json)).toList();
      }
      rethrow;
    } catch (_) {
      final cachedJson = localCache.getCachedPersonData();
      if (cachedJson != null) {
        return cachedJson.map((json) => Person.fromJson(json)).toList();
      }
      throw CacheFailure('Unable to load persons data. Please try again.');
    }
  }
}
