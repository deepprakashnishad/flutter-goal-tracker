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
  }) : super(key: key);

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

  Widget _buildSummaryTile(String title, String content, IconData icon, Color iconColor) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(content, style: TextStyle(fontSize: 14)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.summaryData;

    return Scaffold(
      appBar: AppBar(
        title: Text("📝 Goal Summary"),
        backgroundColor: Colors.teal,
      ),
      body: SafeArea(
        child: Container(
          color: Colors.grey[100],
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSummaryTile("Goal", summary["goal"] ?? "", Icons.flag, Colors.teal),
                _buildSummaryTile("Context", summary["context"] ?? "", Icons.info_outline, Colors.indigo),
                _buildSummaryTile("Constraints", summary["constraints"] ?? "", Icons.warning_amber_outlined, Colors.deepOrange),
                _buildSummaryTile("Preferences", summary["preferences"] ?? "", Icons.settings, Colors.deepPurple),
                _buildSummaryTile("Motivation", summary["motivation"] ?? "", Icons.local_fire_department, Colors.redAccent),

                const SizedBox(height: 20),

                Text("Add Additional Info:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                TextField(
                  controller: _additionalInfoController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: "Type any extra info here...",
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: EdgeInsets.all(16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                _isSubmitting
                    ? Center(child: CircularProgressIndicator())
                    : Column(
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        minimumSize: Size(double.infinity, 50),
                        backgroundColor: Color(0xFFFFF5E1), // Beach sand tone
                        foregroundColor: Colors.brown[800], // Text & icon color
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _submitSummary,
                      icon: Icon(Icons.send),
                      label: Text("Submit Summary"),
                    ),

                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        minimumSize: Size(double.infinity, 50),
                        backgroundColor: Colors.lightBlueAccent[100],
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => GoalDetailsScreen()),
                        );
                      },
                      icon: Icon(Icons.visibility),
                      label: Text("View Goal Details"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
