import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movie_app/core/widgets/button_text_widget.dart';
import 'package:movie_app/routers/router_name.dart';

class LetsYouInScreen extends StatelessWidget {
  const LetsYouInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void handleSignIn() {
      Navigator.pushNamed(context, RouterName.login);
    }

    void handleSignUp() {
      Navigator.pushNamed(context, RouterName.signup);
    }

    void handleContinueAsGuest() {
      Navigator.pushReplacementNamed(context, RouterName.home);
    }

    return Scaffold(
      backgroundColor: const Color(0xff181A20),
      extendBodyBehindAppBar: true,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset('assets/images/Frame (1).png'),
            SizedBox(height: 30.25.h),
            Text(
              "Let's you in",
              style: GoogleFonts.urbanist(
                fontWeight: FontWeight.w700,
                fontSize: 48,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 48.h),

            ButtonTextWidget(
              text: 'Sign in with password',
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
              color: const Color(0xffE21221),
              radius: 100,
              onTap: handleSignIn,
            ),
            SizedBox(height: 16.h),

            ButtonTextWidget(
              text: 'Continue as Guest',
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
              color: Colors.transparent,
              borderColor: const Color(0xffE21221),
              radius: 100,
              onTap: handleContinueAsGuest,
            ),
            SizedBox(height: 30.25.h),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Don't have an account?",
                  style: GoogleFonts.urbanist(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: 8.w),
                GestureDetector(
                  onTap: handleSignUp,
                  child: Text(
                    'Sign up',
                    style: GoogleFonts.urbanist(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: Color(0xffe21221),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 48.h),
          ],
        ),
      ),
    );
  }
}
