import 'package:flutter/material.dart';
import 'goal_input_screen.dart';
import 'goal_task_screen.dart'; // ✅ import the new screen

void main() {
  runApp(GoalTrackerApp());
}

class GoalTrackerApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Goal Tracker',
      theme: ThemeData(
        primarySwatch: Colors.teal,
      ),
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('AI Goal Tracker'),
      ),
      body: Center(
        child: ElevatedButton(
          child: Text('Start Planning Your Goal'),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => GoalInputScreen()),
            );
          },
        ),
      ),
    );
  }
}
