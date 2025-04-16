import 'package:flutter/material.dart';
import 'package:goal_tracker/utils/app_config.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'final_summary_screen.dart';
final String submitApiUrl = '$baseUrl/focusmint/submit-answers';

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
  bool isSubmitting = false;
  void _nextQuestion() {
    String answer = selectedOption == 'Custom'
        ? customController.text.trim()
        : selectedOption ?? '';

    // Check if an answer is provided
    if (answer.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select or enter an answer.')),
      );
      return;
    }

    // Add the current answer to the list
    List<Map<String, String>> answers = [];
    answers.add({
      'question': widget.questions[currentQuestionIndex]['question'],
      'answer': answer,
    });
    // If it's the last question, submit the answers
    if (currentQuestionIndex == widget.questions.length-1) {
      _submitAnswers();
      return;
    }

    // Move to the next question
    setState(() {
      selectedOption = null;
      customController.clear();
      currentQuestionIndex++;
    });
  }

  int currentQuestionIndex = 0;
  Map<String, dynamic> answers = {};
  String? selectedOption;
  TextEditingController customController = TextEditingController();

  List<Map<String, dynamic>> get questions => widget.questions;

  Future<void> _submitAnswers() async {
    setState(() {
      isSubmitting = true;
    });

    String submitApiUrl = '$baseUrl/focusmint/submit-answers';

    try {
      final response = await http.post(
        Uri.parse(submitApiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': bearerToken
        },
        body: json.encode({
          'goal': widget.goalText,
          'answers': answers,
        }),
      );

      if (response.statusCode == 200) {
        Map<String, dynamic> data = json.decode(response.body);
        if(!data['success']){
          print("Failed from server");
          return;
        }
        data = data['data'];
        if (data['status'] == 'need_more_info') {
          // If more info is needed, show the next set of questions
          setState(() {
            selectedOption = null;
            widget.questions.addAll(List<Map<String, dynamic>>.from(data['follow_up_questions']));
            isSubmitting = false;
            customController.clear();
            currentQuestionIndex++;
          });
        } else {
          // Done, show final screen or summary
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => FinalSummaryScreen(
                summary: data['summary'],
              ),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Submission failed.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('⚠️ Error submitting answers: $e')),
      );
    } finally {
      setState(() {
        isSubmitting = false;
      });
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
              onPressed: _nextQuestion, // ✅ this is the working function
              child: Text(currentQuestionIndex == widget.questions.length - 1
                  ? 'Submit'
                  : 'Next'),
            ),

          ],
        ),
      ),
    );
  }
}


