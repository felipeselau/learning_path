import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/lessons_repository.dart';
import '../stores/lesson_store.dart';
import '../../../quizzes/presentation/pages/quiz_page.dart';

class LessonPage extends StatefulWidget {
  final String lessonId;
  final ApiClient apiClient;

  const LessonPage({
    super.key,
    required this.lessonId,
    required this.apiClient,
  });

  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {
  late final LessonStore _store;

  @override
  void initState() {
    super.initState();
    _store = LessonStore(LessonsRepository(widget.apiClient));
    _store.load(widget.lessonId);
  }

  @override
  Widget build(BuildContext context) {
    return Observer(builder: (_) {
      return Scaffold(
        appBar: AppBar(
          title: Text(_store.lesson?.title ?? 'Lição'),
        ),
        body: _store.loading
            ? const Center(child: CircularProgressIndicator())
            : _store.lesson == null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Erro ao carregar lição'),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () => _store.load(widget.lessonId),
                          child: const Text('Tentar novamente'),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildStatusBadge(context),
                              const SizedBox(height: 16),
                              MarkdownBody(
                                data: _store.lesson!.content,
                                selectable: true,
                              ),
                              if (_store.lesson!.quizzes.isNotEmpty) ...[
                                const SizedBox(height: 24),
                                _buildQuizSection(context),
                              ],
                              const SizedBox(height: 80),
                            ],
                          ),
                        ),
                      ),
                      _buildFooter(context),
                    ],
                  ),
      );
    });
  }

  Widget _buildStatusBadge(BuildContext context) {
    final status = _store.lesson?.progressStatus;
    if (status == null) return const SizedBox.shrink();

    Color color;
    String label;
    if (status == 'COMPLETED') {
      color = AppColors.success;
      label = 'Concluída';
    } else if (status == 'IN_PROGRESS') {
      color = AppColors.primary;
      label = 'Em andamento';
    } else {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }

  Widget _buildQuizSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quizzes desta lição',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ..._store.lesson!.quizzes.map(
          (quiz) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: const Icon(Icons.quiz_rounded, color: AppColors.primary),
              title: Text(quiz.title),
              subtitle: Text('Nota mínima: ${quiz.passingScore}%'),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => QuizPage(
                    quizId: quiz.id,
                    quizTitle: quiz.title,
                    apiClient: widget.apiClient,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    final status = _store.lesson?.progressStatus;
    final isCompleted = _store.isCompleted;
    final isInProgress = status == 'IN_PROGRESS';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: isCompleted
              ? ElevatedButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.check_circle_rounded),
                  label: const Text('Lição concluída'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.success.withValues(alpha: 0.7),
                    disabledForegroundColor: Colors.white,
                  ),
                )
              : isInProgress
                  ? ElevatedButton.icon(
                      onPressed: _store.completing ? null : _handleComplete,
                      icon: _store.completing
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.check_rounded),
                      label: const Text('Concluir Lição'),
                    )
                  : ElevatedButton.icon(
                      onPressed: _handleStart,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Iniciar Lição'),
                    ),
        ),
      ),
    );
  }

  Future<void> _handleStart() async {
    final ok = await _store.start();
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_store.error ?? 'Erro ao iniciar lição'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _handleComplete() async {
    final quizzes = _store.lesson?.quizzes ?? [];
    final hasUnattempted = quizzes.any((q) => !q.attempted);
    if (hasUnattempted) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Quiz não realizado'),
          content: const Text(
            'Você ainda não fez o quiz desta lição e vai perder +20 XP. Quer fazer o quiz agora?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Fazer Quiz'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Pular e perder XP'),
            ),
          ],
        ),
      );
      if (proceed != true) return;
    }
    final ok = await _store.complete();
    if (!mounted) return;
    if (ok) {
      final xp = _store.xpGranted ?? 0;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('+$xp XP conquistado!'),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_store.error ?? 'Erro ao concluir lição'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
