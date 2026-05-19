import 'package:flutter/material.dart';
import '../models/course.dart';
import '../models/note.dart';
import '../services/data_service.dart';

class NoteScreen extends StatefulWidget {
  const NoteScreen({super.key});

  @override
  State<NoteScreen> createState() => _NoteScreenState();
}

class _NoteScreenState extends State<NoteScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  Course? _selectedCourse;
  bool _saving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    if (_selectedCourse == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih mata kuliah terlebih dahulu')),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final note = NoteModel(
      id: '',
      courseId: _selectedCourse!.id,
      courseName: _selectedCourse!.name,
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );

    try {
      await DataService.addNote(note);
      _titleController.clear();
      _contentController.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Catatan berhasil disimpan')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan catatan: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteNote(String noteId) async {
    await DataService.deleteNote(noteId);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Catatan dihapus')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: SingleChildScrollView(
        child: Column(
          children: [
            StreamBuilder<List<Course>>(
              stream: DataService.coursesStream,
              builder: (context, courseSnapshot) {
                if (courseSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final courses = courseSnapshot.data ?? <Course>[];
                return Form(
                  key: _formKey,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F2FF),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFFDCCBFF)),
                    ),
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Tambah Catatan Kuliah',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Pilih mata kuliah, lalu isi judul dan isi catatanmu di sini.',
                          style: TextStyle(color: Colors.black54),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<Course>(
                          initialValue: _selectedCourse,
                          decoration: InputDecoration(
                            labelText: 'Pilih Mata Kuliah',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          items: courses
                              .map(
                                (course) => DropdownMenuItem<Course>(
                                  value: course,
                                  child: Text(course.name),
                                ),
                              )
                              .toList(),
                          onChanged: courses.isEmpty
                              ? null
                              : (value) {
                                  setState(() {
                                    _selectedCourse = value;
                                  });
                                },
                          validator: (value) {
                            if (value == null) {
                              return 'Silakan pilih mata kuliah';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _titleController,
                          decoration: InputDecoration(
                            labelText: 'Judul Catatan',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Silakan masukkan judul catatan';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _contentController,
                          decoration: InputDecoration(
                            labelText: 'Isi Catatan',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          maxLines: 5,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Silakan masukkan isi catatan';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF6A5AE0),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            onPressed: courses.isEmpty || _saving ? null : _saveNote,
                            child: _saving
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 14.0),
                                    child: Text('Simpan Catatan', style: TextStyle(fontSize: 16)),
                                  ),
                          ),
                        ),
                        if (courses.isEmpty)
                          const Padding(
                            padding: EdgeInsets.only(top: 12),
                            child: Text(
                              'Tambahkan mata kuliah terlebih dahulu sebelum membuat catatan.',
                              style: TextStyle(color: Colors.redAccent),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            StreamBuilder<List<NoteModel>>(
              stream: DataService.notesStream,
              builder: (context, noteSnapshot) {
                if (noteSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final notes = noteSnapshot.data ?? <NoteModel>[];
                if (notes.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.note_alt, size: 50, color: Colors.grey),
                        SizedBox(height: 12),
                        Text('Belum ada catatan kuliah.', style: TextStyle(fontSize: 16)),
                        Text('Buat catatan pertama kamu sekarang.', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: notes.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(15),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    note.title,
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                                  onPressed: () => _deleteNote(note.id),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Chip(
                              backgroundColor: const Color(0xFFE8E0FF),
                              label: Text(note.courseName, style: const TextStyle(color: Color(0xFF5B33D8))),
                            ),
                            const SizedBox(height: 12),
                            Text(note.content, style: const TextStyle(color: Colors.black87)),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                const Icon(Icons.access_time, size: 16, color: Colors.black45),
                                const SizedBox(width: 6),
                                Text(
                                  note.formattedTime,
                                  style: const TextStyle(color: Colors.black45, fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
