import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:movie_app/core/widgets/button_logo_widget.dart';
import 'package:movie_app/core/widgets/button_text_filled_widget.dart';
import 'package:movie_app/core/widgets/button_text_widget.dart';
import 'package:movie_app/core/widgets/check_box_widget.dart';
import 'package:movie_app/modules/auth/services/firebase_auth_service.dart';
import 'package:movie_app/routers/router_name.dart';

class SignInBlankScreen extends StatefulWidget {
  const SignInBlankScreen({super.key});

  @override
  State<SignInBlankScreen> createState() => _SignInBlankScreenState();
}

class _SignInBlankScreenState extends State<SignInBlankScreen> {
  final FirebaseAuthService _authService = FirebaseAuthService();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handleEmailSignIn() async {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text;
    final password = _passwordController.text;

    setState(() => _isLoading = true);

    try {
      final user = await _authService.signInWithEmail(email, password);
      if (user != null) {
        Navigator.pushReplacementNamed(context, RouterName.home);
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Đăng nhập thất bại.';
      if (e.code == 'user-not-found') {
        errorMessage = 'Người dùng không tồn tại.';
      } else if (e.code == 'wrong-password') {
        errorMessage = 'Mật khẩu không đúng.';
      }
      _showSnackBar(errorMessage);
    } catch (_) {
      _showSnackBar('Có lỗi xảy ra, vui lòng thử lại.');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _handleChangeSignUp() {
    Navigator.pushNamed(context, RouterName.signup);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xff181A20),

      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 100.h),
              Center(
                child: Image.asset(
                  'assets/images/Type=Logo Default, Component=Logo.png',
                ),
              ),
              SizedBox(height: 43.8.h),
              Text(
                'Login to Your Account',
                style: GoogleFonts.urbanist(
                  fontWeight: FontWeight.w700,
                  fontSize: 32.sp,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 27.8.h),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    ButtonTextFilledWidget(
                      controller: _emailController,
                      hintText: 'Email',
                      prefixIcon: const Icon(Icons.email),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Vui lòng nhập email';
                        }
                        if (!value.contains('@')) {
                          return 'Email không hợp lệ';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 24.h),
                    ButtonTextFilledWidget(
                      controller: _passwordController,
                      hintText: 'Password',
                      prefixIcon: const Icon(Icons.lock),
                      isPasswordField: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Vui lòng nhập mật khẩu';
                        }
                        if (value.length < 6) {
                          return 'Mật khẩu ít nhất 6 ký tự';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CheckboxWidget(),
                  SizedBox(width: 12.h),
                  Text(
                    'Remember me',
                    style: GoogleFonts.urbanist(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              _isLoading
                  ? const CircularProgressIndicator(color: Color(0xffC1232F))
                  : ButtonTextWidget(
                    text: 'Sign in',
                    color: const Color(0xffC1232F),
                    radius: 100,
                    onTap: _handleEmailSignIn,
                  ),
              SizedBox(height: 24.h),
              Text(
                'Forgot the password?',
                style: GoogleFonts.urbanist(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xffE21221),
                ),
              ),
              SizedBox(height: 27.8.h),
              Row(
                children: [
                  const Expanded(
                    child: Divider(
                      color: Colors.grey,
                      thickness: 1,
                      endIndent: 16,
                    ),
                  ),
                  Text(
                    "or continue with",
                    style: GoogleFonts.urbanist(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 18.sp,
                    ),
                  ),
                  const Expanded(
                    child: Divider(
                      color: Colors.grey,
                      thickness: 1,
                      indent: 16,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ButtonLogoWidget(
                    width: 88,
                    onTap: () {},
                    logo: Image.asset(
                      'assets/images/Facebook_Logo_(2019).png.webp',
                      height: 24,
                    ),
                    height: 60,
                    borderRadius: 16,
                  ),
                  ButtonLogoWidget(
                    width: 88,
                    onTap: () async {
                      final user = await _authService.signInWithGoogle();
                      if (user != null) {
                        Navigator.pushReplacementNamed(
                          context,
                          RouterName.home,
                        );
                      } else {
                        _showSnackBar('Đăng nhập Google thất bại');
                      }
                    },
                    logo: Image.asset(
                      'assets/images/Google__G__logo.svg.png',
                      height: 24,
                    ),
                    height: 60,
                    borderRadius: 16,
                  ),
                  ButtonLogoWidget(
                    width: 88,
                    onTap: () {},
                    logo: Image.asset('assets/images/applte.png', height: 24),
                    height: 60,
                    borderRadius: 16,
                  ),
                ],
              ),
              SizedBox(height: 27.8.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Already have an account?',
                    style: GoogleFonts.urbanist(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  GestureDetector(
                    onTap: _handleChangeSignUp,
                    child: Text(
                      'Sign up',
                      style: GoogleFonts.urbanist(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xffe21221),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
