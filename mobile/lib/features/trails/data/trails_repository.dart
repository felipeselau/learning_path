import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../domain/entities/trail.dart';

class TrailsRepository {
  final ApiClient _apiClient;

  TrailsRepository(this._apiClient);

  Future<List<Trail>> list() async {
    final response = await _apiClient.get(ApiEndpoints.trails);
    final data = response.data as List<dynamic>;
    return data.map((e) => Trail.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Trail> getById(String id) async {
    final response = await _apiClient.get(ApiEndpoints.trailById(id));
    return Trail.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> delete(String id) async {
    await _apiClient.delete(ApiEndpoints.trailById(id));
  }
}
