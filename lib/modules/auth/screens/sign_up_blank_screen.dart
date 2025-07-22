import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:movie_app/core/widgets/button_text_filled_widget.dart';
import 'package:movie_app/core/widgets/button_text_widget.dart';
import 'package:movie_app/modules/auth/services/firebase_auth_service.dart';
import 'package:movie_app/routers/router_name.dart';

class SignUpBlankScreen extends StatefulWidget {
  const SignUpBlankScreen({super.key});

  @override
  State<SignUpBlankScreen> createState() => _SignUpBlankScreenState();
}

class _SignUpBlankScreenState extends State<SignUpBlankScreen> {
  final FirebaseAuthService _authService = FirebaseAuthService();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text;
    final password = _passwordController.text;

    setState(() => _isLoading = true);

    try {
      final user = await _authService.signUpWithEmail(email, password);
      if (user != null) {
        if (!mounted) return;
        Navigator.pushNamedAndRemoveUntil(
          context,
          RouterName.home,
          (route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Đăng ký thất bại.';
      if (e.code == 'email-already-in-use') {
        errorMessage = 'Email này đã được sử dụng.';
      } else if (e.code == 'weak-password') {
        errorMessage = 'Mật khẩu quá yếu.';
      }
      _showSnackBar(errorMessage);
    } catch (_) {
      _showSnackBar('Có lỗi xảy ra, vui lòng thử lại.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff181A20),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: 40.h),
            Text(
              'Create your Account',
              style: GoogleFonts.urbanist(
                fontWeight: FontWeight.w700,
                fontSize: 32.sp,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 40.h),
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
                      if (!value.contains('@')) return 'Email không hợp lệ';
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
                        return 'Mật khẩu phải có ít nhất 6 ký tự';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 24.h),
                  ButtonTextFilledWidget(
                    controller: _confirmPasswordController,
                    hintText: 'Confirm Password',
                    prefixIcon: const Icon(Icons.lock),
                    isPasswordField: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Vui lòng xác nhận mật khẩu';
                      }
                      if (value != _passwordController.text) {
                        return 'Mật khẩu không khớp';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 32.h),
            _isLoading
                ? const CircularProgressIndicator(color: Color(0xffC1232F))
                : ButtonTextWidget(
                  text: 'Sign up',
                  color: const Color(0xffC1232F),
                  radius: 100,
                  onTap: _handleSignUp,
                ),
            SizedBox(height: 24.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Already have an account?',
                  style: GoogleFonts.urbanist(color: Colors.white70),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Sign in',
                    style: GoogleFonts.urbanist(color: const Color(0xffE21221)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
