import 'dart:convert';

class QuizDetail {
  final String id;
  final String title;
  final int passingScore;
  final List<QuizQuestion> questions;

  QuizDetail({
    required this.id,
    required this.title,
    required this.passingScore,
    required this.questions,
  });

  factory QuizDetail.fromJson(Map<String, dynamic> json) {
    return QuizDetail(
      id: json['id'] as String,
      title: json['title'] as String,
      passingScore: json['passingScore'] as int? ?? 60,
      questions: (json['questions'] as List<dynamic>?)
              ?.map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class QuizQuestion {
  final String id;
  final String type;
  final String prompt;
  final List<String>? options;
  final int order;

  QuizQuestion({
    required this.id,
    required this.type,
    required this.prompt,
    this.options,
    required this.order,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    List<String>? opts;
    final raw = json['options'];
    if (raw is String) {
      try {
        opts = (jsonDecode(raw) as List<dynamic>).cast<String>();
      } catch (_) {}
    } else if (raw is List) {
      opts = raw.cast<String>();
    }
    return QuizQuestion(
      id: json['id'] as String,
      type: json['type'] as String? ?? 'MULTIPLE_CHOICE',
      prompt: json['prompt'] as String,
      options: opts,
      order: json['order'] as int? ?? 0,
    );
  }
}

class QuizResult {
  final double scorePct;
  final bool passed;
  final int passingScore;
  final List<AnswerFeedback> feedback;
  final int xpGranted;

  QuizResult({
    required this.scorePct,
    required this.passed,
    required this.passingScore,
    required this.feedback,
    required this.xpGranted,
  });

  factory QuizResult.fromJson(Map<String, dynamic> json) {
    return QuizResult(
      scorePct: (json['scorePct'] as num?)?.toDouble() ?? 0,
      passed: json['passed'] as bool? ?? false,
      passingScore: json['passingScore'] as int? ?? 60,
      feedback: (json['feedback'] as List<dynamic>?)
              ?.map((e) => AnswerFeedback.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      xpGranted: json['xpGranted'] as int? ?? 0,
    );
  }
}

class AnswerFeedback {
  final String questionId;
  final String value;
  final bool correct;
  final String? explanation;
  final String? correctAnswer;

  AnswerFeedback({
    required this.questionId,
    required this.value,
    required this.correct,
    this.explanation,
    this.correctAnswer,
  });

  factory AnswerFeedback.fromJson(Map<String, dynamic> json) {
    return AnswerFeedback(
      questionId: json['questionId'] as String,
      value: json['value'] as String? ?? '',
      correct: json['correct'] as bool? ?? false,
      explanation: json['explanation'] as String?,
      correctAnswer: json['correctAnswer'] as String?,
    );
  }
}
