import 'package:flutter/material.dart';
import 'package:goal_tracker/splash_screen.dart';
import 'goal_input_screen.dart';

void main() {
    runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    ));
  }

class GoalTrackerApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Goal Tracker',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        visualDensity: VisualDensity.adaptivePlatformDensity,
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
        title: Text(
          'AI Goal Tracker',
          style: TextStyle(color: Colors.white), // Set header text color to white
        ),
        backgroundColor: Colors.teal.shade600,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.teal.shade100, Colors.teal.shade300],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Welcome to Goal Tracker!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              Text(
                'Start planning your goals and achieve them step by step.',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 40),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors. white,
                  padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                  textStyle: TextStyle(fontSize: 16),
                ),
                child: Text(
                  'Start Planning Your Goal',
                  style: TextStyle(color: Colors.black), // Set text color to white
                ),
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => GoalInputScreen())
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
