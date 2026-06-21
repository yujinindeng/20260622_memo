import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'models/note.dart';
import 'pages/note_edit_page.dart';

class NoteListPage extends StatefulWidget {
  const NoteListPage({super.key});

  @override
  State<NoteListPage> createState() => _NoteListPageState();
}

class _NoteListPageState extends State<NoteListPage> {
  List<Note> notes = [];

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }


  void _loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final String? notesString = prefs.getString('notes');

    if (notesString != null) {
      setState(() {
        notes = (json.decode(notesString) as List)
            .map((data) => Note.fromJson(data as Map<String, dynamic>))
            .toList();
      });
    }
  }


  void _saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final String notesString =
    json.encode(notes.map((note) => note.toJson()).toList());

    await prefs.setString('notes', notesString);
  }


  Future<void> _showDeleteDialog(int index) async {
    bool? shouldDelete = await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Delete Note'),
          content: Text('Are you sure you want to delete this note?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      setState(() {
        notes.removeAt(index);
      });

      _saveNotes();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Note deleted")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Notes'),
      ),

      body: notes.isEmpty
          ? Center(
        child: Text(
          '메모가 없습니다.',
          style: TextStyle(fontSize: 18),
        ),
      )
          : ListView.builder(
        itemCount: notes.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(notes[index].title.isEmpty ? '' : notes[index].title),


            onTap: () async {
              final editedNote = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      NoteEditPage(note: notes[index]),
                ),
              );

              if (editedNote != null) {
                setState(() {
                  notes[index] = editedNote;
                });

                _saveNotes();
              }
            },


            onLongPress: () => _showDeleteDialog(index),
          );
        },
      ),


      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () async {
          final newNote = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NoteEditPage(),
            ),
          );

          if (newNote != null) {
            setState(() {
              notes.add(newNote);
            });

            _saveNotes();
          }
        },
      ),
    );
  }
}