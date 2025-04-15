import 'package:flutter/material.dart';

class FollowUpQuestionScreen extends StatefulWidget {
  final String goalText;
  final List<Map<String, dynamic>> questions;

  FollowUpQuestionScreen({
    required this.goalText,
    required this.questions,
  });

  @override
  _FollowUpQuestionScreenState createState() => _FollowUpQuestionScreenState();
}

class _FollowUpQuestionScreenState extends State<FollowUpQuestionScreen> {
  int currentQuestionIndex = 0;
  Map<String, dynamic> answers = {};
  String? selectedOption;
  TextEditingController customController = TextEditingController();

  List<Map<String, dynamic>> get questions => widget.questions;

  void _submitAnswer() {
    final question = questions[currentQuestionIndex]['question'];
    final isCustom = selectedOption == 'Custom';
    final answer = isCustom ? customController.text.trim() : selectedOption;

    if (answer == null || answer.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please provide an answer')),
      );
      return;
    }

    answers[question] = answer;

    if (currentQuestionIndex < questions.length - 1) {
      setState(() {
        currentQuestionIndex++;
        selectedOption = null;
        customController.clear();
      });
    } else {
      print('✅ All Answers: $answers');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('All questions completed!')),
      );
      // TODO: Navigate to next screen or send answers to backend
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = questions[currentQuestionIndex];
    final options = List<String>.from(current['options']);

    return Scaffold(
      appBar: AppBar(title: Text('Answer AI Questions')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              "Goal: ${widget.goalText}",
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            SizedBox(height: 20),
            Text(
              current['question'],
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),

            ...options.map((option) {
              return RadioListTile<String>(
                title: Text(option),
                value: option,
                groupValue: selectedOption,
                onChanged: (val) {
                  setState(() {
                    selectedOption = val;
                    if (val != 'Custom') customController.clear();
                  });
                },
              );
            }).toList(),

            if (selectedOption == 'Custom') ...[
              TextField(
                controller: customController,
                decoration: InputDecoration(
                  hintText: 'Type your custom answer here...',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 10),
            ],

            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submitAnswer,
              child: Text(currentQuestionIndex == questions.length - 1 ? 'Finish' : 'Next'),
            ),
          ],
        ),
      ),
    );
  }
}
