class Emotion {
  final int id;
  final String emotion;
  final String? note;
  final DateTime createdAt;

  Emotion({
    required this.id,
    required this.emotion,
    this.note,
    required this.createdAt,
  });

  factory Emotion.fromJson(Map<String, dynamic> json) {
    return Emotion(
      id: json['id'],
      emotion: json['emotion'],
      note: json['note'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
