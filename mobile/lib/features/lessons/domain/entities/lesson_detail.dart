import 'dart:convert';

class LessonDetail {
  final String id;
  final String title;
  final String content;
  final int order;
  final List<LessonProgress> progress;
  final List<EmbeddedQuiz> quizzes;

  LessonDetail({
    required this.id,
    required this.title,
    required this.content,
    required this.order,
    required this.progress,
    required this.quizzes,
  });

  String? get progressStatus =>
      progress.isNotEmpty ? progress.first.status : null;

  factory LessonDetail.fromJson(Map<String, dynamic> json) {
    return LessonDetail(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String? ?? '',
      order: json['order'] as int? ?? 0,
      progress: (json['progress'] as List<dynamic>?)
              ?.map((e) => LessonProgress.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      quizzes: (json['quizzes'] as List<dynamic>?)
              ?.map((e) => EmbeddedQuiz.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class LessonProgress {
  final String status;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final int timeSpentSeconds;

  LessonProgress({
    required this.status,
    this.startedAt,
    this.completedAt,
    required this.timeSpentSeconds,
  });

  factory LessonProgress.fromJson(Map<String, dynamic> json) {
    return LessonProgress(
      status: json['status'] as String? ?? 'NOT_STARTED',
      startedAt: json['startedAt'] != null
          ? DateTime.parse(json['startedAt'] as String)
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      timeSpentSeconds: json['timeSpentSeconds'] as int? ?? 0,
    );
  }
}

class EmbeddedQuiz {
  final String id;
  final String title;
  final int passingScore;
  final List<EmbeddedQuestion> questions;
  final bool attempted;

  EmbeddedQuiz({
    required this.id,
    required this.title,
    required this.passingScore,
    required this.questions,
    required this.attempted,
  });

  factory EmbeddedQuiz.fromJson(Map<String, dynamic> json) {
    return EmbeddedQuiz(
      id: json['id'] as String,
      title: json['title'] as String,
      passingScore: json['passingScore'] as int? ?? 60,
      questions: (json['questions'] as List<dynamic>?)
              ?.map(
                  (e) => EmbeddedQuestion.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      attempted: (json['attempts'] as List?)?.isNotEmpty ?? false,
    );
  }
}

class EmbeddedQuestion {
  final String id;
  final String type;
  final String prompt;
  final List<String>? options;
  final int order;

  EmbeddedQuestion({
    required this.id,
    required this.type,
    required this.prompt,
    this.options,
    required this.order,
  });

  factory EmbeddedQuestion.fromJson(Map<String, dynamic> json) {
    List<String>? opts;
    final raw = json['options'];
    if (raw is String) {
      try {
        opts = (jsonDecode(raw) as List<dynamic>).cast<String>();
      } catch (_) {}
    } else if (raw is List) {
      opts = raw.cast<String>();
    }
    return EmbeddedQuestion(
      id: json['id'] as String,
      type: json['type'] as String? ?? 'MULTIPLE_CHOICE',
      prompt: json['prompt'] as String,
      options: opts,
      order: json['order'] as int? ?? 0,
    );
  }
}
