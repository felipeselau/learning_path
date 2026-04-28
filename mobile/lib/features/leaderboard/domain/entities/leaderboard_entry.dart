class LeaderboardEntry {
  final int rank;
  final String userId;
  final String displayName;
  final int currentDays;
  final int totalXp;

  LeaderboardEntry({
    required this.rank,
    required this.userId,
    required this.displayName,
    required this.currentDays,
    required this.totalXp,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      rank: json['rank'] as int? ?? 0,
      userId: json['userId'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      currentDays: json['currentDays'] as int? ?? 0,
      totalXp: json['totalXp'] as int? ?? 0,
    );
  }
}
