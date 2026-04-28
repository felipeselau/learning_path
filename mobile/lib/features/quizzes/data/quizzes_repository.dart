import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../domain/entities/quiz_detail.dart';

class QuizzesRepository {
  final ApiClient _apiClient;

  QuizzesRepository(this._apiClient);

  Future<QuizDetail> getById(String id) async {
    final response = await _apiClient.get(ApiEndpoints.quizById(id));
    return QuizDetail.fromJson(response.data as Map<String, dynamic>);
  }

  Future<QuizResult> submit(String id, Map<String, String> answers) async {
    final response = await _apiClient.post(
      ApiEndpoints.submitQuiz(id),
      data: {'answers': answers},
    );
    return QuizResult.fromJson(response.data as Map<String, dynamic>);
  }
}
