import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:person_browser/features/home/data/datasources/person_local_cache.dart';
import 'package:person_browser/features/home/domain/repository/person_repository.dart';
import 'package:person_browser/features/home/domain/services/person_api_services.dart';
import 'package:person_browser/features/home/presentation/bloc/person_data/person_data_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GetIt getIt = GetIt.instance;

Future<void> setUpDependency() async {
  final sharedPreferences = await SharedPreferences.getInstance();

  getIt.registerLazySingleton<Dio>(() => Dio());

  getIt.registerLazySingleton<PersonApiServices>(
    () => PersonApiServices(getIt<Dio>()),
  );

  getIt.registerLazySingleton<PersonLocalCache>(
    () => PersonLocalCache(sharedPreferences),
  );

  getIt.registerLazySingleton<PersonRepository>(
    () => PersonRepository(
      getIt<PersonApiServices>(),
      getIt<PersonLocalCache>(),
    ),
  );

  getIt.registerFactory<PersonDataBloc>(
    () => PersonDataBloc(getIt<PersonRepository>()),
  );
}
