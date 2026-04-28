import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import '../core/api/api_client.dart';
import '../core/widgets/bottom_nav.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/register_page.dart';
import '../features/auth/presentation/stores/auth_store.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/trails/presentation/pages/trails_page.dart';
import '../features/trails/presentation/stores/trails_store.dart';
import '../features/leaderboard/presentation/pages/leaderboard_page.dart';
import '../features/profile/presentation/pages/profile_page.dart';
import '../features/progress/presentation/stores/progress_store.dart';

class AppRouter extends StatefulWidget {
  final AuthStore authStore;
  final ApiClient apiClient;
  final TrailsStore trailsStore;
  final ProgressStore progressStore;

  const AppRouter({
    super.key,
    required this.authStore,
    required this.apiClient,
    required this.trailsStore,
    required this.progressStore,
  });

  @override
  State<AppRouter> createState() => _AppRouterState();
}

class _AppRouterState extends State<AppRouter> {
  int _currentIndex = 0;
  bool _showRegister = false;
  bool _dataLoaded = false;

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (_) {
        final user = widget.authStore.user;
        if (user == null) {
          _dataLoaded = false;
          return _buildAuth();
        }
        if (!_dataLoaded) {
          _dataLoaded = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            widget.trailsStore.load();
            widget.progressStore.load();
          });
        }
        return _buildMain();
      },
    );
  }

  Widget _buildAuth() {
    if (_showRegister) {
      return RegisterPage(
        authStore: widget.authStore,
        onGoToLogin: () => setState(() => _showRegister = false),
      );
    }

    return LoginPage(
      authStore: widget.authStore,
      onGoToRegister: () => setState(() => _showRegister = true),
    );
  }

  Widget _buildMain() {
    final user = widget.authStore.user!;
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomePage(
            user: user,
            progressStore: widget.progressStore,
            trailsStore: widget.trailsStore,
            apiClient: widget.apiClient,
          ),
          TrailsPage(
            trailsStore: widget.trailsStore,
            apiClient: widget.apiClient,
          ),
          LeaderboardPage(
            trailsStore: widget.trailsStore,
            apiClient: widget.apiClient,
          ),
          ProfilePage(
            user: user,
            authStore: widget.authStore,
            progressStore: widget.progressStore,
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}
