class User {
  final String id;
  final String email;
  final String name;
  final int level;
  final int totalXp;
  final String? timezone;
  final String? avatarUrl;
  final DateTime createdAt;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.level,
    required this.totalXp,
    this.timezone,
    this.avatarUrl,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      email: json['email'] as String,
      // backend retorna displayName; suporta ambos por compatibilidade
      name: (json['displayName'] ?? json['name']) as String,
      level: json['level'] as int? ?? 1,
      totalXp: json['totalXp'] as int? ?? 0,
      timezone: json['timezone'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      // auth endpoints não retornam createdAt
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'level': level,
      'totalXp': totalXp,
      'timezone': timezone,
      'avatarUrl': avatarUrl,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
