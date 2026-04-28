class ProgressSummary {
  final int totalXp;
  final int level;
  final int xpToNextLevel;
  final int xpPerLevel;
  final List<StreakEntry> streaks;

  ProgressSummary({
    required this.totalXp,
    required this.level,
    required this.xpToNextLevel,
    required this.xpPerLevel,
    required this.streaks,
  });

  factory ProgressSummary.fromJson(Map<String, dynamic> json) {
    return ProgressSummary(
      totalXp: json['totalXp'] as int? ?? 0,
      level: json['level'] as int? ?? 1,
      xpToNextLevel: json['xpToNextLevel'] as int? ?? 100,
      xpPerLevel: json['xpPerLevel'] as int? ?? 100,
      streaks: (json['streaks'] as List<dynamic>?)
              ?.map((e) => StreakEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class StreakEntry {
  final int currentDays;
  final int longestDays;
  final DateTime? lastActivityAt;
  final String trailId;
  final String trailTitle;

  StreakEntry({
    required this.currentDays,
    required this.longestDays,
    this.lastActivityAt,
    required this.trailId,
    required this.trailTitle,
  });

  factory StreakEntry.fromJson(Map<String, dynamic> json) {
    final trail = json['trail'] as Map<String, dynamic>?;
    return StreakEntry(
      currentDays: json['currentDays'] as int? ?? 0,
      longestDays: json['longestDays'] as int? ?? 0,
      lastActivityAt: json['lastActivityAt'] != null
          ? DateTime.parse(json['lastActivityAt'] as String)
          : null,
      trailId: trail?['id'] as String? ?? '',
      trailTitle: trail?['title'] as String? ?? '',
    );
  }
}
