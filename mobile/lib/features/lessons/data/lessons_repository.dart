import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../domain/entities/lesson_detail.dart';

class LessonsRepository {
  final ApiClient _apiClient;

  LessonsRepository(this._apiClient);

  Future<LessonDetail> getById(String id) async {
    final response = await _apiClient.get(ApiEndpoints.lessonById(id));
    return LessonDetail.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> start(String id) async {
    await _apiClient.post(ApiEndpoints.startLesson(id));
  }

  Future<({int xpGranted})> complete(
    String id, {
    int timeSpentSeconds = 0,
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.completeLesson(id),
      data: {'timeSpentSeconds': timeSpentSeconds},
    );
    final data = response.data as Map<String, dynamic>;
    return (xpGranted: data['xpGranted'] as int? ?? 0);
  }
}
