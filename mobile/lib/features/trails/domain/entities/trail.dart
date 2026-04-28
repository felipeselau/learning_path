class Trail {
  final String id;
  final String title;
  final String topic;
  final String? description;
  final String difficulty;
  final int durationHours;
  final String status;
  final List<TrailPath> paths;
  final List<TrailStreak> streaks;
  final DateTime createdAt;

  Trail({
    required this.id,
    required this.title,
    required this.topic,
    this.description,
    required this.difficulty,
    required this.durationHours,
    required this.status,
    required this.paths,
    required this.streaks,
    required this.createdAt,
  });

  int get totalLessons => paths
      .expand((p) => p.modules)
      .expand((m) => m.lessons ?? [])
      .length;

  int get completedLessons => paths
      .expand((p) => p.modules)
      .expand((m) => m.lessons ?? [])
      .where((l) => l.progressStatus == 'COMPLETED')
      .length;

  double get progressFraction =>
      totalLessons == 0 ? 0 : completedLessons / totalLessons;

  factory Trail.fromJson(Map<String, dynamic> json) {
    return Trail(
      id: json['id'] as String,
      title: json['title'] as String,
      topic: json['topic'] as String? ?? '',
      description: json['description'] as String?,
      difficulty: json['difficulty'] as String? ?? 'BEGINNER',
      durationHours: json['durationHours'] as int? ?? 0,
      status: json['status'] as String? ?? 'ACTIVE',
      paths: (json['paths'] as List<dynamic>?)
              ?.map((e) => TrailPath.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      streaks: (json['streaks'] as List<dynamic>?)
              ?.map((e) => TrailStreak.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }
}

class TrailPath {
  final String id;
  final String title;
  final String? description;
  final int order;
  final List<TrailModule> modules;

  TrailPath({
    required this.id,
    required this.title,
    this.description,
    required this.order,
    required this.modules,
  });

  factory TrailPath.fromJson(Map<String, dynamic> json) {
    return TrailPath(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      order: json['order'] as int? ?? 0,
      modules: (json['modules'] as List<dynamic>?)
              ?.map((e) => TrailModule.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class TrailModule {
  final String id;
  final String title;
  final String? description;
  final int order;
  final List<TrailLesson>? lessons;
  final List<QuizRef> quizzes;

  TrailModule({
    required this.id,
    required this.title,
    this.description,
    required this.order,
    this.lessons,
    required this.quizzes,
  });

  factory TrailModule.fromJson(Map<String, dynamic> json) {
    return TrailModule(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      order: json['order'] as int? ?? 0,
      lessons: (json['lessons'] as List<dynamic>?)
          ?.map((e) => TrailLesson.fromJson(e as Map<String, dynamic>))
          .toList(),
      quizzes: (json['quizzes'] as List<dynamic>?)
              ?.map((e) => QuizRef.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class TrailLesson {
  final String id;
  final String title;
  final int order;
  final String? progressStatus;
  final List<QuizRef> quizzes;

  TrailLesson({
    required this.id,
    required this.title,
    required this.order,
    this.progressStatus,
    required this.quizzes,
  });

  factory TrailLesson.fromJson(Map<String, dynamic> json) {
    final progressList = json['progress'] as List<dynamic>?;
    String? status;
    if (progressList != null && progressList.isNotEmpty) {
      status = (progressList.first as Map<String, dynamic>)['status'] as String?;
    }
    return TrailLesson(
      id: json['id'] as String,
      title: json['title'] as String,
      order: json['order'] as int? ?? 0,
      progressStatus: status,
      quizzes: (json['quizzes'] as List<dynamic>?)
              ?.map((e) => QuizRef.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class QuizRef {
  final String id;
  final String title;
  final bool isCheckpoint;

  QuizRef({
    required this.id,
    required this.title,
    required this.isCheckpoint,
  });

  factory QuizRef.fromJson(Map<String, dynamic> json) {
    return QuizRef(
      id: json['id'] as String,
      title: json['title'] as String,
      isCheckpoint: json['isCheckpoint'] as bool? ?? false,
    );
  }
}

class TrailStreak {
  final int currentDays;
  final int longestDays;
  final DateTime? lastActivityAt;

  TrailStreak({
    required this.currentDays,
    required this.longestDays,
    this.lastActivityAt,
  });

  factory TrailStreak.fromJson(Map<String, dynamic> json) {
    return TrailStreak(
      currentDays: json['currentDays'] as int? ?? 0,
      longestDays: json['longestDays'] as int? ?? 0,
      lastActivityAt: json['lastActivityAt'] != null
          ? DateTime.parse(json['lastActivityAt'] as String)
          : null,
    );
  }
}
