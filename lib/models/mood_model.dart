class MoodModel {
  DateTime date;
  String mood;
  String? note;
  String userId;
  MoodModel({
    required this.date,
    required this.mood,
    this.note,
    required this.userId,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'date': date.millisecondsSinceEpoch,
      'mood': mood,
      'note': note,
      'userId': userId,
    };
  }

  factory MoodModel.fromMap(Map<String, dynamic> map) {
    return MoodModel(
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      mood: map['mood'] as String,
      note: map['note'] != null ? map['note'] as String : null,
      userId: map['userId'] as String,
    );
  }
}