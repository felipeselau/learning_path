import 'package:mobx/mobx.dart';
import '../../data/auth_repository.dart';
import '../../domain/entities/user.dart';

part 'auth_store.g.dart';

// ignore: library_private_types_in_public_api
class AuthStore = _AuthStore with _$AuthStore;

abstract class _AuthStore with Store {
  final AuthRepository _authRepository;

  _AuthStore(this._authRepository);

  @observable
  User? user;

  @observable
  bool loading = false;

  @observable
  String? error;

  @computed
  bool get isLoggedIn => user != null;

  @computed
  bool get hasError => error != null && error!.isNotEmpty;

  @action
  Future<void> init() async {
    loading = true;
    error = null;

    try {
      user = await _authRepository.getCurrentUser();
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
    }
  }

  @action
  Future<bool> login({required String email, required String password}) async {
    loading = true;
    error = null;

    try {
      final result = await _authRepository.login(
        email: email,
        password: password,
      );
      user = result.user;
      loading = false;
      return true;
    } catch (e) {
      error = e.toString();
      loading = false;
      return false;
    }
  }

  @action
  Future<bool> register({
    required String email,
    required String password,
    required String name,
  }) async {
    loading = true;
    error = null;

    try {
      final result = await _authRepository.register(
        email: email,
        password: password,
        name: name,
      );
      user = result.user;
      loading = false;
      return true;
    } catch (e) {
      error = e.toString();
      loading = false;
      return false;
    }
  }

  @action
  Future<void> logout() async {
    loading = true;

    try {
      await _authRepository.logout();
      user = null;
    } finally {
      loading = false;
    }
  }

  @action
  void clearError() {
    error = null;
  }
}
