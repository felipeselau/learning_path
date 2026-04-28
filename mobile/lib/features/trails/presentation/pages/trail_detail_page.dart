import 'package:flutter/material.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/trails_repository.dart';
import '../../domain/entities/trail.dart';
import '../../../lessons/presentation/pages/lesson_page.dart';

class TrailDetailPage extends StatefulWidget {
  final String trailId;
  final ApiClient apiClient;
  final VoidCallback? onDeleted;

  const TrailDetailPage({
    super.key,
    required this.trailId,
    required this.apiClient,
    this.onDeleted,
  });

  @override
  State<TrailDetailPage> createState() => _TrailDetailPageState();
}

class _TrailDetailPageState extends State<TrailDetailPage> {
  Trail? _trail;
  bool _loading = true;
  bool _deleting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final trail = await TrailsRepository(widget.apiClient)
          .getById(widget.trailId);
      setState(() {
        _trail = trail;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_trail?.title ?? 'Trilha'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'delete') _confirmDelete();
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline_rounded, color: Colors.red, size: 20),
                    SizedBox(width: 12),
                    Text('Apagar trilha', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _deleting
          ? const Center(child: CircularProgressIndicator())
          : _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Erro ao carregar trilha',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      ElevatedButton(
                          onPressed: _load, child: const Text('Tentar novamente')),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: _buildContent(context),
                ),
    );
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Apagar trilha'),
        content: Text(
          'Tem certeza que deseja apagar "${_trail?.title}"? Esta ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Apagar'),
          ),
        ],
      ),
    );
    if (confirmed == true) await _deleteTrail();
  }

  Future<void> _deleteTrail() async {
    setState(() => _deleting = true);
    try {
      await TrailsRepository(widget.apiClient).delete(widget.trailId);
      if (!mounted) return;
      widget.onDeleted?.call();
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _deleting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao apagar trilha: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildContent(BuildContext context) {
    final trail = _trail!;
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, trail),
          const SizedBox(height: 20),
          _buildProgressBar(context, trail),
          const SizedBox(height: 24),
          Text('Conteúdo', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          ...trail.paths.map((path) => _buildPath(context, path)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Trail trail) {
    final difficultyColor = _difficultyColor(trail.difficulty);
    final difficultyLabel = _difficultyLabel(trail.difficulty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: difficultyColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                difficultyLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: difficultyColor,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${trail.durationHours}h',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(trail.title, style: Theme.of(context).textTheme.headlineMedium),
        if (trail.description != null) ...[
          const SizedBox(height: 8),
          Text(
            trail.description!,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ],
    );
  }

  Widget _buildProgressBar(BuildContext context, Trail trail) {
    final completed = trail.completedLessons;
    final total = trail.totalLessons;
    final fraction = trail.progressFraction;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Progresso',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '$completed/$total lições',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: fraction,
              backgroundColor: Colors.white.withValues(alpha: 0.3),
              valueColor: const AlwaysStoppedAnimation(Colors.white),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPath(BuildContext context, TrailPath path) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(path.title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  )),
        ),
        ...path.modules.map((module) => _buildModule(context, module)),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildModule(BuildContext context, TrailModule module) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: ExpansionTile(
        title: Text(module.title,
            style: Theme.of(context).textTheme.titleSmall),
        childrenPadding: const EdgeInsets.only(bottom: 8),
        children: [
          if (module.lessons == null || module.lessons!.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Nenhuma lição neste módulo.'),
            )
          else
            ...module.lessons!.map((lesson) => _buildLessonTile(context, lesson)),
          if (module.quizzes.isNotEmpty) ...[
            const Divider(indent: 16, endIndent: 16),
            ...module.quizzes.map(
              (q) => ListTile(
                leading: const Icon(Icons.quiz_outlined,
                    color: AppColors.primary),
                title: Text(q.title),
                subtitle: q.isCheckpoint
                    ? const Text('Quiz de checkpoint')
                    : null,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLessonTile(BuildContext context, TrailLesson lesson) {
    final status = lesson.progressStatus;
    IconData icon;
    Color iconColor;
    if (status == 'COMPLETED') {
      icon = Icons.check_circle_rounded;
      iconColor = AppColors.success;
    } else if (status == 'IN_PROGRESS') {
      icon = Icons.play_circle_rounded;
      iconColor = AppColors.primary;
    } else {
      icon = Icons.radio_button_unchecked_rounded;
      iconColor = AppColors.mutedForeground;
    }

    return ListTile(
      leading: Icon(icon, color: iconColor),
      title: Text(lesson.title),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14,
          color: AppColors.mutedForeground),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => LessonPage(
            lessonId: lesson.id,
            apiClient: widget.apiClient,
          ),
        ),
      ).then((_) => _load()),
    );
  }

  Color _difficultyColor(String difficulty) {
    switch (difficulty) {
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

  String _difficultyLabel(String difficulty) {
    switch (difficulty) {
      case 'BEGINNER':
        return 'Iniciante';
      case 'INTERMEDIATE':
        return 'Intermediário';
      case 'ADVANCED':
        return 'Avançado';
      default:
        return difficulty;
    }
  }
}
