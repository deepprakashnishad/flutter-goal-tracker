import 'dart:async';
import 'package:flutter/material.dart';
import 'main.dart'; // Or your home screen

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String fullText = "Goal Tracker";
  String displayedText = "";
  int charIndex = 0;

  @override
  void initState() {
    super.initState();
    _startTypingAnimation();

    // Uncommented this line to go to the next screen after 4 seconds
    Future.delayed(Duration(seconds: 4), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => GoalTrackerApp()),
      );
    });
  }

  void _startTypingAnimation() {
    Timer.periodic(Duration(milliseconds: 150), (timer) {
      if (charIndex < fullText.length) {
        setState(() {
          displayedText += fullText[charIndex];
          charIndex++;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal.shade400,
      body: Center(
        child: Text(
          displayedText,
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }
}


