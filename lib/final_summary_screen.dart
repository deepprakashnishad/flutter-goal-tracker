import 'package:flutter/material.dart';
import 'final_summary_screen.dart';

class FinalSummaryScreen extends StatelessWidget {
  final Map<String, dynamic> summary;

  const FinalSummaryScreen({Key? key, required this.summary}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Goal Summary")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Text("🎯 Goal:", style: TextStyle(fontWeight: FontWeight.bold)),
            Text(summary['goal'] ?? 'N/A'),
            SizedBox(height: 16),
            Text("🧠 Context:", style: TextStyle(fontWeight: FontWeight.bold)),
            Text(summary['context'] ?? 'N/A'),
            SizedBox(height: 16),
            Text("🚧 Constraints:", style: TextStyle(fontWeight: FontWeight.bold)),
            Text(summary['constraints'] ?? 'N/A'),
            SizedBox(height: 16),
            Text("⚙️ Preferences:", style: TextStyle(fontWeight: FontWeight.bold)),
            Text(summary['preferences'] ?? 'N/A'),
            SizedBox(height: 16),
            Text("🔥 Motivation:", style: TextStyle(fontWeight: FontWeight.bold)),
            Text(summary['motivation'] ?? 'N/A'),
          ],
        ),
      ),
    );
  }
}
