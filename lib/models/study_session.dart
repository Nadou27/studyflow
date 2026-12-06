class StudySession {
  final String id, subjectId;
  final DateTime completedAt;
  final int durationMinutes;
  const StudySession({
    required this.id,
    required this.subjectId,
    required this.completedAt,
    required this.durationMinutes,
  });
  Map<String, dynamic> toJson() => {
    'id': id,
    'subjectId': subjectId,
    'completedAt': completedAt.toIso8601String(),
    'durationMinutes': durationMinutes,
  };
  factory StudySession.fromJson(Map<String, dynamic> json) => StudySession(
    id: json['id'] as String,
    subjectId: json['subjectId'] as String,
    completedAt: DateTime.parse(json['completedAt'] as String),
    durationMinutes: json['durationMinutes'] as int,
  );
}
