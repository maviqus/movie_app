import 'package:flutter/material.dart';
import 'package:movie_app/modules/welcome_code/screens/providers/welcome_provider.dart';
import 'package:movie_app/modules/welcome_code/screens/welcome_screen.dart';
import 'package:provider/provider.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => WelcomeProvider(),
      child: WelcomeScreen(),
    );
  }
}
