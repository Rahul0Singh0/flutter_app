import 'package:flutter/material.dart';
import '../models/todo_model.dart';
import '../widgets/add_todo_input.dart';
import '../widgets/todo_item.dart';
import '../widgets/edit_todo_sheet.dart';

class TodoScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const TodoScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Todo> _todos = [];

  // ADD TODO
  void _addTodo() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _todos.add(Todo(title: text));
      _controller.clear();
    });
  }

  // TOGGLE COMPLETE
  void _toggleTodo(int index) {
    setState(() {
      _todos[index].isCompleted = !_todos[index].isCompleted;
    });
  }

  // DELETE TODO
  void _deleteTodo(int index) {
    setState(() {
      _todos.removeAt(index);
    });
  }

  void _editTodo(int index, String newTitle) {
    setState(() {
      _todos[index].title = newTitle;
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
      title: const Text("My Tasks"),
      centerTitle: true,
      actions: [
        IconButton(
          icon: Icon(
            widget.isDarkMode ? Icons.dark_mode : Icons.light_mode,
          ),
          onPressed: widget.onToggleTheme,
        ),
      ],
    ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              /// ADD TODO INPUT
              AddTodoInput(
                controller: _controller,
                onAdd: _addTodo,
              ),

              const SizedBox(height: 20),

              /// TODO LIST / EMPTY STATE
              Expanded(
                child: _todos.isEmpty
                    ? const _EmptyState()
                    : ListView.builder(
                        itemCount: _todos.length,
                        itemBuilder: (context, index) {
                          return TodoItem(
                            todo: _todos[index],
                            onToggle: () => _toggleTodo(index),
                            onDelete: () => _deleteTodo(index),
                            onEdit: () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                                ),
                                builder: (_) => EditTodoSheet(
                                  initialText: _todos[index].title,
                                  onSave: (newText) => _editTodo(index, newText),
                                ),
                              );
                            },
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

/// EMPTY STATE WIDGET (CLEAN UX)
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(
            Icons.task_alt,
            size: 90,
            color: Colors.grey,
          ),
          SizedBox(height: 12),
          Text(
            "No tasks yet",
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}