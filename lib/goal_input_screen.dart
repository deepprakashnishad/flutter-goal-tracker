import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:goal_tracker/utils/app_config.dart';
import 'package:http/http.dart' as http;
import 'package:googleapis/calendar/v3.dart' as calendar;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'follow_up_question_screen.dart';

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

    await addGoalToGoogleCalendar(
      title: "Goal: $goalText",
      description: "Target: $days days | Daily: $dailyTime",
      dateTime: DateTime.now().add(Duration(days: 1)),
    );

    final url = Uri.parse('$baseUrl/focusmint/question-generator');

    try {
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

        // Add goal to Google Calendar
        await addGoalToGoogleCalendar(
          title: "Goal: $goalText",
          description: "Target: $days days | Daily: $dailyTime",
          dateTime: DateTime.now().add(Duration(days: 1)),
        );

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
  }

  Future<void> addGoalToGoogleCalendar({
    required String title,
    required String description,
    required DateTime dateTime,
  }) async {
    try {
      final account = await _googleSignIn.signIn();
      final authHeaders = await account?.authHeaders;

      if (authHeaders == null) {
        print('❌ Missing auth headers');
        return;
      }

      final client = GoogleAuthClient(authHeaders);
      final calendarApi = calendar.CalendarApi(client);

      final event = calendar.Event(
        summary: title,
        description: description,
        start: calendar.EventDateTime(
          dateTime: dateTime,
          timeZone: 'Asia/Kolkata',
        ),
        end: calendar.EventDateTime(
          dateTime: dateTime.add(Duration(hours: 1)),
          timeZone: 'Asia/Kolkata',
        ),
      );

      dynamic response = await calendarApi.events.insert(event, "primary");
      print('✅ Goal added to Google Calendar');
    } catch (e) {
      print("⚠️ Error adding event: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Enter Your Goal'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
              Text(
                "📅 In how many days do you want to achieve your goal?",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              TextField(
                controller: _daysController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "e.g. 90",
                ),
              ),
              SizedBox(height: 24),
              Text(
                "🕒 How much time can you give each day?",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              TextField(
                controller: _dailyTimeController,
                keyboardType: TextInputType.text,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "e.g. 2 hours",
                ),
              ),
              SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  onPressed: _submitGoal,
                  child: Text('Continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
