import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:goal_tracker/components/gradient_appbar.dart';
import 'package:goal_tracker/components/gradient_scaffold.dart';
import 'package:goal_tracker/utils/app_config.dart';
import 'package:http/http.dart' as http;
import 'package:googleapis/calendar/v3.dart' as calendar;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'follow_up_question_screen.dart';
import 'loading_provider.dart';

final _googleSignIn = GoogleSignIn(
  scopes: [calendar.CalendarApi.calendarScope],
);

class GoogleAuthClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _client = http.Client();

  GoogleAuthClient(this._headers);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    return _client.send(request..headers.addAll(_headers));
  }
}

class GoalInputScreen extends StatefulWidget {

  @override
  _GoalInputScreenState createState() => _GoalInputScreenState();
}

class _GoalInputScreenState extends State<GoalInputScreen> {
  final TextEditingController _goalController = TextEditingController();
  final TextEditingController _daysController = TextEditingController();
  final TextEditingController _dailyTimeController = TextEditingController();
  bool _isSubmitting = false;

  void _submitGoal() async {
    final loader = Provider.of<LoadingProvider>(context, listen: false);

    final goalText = _goalController.text.trim();
    String days = _daysController.text.trim();
    String dailyTime = _dailyTimeController.text.trim();

    if (days.isEmpty || dailyTime.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please fill in both fields")),
      );
      return;
    }

    final url = Uri.parse('$baseUrl/focusmint/question-generator');

    try {
      loader.show();

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': bearerToken
        },
        body: json.encode({
          'goal': goalText,
          'days': days,
          'dailyTime': dailyTime
        }),
      );

      if (!context.mounted) return;
      loader.hide();

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final questions = List<Map<String, dynamic>>.from(data['data']['questions']);

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FollowUpQuestionScreen(
              goalText: goalText,
              questions: questions,
            ),
          ),
        );
      } else {
        throw Exception('Failed to get questions');
      }
    } catch (e) {
      if (!context.mounted) return;
      loader.hide();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Something went wrong")),
      );
    }
  }


  /*void _submitGoal() async {
    final goalText = _goalController.text.trim();
    String days = _daysController.text.trim();
    String dailyTime = _dailyTimeController.text.trim();

    if (days.isEmpty || dailyTime.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please fill in both fields")),
      );
      return;
    }

    print("📅 Days to achieve goal: $days");
    print("🕒 Time per day: $dailyTime");

    final url = Uri.parse('$baseUrl/focusmint/question-generator');

    try {
      loader.show();
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': bearerToken
        },
        body: json.encode({
          'goal': goalText,
          'days': days,
          'dailyTime': dailyTime
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final questions = List<Map<String, dynamic>>.from(data['data']['questions']);

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FollowUpQuestionScreen(
              goalText: goalText,
              questions: questions,
            ),
          ),
        );
      } else {
        throw Exception('Failed to get questions');
      }
    } catch (e) {
      print(e);
    }
  }*/

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: const GradientAppBar(title: 'Enter Your Goal'),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Form content
                        const SizedBox(height: 16),
                        const Text('What is your goal?', style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _goalController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            hintText: 'E.g., I want to learn Flutter in 3 months',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          "📅 In how many days do you want to achieve your goal?",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _daysController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            hintText: "e.g. 90",
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          "🕒 How much time can you give each day?",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _dailyTimeController,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            hintText: "e.g. 2 hours",
                          ),
                        ),
                        const Spacer(), // pushes the button to the bottom
                        Center(
                          child: ElevatedButton(
                            onPressed: _submitGoal,
                            child: const Text('Continue'),
                          ),
                        ),
                        const SizedBox(height: 20), // Add some padding at bottom
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

}
