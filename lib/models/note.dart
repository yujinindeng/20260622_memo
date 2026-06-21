class TodoItem {
  String text;
  bool checked;

  TodoItem({
    required this.text,
    this.checked = false,
  });

  Map<String, dynamic> toJson() {
    return {
      "text": text,
      "checked": checked,
    };
  }

  factory TodoItem.fromJson(Map<String, dynamic> json) {
    return TodoItem(
      text: json["text"] ?? "",
      checked: json["checked"] ?? false,
    );
  }
}

class Note {
  String title;
  String location;
  DateTime date;
  List<TodoItem> todos;

  Note({
    required this.title,
    required this.location,
    required this.date,
    required this.todos,
  });

  Map<String, dynamic> toJson() {
    return {
      "title": title,
      "location": location,
      "date": date.toIso8601String(),
      "todos": todos.map((e) => e.toJson()).toList(),
    };
  }

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      title: json["title"] ?? "",
      location: json["location"] ?? "",
      date: DateTime.parse(json["date"]),
      todos: (json["todos"] as List? ?? [])
          .map((e) => TodoItem.fromJson(e))
          .toList(),
    );
  }
}