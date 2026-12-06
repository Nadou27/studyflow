class Grade {
  final String id, subjectId, title;
  final double score, coefficient;
  const Grade({
    required this.id,
    required this.subjectId,
    required this.score,
    required this.coefficient,
    this.title = '',
  });
  Grade copyWith({
    String? subjectId,
    String? title,
    double? score,
    double? coefficient,
  }) => Grade(
    id: id,
    subjectId: subjectId ?? this.subjectId,
    title: title ?? this.title,
    score: score ?? this.score,
    coefficient: coefficient ?? this.coefficient,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'subjectId': subjectId,
    'title': title,
    'score': score,
    'coefficient': coefficient,
  };
  factory Grade.fromJson(Map<String, dynamic> json) => Grade(
    id: json['id'] as String,
    subjectId: json['subjectId'] as String,
    title: json['title'] as String,
    score: (json['score'] as num).toDouble(),
    coefficient: (json['coefficient'] as num).toDouble(),
  );
}
