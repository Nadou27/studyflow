class Subject {
  final String id;
  final String name;
  final int colorValue;
  const Subject({
    required this.id,
    required this.name,
    this.colorValue = 0xFF6554BD,
  });
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'colorValue': colorValue,
  };
  factory Subject.fromJson(Map<String, dynamic> json) => Subject(
    id: json['id'] as String,
    name: json['name'] as String,
    colorValue: json['colorValue'] as int? ?? 0xFF6554BD,
  );
}
