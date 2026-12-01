import 'package:flutter/material.dart';

import '../models/todo.dart';
import '../services/api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Todo> todos = [];

  bool isLoading = true;

  final TextEditingController todoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchTodos();
  }

  // GET TODOS
  Future<void> fetchTodos() async {
    try {
      final result = await ApiService.getTodos();

      if (!mounted) return;

      setState(() {
        todos = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> addTodo() async {
    final title = todoController.text.trim();

    if (title.isEmpty) {
      return;
    }

    try {
      final newTodo = await ApiService.addTodo(title);

      if (!mounted) return;

      setState(() {
        todos.insert(0, newTodo);
        todoController.clear();
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Todo added successfully')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  void dispose() {
    todoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Todo App'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(onPressed: fetchTodos, icon: const Icon(Icons.refresh)),
        ],
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: todoController,
                          decoration: const InputDecoration(
                            hintText: 'Enter your todo',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      ElevatedButton(
                        onPressed: addTodo,
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: RefreshIndicator(
                    onRefresh: fetchTodos,
                    child: ListView.builder(
                      itemCount: todos.length,
                      itemBuilder: (context, index) {
                        final todo = todos[index];

                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 5,
                          ),
                          child: ListTile(
                            leading: Icon(
                              todo.completed
                                  ? Icons.check_circle
                                  : Icons.circle_outlined,
                              color: Colors.deepPurple,
                            ),

                            title: Text(todo.title),

                            subtitle: Text('ID: ${todo.id}'),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
