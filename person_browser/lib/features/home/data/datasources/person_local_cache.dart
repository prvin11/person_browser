import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

const _personCacheKey = 'cached_persons';

class PersonLocalCache {
  final SharedPreferences sharedPreferences;

  PersonLocalCache(this.sharedPreferences);

  Future<void> cachePersonData(List<dynamic> personsJson) async {
    final encoded = jsonEncode(personsJson);
    await sharedPreferences.setString(_personCacheKey, encoded);
  }

  List<dynamic>? getCachedPersonData() {
    final stored = sharedPreferences.getString(_personCacheKey);
    if (stored == null) return null;

    final decoded = jsonDecode(stored);
    if (decoded is List<dynamic>) {
      return decoded;
    }
    return null;
  }
}
