import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../domain/entities/leaderboard_entry.dart';

class LeaderboardRepository {
  final ApiClient _apiClient;

  LeaderboardRepository(this._apiClient);

  Future<List<LeaderboardEntry>> getByTrail(String trailId) async {
    final response =
        await _apiClient.get(ApiEndpoints.leaderboardByTrail(trailId));
    final data = response.data as List<dynamic>;
    return data
        .map((e) => LeaderboardEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
