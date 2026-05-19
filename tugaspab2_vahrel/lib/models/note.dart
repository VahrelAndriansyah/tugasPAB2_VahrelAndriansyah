class NoteModel {
  final String id;
  final String courseId;
  final String courseName;
  final String title;
  final String content;
  final int timestamp;

  NoteModel({
    required this.id,
    required this.courseId,
    required this.courseName,
    required this.title,
    required this.content,
    required this.timestamp,
  });

  factory NoteModel.fromMap(String id, Map<String, dynamic> map) {
    final dynamic timestampValue = map['timestamp'];
    final int timestamp = timestampValue is int
        ? timestampValue
        : int.tryParse(timestampValue?.toString() ?? '') ?? 0;

    return NoteModel(
      id: id,
      courseId: map['courseId'] as String? ?? '',
      courseName: map['courseName'] as String? ?? '',
      title: map['title'] as String? ?? '',
      content: map['content'] as String? ?? '',
      timestamp: timestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'courseId': courseId,
      'courseName': courseName,
      'title': title,
      'content': content,
      'timestamp': timestamp,
    };
  }

  String get formattedTime {
    if (timestamp <= 0) return '-';
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp).toLocal();
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
