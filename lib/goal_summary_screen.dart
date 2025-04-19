import 'package:flutter/material.dart';
import 'package:goal_tracker/utils/app_config.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:goal_tracker/GoalDetailsScreen.dart';

class GoalSummaryScreen extends StatefulWidget {
  final Map<String, dynamic> summaryData;

  const GoalSummaryScreen({
    Key? key,
    required this.summaryData,
  }) : super(key: key); // ✅ Constructor now correct

  @override
  State<GoalSummaryScreen> createState() => _GoalSummaryScreenState();
}

class _GoalSummaryScreenState extends State<GoalSummaryScreen> {
  final TextEditingController _additionalInfoController = TextEditingController();
  bool _isSubmitting = false;

  Future<void> _submitSummary() async {
    setState(() {
      _isSubmitting = true;
    });

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/focusmint/goal-planner'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': bearerToken,
        },
        body: json.encode({
          'goal': widget.summaryData['goal'],
          'summary': widget.summaryData,
          'additional_info': _additionalInfoController.text,
        }),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("✅ Summary submitted successfully!")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ Failed to submit summary")),
        );
      }
    } catch (e) {
      print("Submission error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("⚠️ Error submitting summary")),
      );
    }

    setState(() {
      _isSubmitting = false;
    });
  }

  Widget _buildSummaryTile(String title, String content) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          SizedBox(height: 4),
          Text(content),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.summaryData;

    return Scaffold(
      appBar: AppBar(
        title: Text("Goal Summary"),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSummaryTile("🎯 Goal", summary["goal"] ?? ""),
              _buildSummaryTile("📚 Context", summary["context"] ?? ""),
              _buildSummaryTile("🚧 Constraints", summary["constraints"] ?? ""),
              _buildSummaryTile("💡 Preferences", summary["preferences"] ?? ""),
              _buildSummaryTile("🔥 Motivation", summary["motivation"] ?? ""),

              SizedBox(height: 20),

              Text("Add Additional Info:", style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              TextField(
                controller: _additionalInfoController,
                maxLines: 3,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "Type any extra info here...",
                ),
              ),

              SizedBox(height: 20),
              _isSubmitting
                  ? Center(child: CircularProgressIndicator())
                  : Column(
                children: [
                  ElevatedButton(
                    onPressed: _submitSummary,
                    child: Text("Submit Summary"),
                  ),
                  SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => GoalDetailsScreen()),
                      );
                    },
                    child: Text("View Goal Details"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
