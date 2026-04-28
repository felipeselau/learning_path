import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/trail.dart';
import '../stores/trails_store.dart';
import '../../../ai/presentation/pages/ai_chat_page.dart';
import 'trail_detail_page.dart';

class TrailsPage extends StatefulWidget {
  final TrailsStore trailsStore;
  final ApiClient apiClient;

  const TrailsPage({
    super.key,
    required this.trailsStore,
    required this.apiClient,
  });

  @override
  State<TrailsPage> createState() => _TrailsPageState();
}

class _TrailsPageState extends State<TrailsPage> {
  @override
  void initState() {
    super.initState();
    widget.trailsStore.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Minhas Trilhas')),
      body: Observer(builder: (_) {
        if (widget.trailsStore.loading && widget.trailsStore.trails.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (widget.trailsStore.trails.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.school_outlined, size: 64, color: AppColors.mutedForeground),
                  const SizedBox(height: 16),
                  Text(
                    'Nenhuma trilha ainda. Crie uma com IA!',
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _openAiChat,
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('Criar com IA'),
                  ),
                ],
              ),
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: widget.trailsStore.refresh,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: widget.trailsStore.trails.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final trail = widget.trailsStore.trails[index];
              return _TrailCard(
                trail: trail,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TrailDetailPage(
                      trailId: trail.id,
                      apiClient: widget.apiClient,
                      onDeleted: widget.trailsStore.refresh,
                    ),
                  ),
                ),
              );
            },
          ),
        );
      }),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_trails',
        onPressed: _openAiChat,
        backgroundColor: AppColors.primary,
        tooltip: 'Criar trilha com IA',
        child: const Icon(Icons.auto_awesome, color: Colors.white),
      ),
    );
  }

  void _openAiChat() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AiChatPage(
          apiClient: widget.apiClient,
          onTrailCreated: widget.trailsStore.refresh,
        ),
      ),
    );
  }
}

class _TrailCard extends StatelessWidget {
  final Trail trail;
  final VoidCallback onTap;

  const _TrailCard({required this.trail, required this.onTap});

  Color get _difficultyColor {
    switch (trail.difficulty) {
      case 'BEGINNER':
        return AppColors.success;
      case 'INTERMEDIATE':
        return AppColors.xpGold;
      case 'ADVANCED':
        return AppColors.streakFlame;
      default:
        return AppColors.success;
    }
  }

  String get _difficultyLabel {
    switch (trail.difficulty) {
      case 'BEGINNER':
        return 'Iniciante';
      case 'INTERMEDIATE':
        return 'Intermediário';
      case 'ADVANCED':
        return 'Avançado';
      default:
        return trail.difficulty;
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = trail.progressFraction;
    final completed = trail.completedLessons;
    final total = trail.totalLessons;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 64,
              height: 64,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: total == 0 ? 0 : progress,
                    strokeWidth: 6,
                    backgroundColor: AppColors.muted,
                    valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                  ),
                  Text(
                    '${(progress * 100).toInt()}%',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: _difficultyColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _difficultyLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: _difficultyColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(trail.title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    total == 0
                        ? '${trail.durationHours}h estimadas'
                        : '$completed/$total lições',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: AppColors.mutedForeground,
            ),
          ],
        ),
      ),
    );
  }
}
