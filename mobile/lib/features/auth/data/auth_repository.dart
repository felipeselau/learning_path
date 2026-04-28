import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_endpoints.dart';
import '../../../../core/storage/secure_storage.dart';
import '../domain/entities/user.dart';

class AuthRepository {
  final ApiClient _apiClient;

  AuthRepository(this._apiClient);

  Future<({User user, String accessToken, String refreshToken})> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.login,
      data: {'email': email, 'password': password},
    );

    final data = response.data as Map<String, dynamic>;
    final user = User.fromJson(data['user'] as Map<String, dynamic>);
    final accessToken = data['accessToken'] as String;
    final refreshToken = data['refreshToken'] as String;

    await SecureStorage.saveToken(accessToken);
    await SecureStorage.saveRefreshToken(refreshToken);
    await SecureStorage.saveUserId(user.id);

    return (user: user, accessToken: accessToken, refreshToken: refreshToken);
  }

  Future<({User user, String accessToken, String refreshToken})> register({
    required String email,
    required String password,
    required String name,
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.register,
      data: {'email': email, 'password': password, 'displayName': name},
    );

    final data = response.data as Map<String, dynamic>;
    final user = User.fromJson(data['user'] as Map<String, dynamic>);
    final accessToken = data['accessToken'] as String;
    final refreshToken = data['refreshToken'] as String;

    await SecureStorage.saveToken(accessToken);
    await SecureStorage.saveRefreshToken(refreshToken);
    await SecureStorage.saveUserId(user.id);

    return (user: user, accessToken: accessToken, refreshToken: refreshToken);
  }

  Future<User?> getCurrentUser() async {
    final hasToken = await SecureStorage.hasToken();
    if (!hasToken) return null;

    try {
      final response = await _apiClient.get(ApiEndpoints.me);
      final data = response.data as Map<String, dynamic>;
      return User.fromJson(data);
    } catch (_) {
      return null;
    }
  }

  Future<void> logout() async {
    await SecureStorage.clearAll();
  }

  Future<bool> isLoggedIn() async {
    return SecureStorage.hasToken();
  }
}
