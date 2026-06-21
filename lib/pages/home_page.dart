import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';

import '../models/note.dart';
import 'note_edit_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
DateTime selectedDay = DateTime.now();
DateTime focusedDay = DateTime.now();

List<Note> notes = [];

@override
void initState() {
super.initState();
loadNotes();
}

Future<void> loadNotes() async {
final prefs = await SharedPreferences.getInstance();

final data = prefs.getString("notes");

if (data != null) {
notes = (jsonDecode(data) as List)
.map((e) => Note.fromJson(e))
.toList();
}

setState(() {});
}

Future<void> saveNotes() async {
final prefs = await SharedPreferences.getInstance();

await prefs.setString(
"notes",
jsonEncode(notes.map((e) => e.toJson()).toList()),
);
}

List<Note> get todayNotes {
return notes.where((note) {
return note.date.year == selectedDay.year &&
note.date.month == selectedDay.month &&
note.date.day == selectedDay.day;
}).toList();
}

bool hasEvent(DateTime day) {
return notes.any((note) {
return note.date.year == day.year &&
note.date.month == day.month &&
note.date.day == day.day;
});
}

@override
Widget build(BuildContext context) {
return Scaffold(
floatingActionButton: FloatingActionButton(
backgroundColor: const Color(0xffF2E9D6),
child: const Icon(Icons.add,color: Colors.black),
onPressed: () async {

final result = await Navigator.push(
context,
MaterialPageRoute(
builder: (_) => const NoteEditPage(),
),
);

if(result!=null){

notes.add(result);

await saveNotes();

setState(() {});

}

},
),

body: SafeArea(

child: Padding(

padding: const EdgeInsets.all(20),

child: Column(

children: [

const SizedBox(height:20),

  Center(
    child: Image.asset(
      "assets/images/logo.png",
      width: 170,
      fit: BoxFit.contain,
    ),
  ),

const SizedBox(height:20),

Container(

decoration: BoxDecoration(

color: Colors.white,

borderRadius: BorderRadius.circular(20),

),

child: TableCalendar(

firstDay: DateTime.utc(2024),

lastDay: DateTime.utc(2035),

focusedDay: focusedDay,

selectedDayPredicate: (day){

return isSameDay(day, selectedDay);

},

onDaySelected: (day,focus){

setState(() {

selectedDay=day;

focusedDay=focus;

});

},

eventLoader: (day){

if(hasEvent(day)){

return ["event"];

}

return [];

},

),

),

const SizedBox(height:20),

Expanded(
  child: todayNotes.isEmpty
      ? const Center(
    child: Text(
      "등록된 일정이 없습니다.",
      style: TextStyle(
        fontSize: 18,
        color: Colors.grey,
      ),
    ),
  )
      : ListView.builder(
    itemCount: todayNotes.length,
    itemBuilder: (context, index) {
      final note = todayNotes[index];

      return GestureDetector(
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => NoteEditPage(note: note),
            ),
          );

          if (result != null) {
            final i = notes.indexOf(note);
            notes[i] = result;

            await saveNotes();

            setState(() {});
          }
        },

        onLongPress: () async {
          notes.remove(note);

          await saveNotes();

          setState(() {});
        },

        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(20),

          decoration: BoxDecoration(
            color: const Color(0xffF2E9D6),
            borderRadius: BorderRadius.circular(20),
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              Text(
                note.location,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                note.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              ...note.todos.map(
                    (todo) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [

                      Icon(
                        todo.checked
                            ? Icons.check_box
                            : Icons.check_box_outline_blank,
                        color: Colors.black87,
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: Text(
                          todo.text,
                          style: TextStyle(
                            fontSize: 16,
                            decoration: todo.checked
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            color: todo.checked
                                ? Colors.grey
                                : Colors.black,
                          ),
                        ),
                      ),

                    ],
                  ),
                ),
              ),

            ],
          ),
        ),
      );
    },
  ),
),
],
),
),
),
);
}
}