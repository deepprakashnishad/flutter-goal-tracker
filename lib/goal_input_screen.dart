import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'follow_up_question_screen.dart';

class GoalInputScreen extends StatefulWidget {
  @override
  _GoalInputScreenState createState() => _GoalInputScreenState();
}

class _GoalInputScreenState extends State<GoalInputScreen> {
  final TextEditingController _goalController = TextEditingController();

  void _submitGoal() async {
    final goalText = _goalController.text.trim();
    final url = Uri.parse('http://192.168.1.10:1337/focusmint/question-generator');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1aWQiOiI2N2UyMjJhN2UzMzU0NDE1NjU5ZjcyY2YiLCJpYXQiOjE3NDQ3MTQ5NzQsImV4cCI6MTgzMTExNDk3NH0.m0SSBeBbGf5qj6bPVkOQQpjrML39q2qzK8eTfY-L1IM'
        },
        body: json.encode({'goal': goalText}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final questions = List<Map<String, dynamic>>.from(data['data']['questions']);

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                FollowUpQuestionScreen(
                  goalText: goalText,
                  questions: questions,
                ),
          ),
        );
      } else {
        throw Exception('Failed to get questions');
      }
    }catch(e){

    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Enter Your Goal'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'What is your goal?',
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 10),
            TextField(
              controller: _goalController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'E.g., I want to learn Flutter in 3 months',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submitGoal,
              child: Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    throw UnimplementedError();
  }
