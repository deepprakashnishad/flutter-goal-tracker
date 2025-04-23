import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/calendar/v3.dart' as calendar;
import 'package:http/http.dart' as http;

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

class GoalDetailsScreen extends StatefulWidget {
  @override
  _GoalDetailsScreenState createState() => _GoalDetailsScreenState();
}

class _GoalDetailsScreenState extends State<GoalDetailsScreen> {
  final Map<String, dynamic> goalData = {
    "goal": "To become a professional badminton player",
    "timeframe": "Not specified",
    "subgoals": [
      {
        "title": "Improve Badminton Skills",
        "priority": "High",
        "tasks": [
          {
            "title": "Attend Professional Coaching",
            "estimated_time_hrs": 30,
            "priority": "High",
            "dependencies": [],
            "skills_required": ["Badminton skills"],
            "tags": ["Training"],
            "subtasks": [
              {
                "title": "Practice Footwork Drills",
                "estimated_time_hrs": 10,
                "priority": "High",
                "dependencies": ["Attend Professional Coaching"],
                "skills_required": ["Footwork techniques"],
                "tags": ["Training"]
              },
              {
                "title": "Improve Smash Technique",
                "estimated_time_hrs": 8,
                "priority": "Medium",
                "dependencies": ["Attend Professional Coaching"],
                "skills_required": ["Smash technique"],
                "tags": ["Training"]
              },
              {
                "title": "Enhance Serve Accuracy",
                "estimated_time_hrs": 6,
                "priority": "Medium",
                "dependencies": ["Attend Professional Coaching"],
                "skills_required": ["Serve accuracy"],
                "tags": ["Training"]
              }
            ]
          },
          {
            "title": "Participate in Tournaments",
            "estimated_time_hrs": 20,
            "priority": "Medium",
            "dependencies": ["Improve Badminton Skills"],
            "skills_required": ["Match experience"],
            "tags": ["Competition"],
            "subtasks": [
              {
                "title": "Register for Local Tournament",
                "estimated_time_hrs": 2,
                "priority": "High",
                "dependencies": [],
                "skills_required": ["Tournament registration"],
                "tags": ["Competition"]
              },
              {
                "title": "Analyze Tournament Matches",
                "estimated_time_hrs": 8,
                "priority": "Medium",
                "dependencies": ["Register for Local Tournament"],
                "skills_required": ["Match analysis"],
                "tags": ["Competition"]
              },
              {
                "title": "Seek Feedback from Coaches",
                "estimated_time_hrs": 6,
                "priority": "High",
                "dependencies": ["Analyze Tournament Matches"],
                "skills_required": ["Feedback evaluation"],
                "tags": ["Training"]
              }
            ]
          }
        ]
      }
    ]
  };

  String? _selectedTask;
  DateTime? _selectedDate;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Goal Overview"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ListView(
          children: [
            Text(
              goalData["goal"],
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              "Timeframe: ${goalData["timeframe"]}",
              style: TextStyle(fontSize: 16, color: Colors.grey[700]),
            ),
            const SizedBox(height: 20),
            ..._buildSubGoals(goalData["subgoals"]),
            if (_selectedTask != null && _selectedTask!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 20.0),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2101),
                          );
                          if (picked != null) {
                            setState(() => _selectedDate = picked);
                            await addTaskToCalendar(_selectedTask!, picked);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Task scheduled on Google Calendar!")),
                            );
                          }
                        },
                        icon: Icon(Icons.calendar_today),
                        label: Text("Start date for '$_selectedTask'?"),
                      ),
                    ),
                  ],
                ),
              )
          ],
        ),
      ),
    );
  }

  List<Widget> _buildSubGoals(List subgoals) {
    return subgoals.map<Widget>((subgoal) {
      return Card(
        margin: EdgeInsets.symmetric(vertical: 8),
        elevation: 4,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
        child: ExpansionTile(
          title: Text(subgoal["title"], style: TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text("Priority: ${subgoal["priority"]}"),
          children: _buildTasks(subgoal["tasks"]),
        ),
      );
    }).toList();
  }

  List<Widget> _buildTasks(List tasks) {
    return tasks.map<Widget>((task) {
      bool hasDependencies = (task['dependencies'] as List).isNotEmpty;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6),
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          elevation: 2,
          child: ExpansionTile(
            title: Text(task["title"]),
            subtitle: Text(
                "Est. Time: ${task["estimated_time_hrs"]} hrs, Priority: ${task["priority"]}"),
            onExpansionChanged: (expanded) {
              if (expanded) {
                _selectTask(task["title"]); // Task select hone par update karen
              }
            },
            children: [
              ..._buildSubTasks(task["subtasks"]),
              if (hasDependencies)
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 4.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Dependencies:",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.redAccent),
                      ),
                      ...List<Widget>.from((task["dependencies"] as List)
                          .map((dep) => Text("• $dep"))),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(top: 20.0),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2101),
                          );
                          if (picked != null) {
                            setState(() => _selectedDate = picked);
                            await addTaskToCalendar(_selectedTask!, picked);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Task scheduled on Google Calendar!")),
                            );
                          }
                        },
                        icon: Icon(Icons.calendar_today),
                        label: Text("Start date for '$_selectedTask'?"),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  List<Widget> _buildSubTasks(List subtasks) {
    return subtasks.map<Widget>((subtask) {
      return ListTile(
        leading: Icon(Icons.check_circle_outline, color: Colors.deepPurple),
        title: Text(subtask["title"]),
        subtitle: Text(
            "Time: ${subtask["estimated_time_hrs"]} hrs | Priority: ${subtask["priority"]}"),
      );
    }).toList();
  }

  void _selectTask(String taskTitle) {
    setState(() {
      _selectedTask = taskTitle; // Task ka title set karen
    });
  }

  Future<void> addTaskToCalendar(String title, DateTime startDate) async {
    try {
      final account = await _googleSignIn.signIn();
      final authHeaders = await account?.authHeaders;
      if (authHeaders == null) return;

      final client = GoogleAuthClient(authHeaders);
      final calendarApi = calendar.CalendarApi(client);

      final event = calendar.Event(
        summary: title,
        start: calendar.EventDateTime(
            dateTime: startDate, timeZone: 'Asia/Kolkata'),
        end: calendar.EventDateTime(
            dateTime: startDate.add(Duration(hours: 1)),
            timeZone: 'Asia/Kolkata'),
      );

      await calendarApi.events.insert(event, "primary");
    } catch (e) {
      print("Calendar error: $e");
    }
  }
}
