import 'package:dio/dio.dart';
import 'package:person_browser/features/home/domain/failures/failure.dart';

class PersonApiServices {
  final Dio dio;

  PersonApiServices(this.dio);

  Future<List<dynamic>> fetchMockPersonData() async {
    try {
      final response = await dio.get(
        'https://prvin11.github.io/host_api/mock_persons_data.json',
      );

      final data = response.data;
      if (data is List<dynamic>) {
        return data;
        // For check the empty state, kindly remove the comment for the below line and test.
        // return [];
      }

      throw ServerFailure('Invalid server response format');
    } on DioException catch (error) {
      throw ServerFailure(error.message ?? 'Unable to reach the person service');
    } catch (_) {
      throw ServerFailure('Unknown network error');
    }
  }
}
