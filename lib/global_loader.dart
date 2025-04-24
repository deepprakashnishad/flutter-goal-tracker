import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'loading_provider.dart';

class GlobalLoader extends StatelessWidget {
  final Widget child;

  GlobalLoader({required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (context.watch<LoadingProvider>().isLoading)
          Container(
            color: Colors.black54,
            child: Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          ),
      ],
    );
  }
}
