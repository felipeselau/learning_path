class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'http://localhost:3000/api';

  static const String auth = '/auth';
  static const String login = '$auth/login';
  static const String register = '$auth/register';
  static const String refresh = '$auth/refresh';

  static const String users = '/users';
  static const String me = '$users/me';

  static const String trails = '/trails';
  static String trailById(String id) => '/trails/$id';

  static const String lessons = '/lessons';
  static String lessonById(String id) => '/lessons/$id';
  static String startLesson(String id) => '/lessons/$id/start';
  static String completeLesson(String id) => '/lessons/$id/complete';

  static const String quizzes = '/quizzes';
  static String quizById(String id) => '/quizzes/$id';
  static String submitQuiz(String id) => '/quizzes/$id/submit';

  static const String aiSession = '/ai/session';
  static String aiSessionById(String id) => '/ai/session/$id';
  static String aiMessage(String id) => '/ai/session/$id/message';
  static String aiGenerate(String id) => '/ai/session/$id/generate';

  static const String progressMe = '/progress/me';

  static String leaderboardByTrail(String id) => '/analytics/leaderboard/$id';
}
