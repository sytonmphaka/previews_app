import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/note_model.dart';
import '../services/hive_storage_service.dart';

class AddNotePage extends StatefulWidget {
  final Note? note; // optional note to edit
  const AddNotePage({super.key, this.note});

  @override
  State<AddNotePage> createState() => _AddNotePageState();
}

class _AddNotePageState extends State<AddNotePage> {
  late TextEditingController titleController;
  late TextEditingController contentController;
  final HiveStorageService storageService = HiveStorageService();

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.note?.title ?? '');
    contentController = TextEditingController(text: widget.note?.content ?? '');
  }

  @override
  void dispose() {
    titleController.dispose();
    contentController.dispose();
    super.dispose();
  }

  void saveNote() async {
    final now = DateTime.now();
    final note = Note(
      id: widget.note?.id ?? const Uuid().v4(),
      title: titleController.text,
      content: contentController.text,
      createdAt: widget.note?.createdAt ?? now,
    );

    if (widget.note == null) {
      await storageService.saveNote(note);
    } else {
      await storageService.updateNote(note);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mulangizi pa Phone'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_note),
            onPressed: saveNote,
            tooltip: 'Save Note',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Title', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            TextField(controller: titleController, decoration: const InputDecoration(hintText: 'Enter title here', border: UnderlineInputBorder())),
            const SizedBox(height: 10),
            const Text('Content', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14)),
            Expanded(
              child: TextField(
                controller: contentController,
                decoration: const InputDecoration(hintText: 'Enter note content here', border: InputBorder.none),
                maxLines: null,
                expands: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
