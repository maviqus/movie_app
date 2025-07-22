import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:movie_app/modules/auth/services/firebase_auth_service.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movie_app/core/widgets/button_logo_widget.dart';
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
              'Let’s you in',
              style: GoogleFonts.urbanist(
                fontWeight: FontWeight.w700,
                fontSize: 48,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 30.25.h),

            ButtonLogoWidget(
              logo: Image.asset(
                'assets/images/Facebook_Logo_(2019).png.webp',
                height: 24,
              ),
              text: 'Continue with Facebook',
              height: 60,
              onTap: () {},
            ),
            SizedBox(height: 16.h),

            ButtonLogoWidget(
              logo: Image.asset(
                'assets/images/Google__G__logo.svg.png',
                height: 24,
              ),
              text: 'Continue with Google',
              height: 60,
              onTap: () async {
                final authService = FirebaseAuthService();
                final result = await authService.signInWithGoogle();
                if (result != null) {
                  Navigator.pushNamed(context, RouterName.home);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Google sign-in failed')),
                  );
                }
              },
            ),
            SizedBox(height: 16.h),

            ButtonLogoWidget(
              logo: Image.asset('assets/images/applte.png', height: 24),
              text: 'Continue with Apple',
              height: 60,
              onTap: () {},
            ),
            SizedBox(height: 24.h),
            Row(
              children: [
                Expanded(
                  child: Divider(
                    color: Colors.grey,
                    thickness: 1,
                    endIndent: 16,
                  ),
                ),
                Text(
                  "or",
                  style: GoogleFonts.urbanist(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                  ),
                ),
                Expanded(
                  child: Divider(color: Colors.grey, thickness: 1, indent: 16),
                ),
              ],
            ),
            SizedBox(height: 24.h),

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
            SizedBox(height: 30.25.h),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Don’t have an account?',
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
