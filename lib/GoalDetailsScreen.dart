import 'package:flutter/material.dart';

class GoalDetailsScreen extends StatelessWidget {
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6),
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          elevation: 2,
          child: ExpansionTile(
            title: Text(task["title"]),
            subtitle: Text("Est. Time: ${task["estimated_time_hrs"]} hrs, Priority: ${task["priority"]}"),
            children: _buildSubTasks(task["subtasks"]),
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
        subtitle: Text("Time: ${subtask["estimated_time_hrs"]} hrs | Priority: ${subtask["priority"]}"),
      );
    }).toList();
  }
}
