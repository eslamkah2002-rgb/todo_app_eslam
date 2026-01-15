import 'package:flutter/material.dart';
import 'SQLHelper.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TaskListScreen(),
    );
  }
}

/* =====================
   Screen 1: Task List
===================== */
class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  List<Map<String, dynamic>> tasks = [];
  String filter = 'all';

  void loadTasks() async {
    final data = await SQLHelper.getTasks(filter);
    setState(() {
      tasks = data;
    });
  }

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  void confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: const Text('Delete'),
            onPressed: () async {
              await SQLHelper.deleteTask(id);
              Navigator.pop(context);
              loadTasks();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Eslam Ahmad'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              filter = value;
              loadTasks();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'all', child: Text('All')),
              PopupMenuItem(value: 'completed', child: Text('Completed')),
              PopupMenuItem(value: 'uncompleted', child: Text('Uncompleted')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: () async {
              await SQLHelper.clearCompletedTasks();
              loadTasks();
            },
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        foregroundColor: Colors.white,
        backgroundColor: Colors.indigo,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditTaskScreen()),
          );
          loadTasks();
        },
      ),
      body: ListView.builder(
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final task = tasks[index];
          final isDone = task['isComplete'] == 1;

          return Card(
            margin: const EdgeInsets.all(8),
            child: ListTile(
              title: Text(
                task['title'],
                style: TextStyle(
                  decoration: isDone ? TextDecoration.lineThrough : null,
                  color: isDone ? Colors.green : Colors.black,
                ),
              ),
              subtitle: Text(task['description']),

              //  أيقونات التحكم
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  //  اكتمال
                  IconButton(
                    icon: Icon(
                      isDone
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: isDone ? Colors.green : Colors.grey,
                    ),
                    onPressed: () async {
                      await SQLHelper.updateTask(
                        task['id'],
                        task['title'],
                        task['description'],
                        isDone ? 0 : 1,
                      );
                      loadTasks();
                    },
                  ),

                  //  تعديل
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddEditTaskScreen(task: task),
                        ),
                      );
                      loadTasks();
                    },
                  ),

                  //  حذف
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => confirmDelete(task['id']),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/* =====================
   Screen 2: Add / Edit
===================== */
class AddEditTaskScreen extends StatefulWidget {
  final Map<String, dynamic>? task;
  const AddEditTaskScreen({super.key, this.task});

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.task != null) {
      titleController.text = widget.task!['title'];
      descriptionController.text = widget.task!['description'];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? 'Add Task' : 'Edit Task'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Task Title'),
            ),
            TextField(
              controller: descriptionController,
              decoration:
              const InputDecoration(labelText: 'Task Description'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
              ),
              child: const Text('Save'),
              onPressed: () async {
                if (widget.task == null) {
                  await SQLHelper.insertTask(
                    titleController.text,
                    descriptionController.text,
                  );
                } else {
                  await SQLHelper.updateTask(
                    widget.task!['id'],
                    titleController.text,
                    descriptionController.text,
                    widget.task!['isComplete'],
                  );
                }
                Navigator.pop(context);
              },
            )
          ],
        ),
      ),
    );
  }
}
