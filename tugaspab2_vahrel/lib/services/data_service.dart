import 'dart:async';
import '../models/course.dart';
import '../models/note.dart';

class DataService {
  static final List<Course> _courses = [];
  static final List<NoteModel> _notes = [];
  static final StreamController<List<Course>> _coursesController =
      StreamController<List<Course>>.broadcast();
  static final StreamController<List<NoteModel>> _notesController =
      StreamController<List<NoteModel>>.broadcast();

  static Stream<List<Course>> get coursesStream async* {
    yield List.unmodifiable(_courses);
    yield* _coursesController.stream;
  }

  static Stream<List<NoteModel>> get notesStream async* {
    final notes = List.of(_notes);
    notes.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    yield List.unmodifiable(notes);
    yield* _notesController.stream;
  }

  static void _emitCourses() {
    _coursesController.add(List.unmodifiable(_courses));
  }

  static void _emitNotes() {
    final notes = List.of(_notes);
    notes.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    _notesController.add(List.unmodifiable(notes));
  }

  static Future<void> addCourse(Course course) async {
    final newCourse = Course(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: course.name,
      lecturer: course.lecturer,
    );
    _courses.add(newCourse);
    _emitCourses();
  }

  static Future<void> addNote(NoteModel note) async {
    final newNote = NoteModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      courseId: note.courseId,
      courseName: note.courseName,
      title: note.title,
      content: note.content,
      timestamp: note.timestamp,
    );
    _notes.add(newNote);
    _emitNotes();
  }

  static Future<void> deleteNote(String noteId) async {
    _notes.removeWhere((note) => note.id == noteId);
    _emitNotes();
  }
}
