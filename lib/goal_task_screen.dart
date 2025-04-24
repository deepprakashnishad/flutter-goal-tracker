import 'package:flutter/material.dart';
import 'package:goal_tracker/components/gradient_appbar.dart';
import 'package:goal_tracker/components/gradient_scaffold.dart';
import 'package:intl/intl.dart';

class GoalTaskScreen extends StatefulWidget {
  @override
  _GoalTaskScreenState createState() => _GoalTaskScreenState();
}

class _GoalTaskScreenState extends State<GoalTaskScreen> {
  String goal = "Become a professional badminton player";

  List<Map<String, dynamic>> tasks = [
    {
      'title': 'Join a coaching center',
      'deadline': DateTime.now().add(Duration(days: 5)),
      'completed': false,
    },
    {
      'title': 'Practice 1 hour daily',
      'deadline': DateTime.now().add(Duration(days: 7)),
      'completed': false,
    },
  ];

  void toggleTask(int index) {
    setState(() {
      tasks[index]['completed'] = !tasks[index]['completed'];
    });
  }

  void addTask(String taskTitle, DateTime deadline) {
    setState(() {
      tasks.add({
        'title': taskTitle,
        'deadline': deadline,
        'completed': false,
      });
    });
  }

  void showAddTaskDialog() {
    TextEditingController taskController = TextEditingController();
    DateTime? selectedDeadline;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Add New Task"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: taskController,
              decoration: InputDecoration(labelText: "Task title"),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now().add(Duration(days: 1)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2100),
                );
                if (picked != null) {
                  selectedDeadline = picked;
                }
              },
              child: Text("Pick Deadline"),
            )
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (taskController.text.isNotEmpty && selectedDeadline != null) {
                addTask(taskController.text, selectedDeadline!);
                Navigator.pop(context);
              }
            },
            child: Text("Add"),
          )
        ],
      ),
    );
  }

  String getMotivationMessage() {
    int completed = tasks.where((task) => task['completed']).length;
    if (completed == 0) return "Every big dream starts with a small step!";
    if (completed < tasks.length) return "You're on your way! Keep going 💪";
    return "Amazing! You've completed all tasks!";
  }

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat('dd MMM yyyy');

    return GradientScaffold(
      appBar: GradientAppBar(
        title: "🎯 Goal & Tasks",
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Goal:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(goal, style: TextStyle(fontSize: 16)),
            SizedBox(height: 20),
            Text("Tasks:", style: TextStyle(fontSize: 16)),
            Expanded(
              child: ListView.builder(
                itemCount: tasks.length,
                itemBuilder: (context, index) {
                  final task = tasks[index];
                  return ListTile(
                    leading: Checkbox(
                      value: task['completed'],
                      onChanged: (_) => toggleTask(index),
                    ),
                    title: Text(task['title']),
                    subtitle: Text("Deadline: ${dateFormatter.format(task['deadline'])}"),
                  );
                },
              ),
            ),
            ElevatedButton(
              onPressed: showAddTaskDialog,
              child: Text("➕ Add Task"),
            ),
            SizedBox(height: 20),
            Text(
              "💡 Motivation: ${getMotivationMessage()}",
              style: TextStyle(fontStyle: FontStyle.italic, color: Colors.blueGrey),
            ),
          ],
        ),
      ),
    );
  }
}
