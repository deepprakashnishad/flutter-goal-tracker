import 'package:flutter/material.dart';
import 'goal_input_screen.dart';
import 'goal_summary_screen.dart';
import 'goal_task_screen.dart'; // ✅ import the new screen
import'package:goal_tracker/GoalDetailsScreen.dart';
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
  Map<String, dynamic> data = {
    "status": "ready_to_plan",
    "summary": {
      "goal": "To become a professional badminton player",
      "context": "Practices daily with a coach, beginner skill level, familiar with professional rules, driven by passion for the sport",
      "constraints": "Limited by current skill level and access to facilities",
      "preferences": "Structured training, focus on skill development, regular feedback from coach",
      "motivation": "Passion for the sport and desire to excel at a professional level"
    }
  };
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
              MaterialPageRoute(builder: (context) => GoalInputScreen())
            );
          },
        ),
      ),
    );
  }
}
