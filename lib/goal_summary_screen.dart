import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class GoalSummaryScreen extends StatefulWidget {
  final Map<String, dynamic> summaryData;

  const GoalSummaryScreen({Key? key, required this.summaryData}) : super(key: key);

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

    // Final data to send
    Map<String, dynamic> submission = {
      "summary": widget.summaryData,
      "additional_info": _additionalInfoController.text,
    };

    try {
      final response = await http.post(
        Uri.parse('http://192.168.1.10:1337/focusmint/submit-summary'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(submission),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Summary submitted successfully!")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to submit summary")),
        );
      }
    } catch (e) {
      print(e);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error submitting")),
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
          Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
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
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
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
                  : ElevatedButton(
                onPressed: _submitSummary,
                child: Text("Submit Summary"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
