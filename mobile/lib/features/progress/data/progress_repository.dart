import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../domain/entities/progress_summary.dart';

class ProgressRepository {
  final ApiClient _apiClient;

  ProgressRepository(this._apiClient);

  Future<ProgressSummary> getMe() async {
    final response = await _apiClient.get(ApiEndpoints.progressMe);
    return ProgressSummary.fromJson(response.data as Map<String, dynamic>);
  }
}
