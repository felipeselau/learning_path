import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/quizzes_repository.dart';
import '../../domain/entities/quiz_detail.dart';
import '../stores/quiz_store.dart';

class QuizPage extends StatefulWidget {
  final String quizId;
  final String quizTitle;
  final ApiClient apiClient;

  const QuizPage({
    super.key,
    required this.quizId,
    required this.quizTitle,
    required this.apiClient,
  });

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  late final QuizStore _store;

  @override
  void initState() {
    super.initState();
    _store = QuizStore(QuizzesRepository(widget.apiClient));
    _store.load(widget.quizId);
  }

  @override
  Widget build(BuildContext context) {
    return Observer(builder: (_) {
      if (_store.result != null) {
        return _buildResultScreen(context, _store.result!);
      }
      return Scaffold(
        appBar: AppBar(title: Text(widget.quizTitle)),
        body: _store.loading
            ? const Center(child: CircularProgressIndicator())
            : _store.quiz == null
                ? Center(
                    child: ElevatedButton(
                      onPressed: () => _store.load(widget.quizId),
                      child: const Text('Tentar novamente'),
                    ),
                  )
                : _buildQuizBody(context),
      );
    });
  }

  Widget _buildQuizBody(BuildContext context) {
    final quiz = _store.quiz!;
    final question = quiz.questions[_store.currentIndex];
    final total = quiz.questions.length;
    final current = _store.currentIndex + 1;

    return Column(
      children: [
        LinearProgressIndicator(
          value: current / total,
          backgroundColor: AppColors.muted,
          valueColor: const AlwaysStoppedAnimation(AppColors.primary),
          minHeight: 4,
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Pergunta $current de $total',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                '${_store.answers.length}/$total respondidas',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  question.prompt,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 20),
                _buildAnswerInput(context, question),
              ],
            ),
          ),
        ),
        _buildNavigationBar(context, quiz),
      ],
    );
  }

  Widget _buildAnswerInput(BuildContext context, QuizQuestion question) {
    if (question.type == 'MULTIPLE_CHOICE' &&
        question.options != null &&
        question.options!.isNotEmpty) {
      return Column(
        children: question.options!.map((option) {
          final selected = _store.answers[question.id] == option;
          return GestureDetector(
            onTap: () => _store.setAnswer(question.id, option),
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primary.withValues(alpha: 0.1)
                    : AppColors.card,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: selected ? AppColors.primary : AppColors.border,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: selected ? AppColors.primary : AppColors.mutedForeground,
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(option)),
                ],
              ),
            ),
          );
        }).toList(),
      );
    }

    return TextField(
      key: ValueKey(question.id),
      decoration: const InputDecoration(
        hintText: 'Digite sua resposta...',
        border: OutlineInputBorder(),
      ),
      maxLines: 4,
      onChanged: (value) {
        if (value.trim().isNotEmpty) {
          _store.setAnswer(question.id, value.trim());
        }
      },
      controller: TextEditingController(
        text: _store.answers[question.id] ?? '',
      ),
    );
  }

  Widget _buildNavigationBar(BuildContext context, QuizDetail quiz) {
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
        child: Row(
          children: [
            if (_store.currentIndex > 0)
              Expanded(
                child: OutlinedButton(
                  onPressed: _store.prevQuestion,
                  child: const Text('Anterior'),
                ),
              ),
            if (_store.currentIndex > 0) const SizedBox(width: 12),
            Expanded(
              child: _store.isLastQuestion
                  ? ElevatedButton(
                      onPressed: (_store.allAnswered && !_store.submitting)
                          ? _handleSubmit
                          : null,
                      child: _store.submitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Enviar'),
                    )
                  : ElevatedButton(
                      onPressed: _store.nextQuestion,
                      child: const Text('Próxima'),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    await _store.submit();
    if (_store.error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_store.error!),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildResultScreen(BuildContext context, QuizResult result) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.quizTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            Icon(
              result.passed
                  ? Icons.emoji_events_rounded
                  : Icons.sentiment_dissatisfied_rounded,
              size: 80,
              color: result.passed ? AppColors.xpGold : AppColors.streakFlame,
            ),
            const SizedBox(height: 16),
            Text(
              result.passed ? 'Parabéns!' : 'Quase lá!',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '${result.scorePct.toStringAsFixed(0)}% de acerto',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Nota mínima: ${result.passingScore}%',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (result.xpGranted > 0) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.xpGold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '+${result.xpGranted} XP',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.xpGold,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 28),
            if (result.feedback.isNotEmpty) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Gabarito',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 12),
              ..._store.quiz!.questions.map((question) {
                final fb = result.feedback
                    .where((f) => f.questionId == question.id)
                    .firstOrNull;
                if (fb == null) return const SizedBox.shrink();
                return _FeedbackCard(
                  question: question,
                  feedback: fb,
                );
              }),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Voltar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeedbackCard extends StatelessWidget {
  final QuizQuestion question;
  final AnswerFeedback feedback;

  const _FeedbackCard({required this.question, required this.feedback});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: feedback.correct
            ? AppColors.success.withValues(alpha: 0.08)
            : AppColors.streakFlame.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: feedback.correct ? AppColors.success : AppColors.streakFlame,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                feedback.correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
                color: feedback.correct ? AppColors.success : AppColors.streakFlame,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  question.prompt,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Sua resposta: ${feedback.value}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (!feedback.correct && feedback.correctAnswer != null) ...[
            const SizedBox(height: 4),
            Text(
              'Resposta correta: ${feedback.correctAnswer}',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.success,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          if (feedback.explanation != null && feedback.explanation!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              feedback.explanation!,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}
