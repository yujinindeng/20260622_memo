import 'package:flutter/material.dart';

import '../models/note.dart';

class NoteEditPage extends StatefulWidget {
  final Note? note;

  const NoteEditPage({
    super.key,
    this.note,
  });

  @override
  State<NoteEditPage> createState() => _NoteEditPageState();
}

class _NoteEditPageState extends State<NoteEditPage> {
  late TextEditingController titleController;
  late TextEditingController locationController;

  // 글자 끊김 현상과 키보드 튕김 버그를 해결하기 위한 전용 텍스트 컨트롤러 관리 리스트
  List<TextEditingController> todoControllers = [];

  DateTime selectedDate = DateTime.now();
  List<TodoItem> todoList = [];

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(text: widget.note?.title ?? "");
    locationController = TextEditingController(text: widget.note?.location ?? "");
    selectedDate = widget.note?.date ?? DateTime.now();

    // 깊은 복사를 수행하여 원본 리스트를 보존하고 새 메모 리스트 생성
    todoList = widget.note?.todos != null ? List.from(widget.note!.todos) : [];

    // 기존 준비물 개수에 맞춰 컨트롤러 미리 매핑해두기
    for (var todo in todoList) {
      todoControllers.add(TextEditingController(text: todo.text));
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    locationController.dispose();
    // 메모리 누수를 방지하기 위해 생성한 모든 개별 준비물 컨트롤러 해제
    for (var controller in todoControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> pickDate() async {
    final result = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );

    if (result != null) {
      setState(() {
        selectedDate = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8F8F6),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              // 저장(상단 체크 마크) 시점에 각 컨트롤러에 입력되어 있던 글자 데이터를 모델에 일괄 동기화
              for (int i = 0; i < todoList.length; i++) {
                todoList[i].text = todoControllers[i].text;
              }

              Navigator.pop(
                context,
                Note(
                  title: titleController.text,
                  location: locationController.text,
                  date: selectedDate,
                  todos: todoList,
                ),
              );
            },
            icon: const Icon(
              Icons.check,
              color: Colors.black,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            GestureDetector(
              onTap: pickDate,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xffF2E9D6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "날짜",
                      style: TextStyle(
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "${selectedDate.year}.${selectedDate.month}.${selectedDate.day}",
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: locationController,
              decoration: InputDecoration(
                hintText: "(홈) 사직야구장",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: titleController,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
              decoration: const InputDecoration(
                hintText: "제목 입력",
                border: InputBorder.none,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "준비물",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: todoList.length,
              itemBuilder: (context, index) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Checkbox(
                      value: todoList[index].checked,
                      onChanged: (value) {
                        setState(() {
                          todoList[index].checked = value ?? false;
                        });
                      },
                    ),
                    Expanded(
                      child: TextField(

                        controller: todoControllers[index],
                        decoration: const InputDecoration(
                          hintText: "준비물 입력",
                          border: InputBorder.none,
                        ),
                      ),
                    ),

                    IconButton(
                      onPressed: () {
                        final deletedTodo = todoList[index];
                        final deletedController = todoControllers[index];

                        setState(() {
                          todoList.removeAt(index);
                          todoControllers.removeAt(index);
                        });

                        ScaffoldMessenger.of(context).clearSnackBars(); // 기존 스낵바 초기화
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("'${deletedTodo.text.isEmpty ? " " : deletedTodo.text}' 항목이 삭제되었습니다."),
                            action: SnackBarAction(
                              label: "실행 취소",
                              onPressed: () {
                                setState(() {
                                  todoList.insert(index, deletedTodo);
                                  todoControllers.insert(index, deletedController);
                                });
                              },
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.close),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xffF2E9D6),
                  foregroundColor: Colors.black,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                onPressed: () {
                  setState(() {
                    todoList.add(
                      TodoItem(
                        text: "",
                        checked: false,
                      ),
                    );
                    // 새 입력창이 늘어날 때 컨트롤러도 짝을 맞춰 동적으로 늘려줍니다.
                    todoControllers.add(TextEditingController());
                  });
                },
                icon: const Icon(Icons.add),
                label: const Text(
                  "준비물 추가",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}