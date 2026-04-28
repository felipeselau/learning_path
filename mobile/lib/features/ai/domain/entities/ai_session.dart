class AiSession {
  final String id;
  final String state;

  AiSession({required this.id, required this.state});

  factory AiSession.fromJson(Map<String, dynamic> json) {
    return AiSession(
      id: json['id'] as String,
      state: json['state'] as String? ?? 'GATHERING',
    );
  }
}

class AiReadyInfo {
  final String topic;
  final String level;
  final int hours;
  final String? focus;

  AiReadyInfo({
    required this.topic,
    required this.level,
    required this.hours,
    this.focus,
  });

  factory AiReadyInfo.fromJson(Map<String, dynamic> json) {
    return AiReadyInfo(
      topic: json['topic'] as String? ?? '',
      level: json['level'] as String? ?? '',
      hours: json['hours'] as int? ?? 0,
      focus: json['focus'] as String?,
    );
  }
}

class AiMessage {
  final String role;
  final String content;
  final bool isReady;

  AiMessage({
    required this.role,
    required this.content,
    this.isReady = false,
  });
}
