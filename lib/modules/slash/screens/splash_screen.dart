import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:movie_app/routers/router_name.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(Duration(seconds: 1), () {
      Navigator.pushNamed(context, RouterName.welcome);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xff181A20),

      body: Column(
        children: [
          SizedBox(height: 374.33.h),

          Center(
            child: Image.asset(
              'assets/images/Type=Logo Default, Component=Logo.png',
            ),
          ),
          SizedBox(height: 211.33.h),
          Center(
            child: LoadingAnimationWidget.hexagonDots(
              color: Colors.redAccent,
              size: 100,
            ),
          ),
        ],
      ),
    );
  }
}
