import 'package:flutter/material.dart';
import '../models/note_model.dart';
import '../services/hive_storage_service.dart';
import 'add_note_page.dart';

class NotepadPage extends StatefulWidget {
  const NotepadPage({super.key});

  @override
  State<NotepadPage> createState() => _NotepadPageState();
}

class _NotepadPageState extends State<NotepadPage> {
  final HiveStorageService storageService = HiveStorageService();
  List<Note> notes = [];

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  void loadNotes() {
    final allNotes = storageService.getNotes();
    setState(() {
      notes = allNotes.reversed.toList(); // latest first
    });
  }

  void deleteNote(String id) async {
    await storageService.deleteNote(id);
    loadNotes();
  }

  void openAddNotePage([Note? note]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddNotePage(note: note)),
    );
    loadNotes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mulangizi pa Phone'),
        actions: [
          IconButton(icon: const Icon(Icons.edit_note), onPressed: () => openAddNotePage(), tooltip: 'Add Note')
        ],
      ),
      body: notes.isEmpty
          ? Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('Keep your records here'),
                IconButton(icon: const Icon(Icons.edit_note, size: 40), onPressed: () => openAddNotePage())
              ]),
            )
          : ListView.builder(
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];
                return ListTile(
                  title: Text(note.title),
                  subtitle: Text('${note.createdAt.day}/${note.createdAt.month}/${note.createdAt.year}'),
                  onTap: () => openAddNotePage(note),
                  trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () => deleteNote(note.id)),
                );
              },
            ),
    );
  }
}
