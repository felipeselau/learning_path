import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../domain/entities/ai_session.dart';

class AiRepository {
  final ApiClient _apiClient;

  AiRepository(this._apiClient);

  Future<AiSession> createSession() async {
    final response = await _apiClient.post(ApiEndpoints.aiSession);
    return AiSession.fromJson(response.data as Map<String, dynamic>);
  }

  Future<({String state, dynamic reply})> sendMessage(
    String sessionId,
    String content,
  ) async {
    final response = await _apiClient.post(
      ApiEndpoints.aiMessage(sessionId),
      data: {'content': content},
    );
    final data = response.data as Map<String, dynamic>;
    return (
      state: data['state'] as String,
      reply: data['reply'],
    );
  }

  Future<String> generateTrail(String sessionId) async {
    final response =
        await _apiClient.post(ApiEndpoints.aiGenerate(sessionId));
    final data = response.data as Map<String, dynamic>;
    return data['trailId'] as String;
  }
}
