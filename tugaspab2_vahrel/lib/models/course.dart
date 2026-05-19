class Course {
  final String id;
  final String name;
  final String lecturer;

  Course({required this.id, required this.name, required this.lecturer});

  factory Course.fromMap(String id, Map<String, dynamic> map) {
    return Course(
      id: id,
      name: map['name'] as String? ?? '',
      lecturer: map['lecturer'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'lecturer': lecturer,
    };
  }
}
