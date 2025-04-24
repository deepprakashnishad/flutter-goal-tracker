import 'package:flutter/material.dart';
import 'package:goal_tracker/splash_screen.dart';
import 'package:goal_tracker/theme.dart';
import 'package:goal_tracker/utils/app_config.dart';
import 'package:provider/provider.dart';
import 'loading_provider.dart';

void main() {
    runApp(
      MultiProvider(providers: [
          ChangeNotifierProvider(create: (_) => LoadingProvider()),
        ],
        child: GoalTrackerApp()
      ),

    );
  }

class GoalTrackerApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appName,
      theme: goalTrackerTheme,
      home: SplashScreen(),
    );
  }
}
