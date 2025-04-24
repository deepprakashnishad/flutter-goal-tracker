import 'package:flutter/material.dart';
import 'package:goal_tracker/components/gradient_appbar.dart';
import 'package:goal_tracker/components/gradient_scaffold.dart';
import 'package:goal_tracker/utils/app_config.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'goal_summary_screen.dart';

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
  String? selectedOption;
  TextEditingController customController = TextEditingController();
  bool isSubmitting = false;

  List<Map<String, dynamic>> answers = [];

  void _nextQuestion() {
    String answer = selectedOption == 'Custom'
        ? customController.text.trim()
        : selectedOption ?? '';

    if (answer.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('⚠️ Please select or enter an answer.')),
      );
      return;
    }

    answers.add({
      'question': widget.questions[currentQuestionIndex]['question'],
      'answer': answer,
    });

    if (currentQuestionIndex == widget.questions.length - 1) {
      _submitAnswers();
    } else {
      setState(() {
        selectedOption = null;
        customController.clear();
        currentQuestionIndex++;
      });
    }
  }

  Future<void> _submitAnswers() async {
    setState(() {
      isSubmitting = true;
    });

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/focusmint/submit-answers'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': bearerToken,
        },
        body: json.encode({
          'goal': widget.goalText,
          'answers': answers,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (!data['success']) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('❌ Server rejected the request.')),
          );
          return;
        }

        final result = data['data'];
        if (result['status'] == 'need_more_info') {
          setState(() {
            widget.questions.addAll(List<Map<String, dynamic>>.from(result['follow_up_questions']));
            selectedOption = null;
            customController.clear();
            currentQuestionIndex++;
            isSubmitting = false;
          });
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => GoalSummaryScreen(
                  summaryData: result ['summary']// You can send real data here if needed
              ),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Failed to submit answers.')),
        );
      }
    } catch (e) {
      print(e);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('⚠️ Error: $e')),
      );
    } finally {
      setState(() {
        isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.questions[currentQuestionIndex];
    final options = List<String>.from(current['options']);

    return GradientScaffold(
      appBar: GradientAppBar(title: 'Answer AI Questions'),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return isSubmitting
                ? Center(child: CircularProgressIndicator())
                : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "🎯 Goal: ${widget.goalText}",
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
                        hintText: 'Type your custom answer...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 10),
                  ],

                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _nextQuestion,
                    child: Text(currentQuestionIndex == widget.questions.length - 1
                        ? 'Submit'
                        : 'Next'),
                  ),
                ],
              ),
            );
          },
        ),
      )
    );
  }
}