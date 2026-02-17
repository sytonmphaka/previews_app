import 'package:hive/hive.dart';
import '../models/note_model.dart';

class HiveStorageService {
  final Box box = Hive.box('notesBox');

  // Save a note (add or update)
  Future<void> saveNote(Note note) async {
    await box.put(note.id, note.toJson());
    print('📦 Note saved: ${note.title}');
  }

  // Get all notes
  List<Note> getNotes() {
    return box.values
        .map((e) => Note.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  // Delete a note
  Future<void> deleteNote(String id) async {
    await box.delete(id);
    print('📦 Note deleted: $id');
  }

  // Update a note
  Future<void> updateNote(Note note) async {
    if (box.containsKey(note.id)) {
      await box.put(note.id, note.toJson());
      print('📦 Note updated: ${note.title}');
    }
  }
}
