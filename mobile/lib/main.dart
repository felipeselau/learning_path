import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'core/api/api_client.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/stores/auth_store.dart';
import 'features/trails/data/trails_repository.dart';
import 'features/trails/presentation/stores/trails_store.dart';
import 'features/progress/data/progress_repository.dart';
import 'features/progress/presentation/stores/progress_store.dart';
import 'app/router.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final apiClient = ApiClient();
  final authRepository = AuthRepository(apiClient);
  final authStore = AuthStore(authRepository);
  final trailsStore = TrailsStore(TrailsRepository(apiClient));
  final progressStore = ProgressStore(ProgressRepository(apiClient));

  runApp(LearningMeshApp(
    authStore: authStore,
    apiClient: apiClient,
    trailsStore: trailsStore,
    progressStore: progressStore,
  ));
}

class LearningMeshApp extends StatefulWidget {
  final AuthStore authStore;
  final ApiClient apiClient;
  final TrailsStore trailsStore;
  final ProgressStore progressStore;

  const LearningMeshApp({
    super.key,
    required this.authStore,
    required this.apiClient,
    required this.trailsStore,
    required this.progressStore,
  });

  @override
  State<LearningMeshApp> createState() => _LearningMeshAppState();
}

class _LearningMeshAppState extends State<LearningMeshApp> {
  @override
  void initState() {
    super.initState();
    widget.authStore.init();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Learning Mesh',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      home: Observer(
        builder: (_) {
          if (widget.authStore.loading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return AppRouter(
            authStore: widget.authStore,
            apiClient: widget.apiClient,
            trailsStore: widget.trailsStore,
            progressStore: widget.progressStore,
          );
        },
      ),
    );
  }
}
