import 'package:flutter/material.dart';

class ErrorScreen extends StatelessWidget {
  const ErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Center(
            child: Text(
              '404',
              style: TextStyle(fontSize: 50, color: Colors.red),
            ),
          ),
          SizedBox(height: 50),
        ],
      ),
    );
  }
}
