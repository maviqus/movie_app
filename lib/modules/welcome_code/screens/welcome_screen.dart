import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:movie_app/core/widgets/button_text_widget.dart';
import 'package:movie_app/routers/router_name.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void handleChangePage(context) {
    Navigator.pushNamed(context, RouterName.lestCode, arguments: "duy");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xff181A20),
      extendBodyBehindAppBar: true,

      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/images/Auto Layout Horizontal.png'),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                'Welcome to Mova',
                style: GoogleFonts.urbanist(
                  fontSize: 40.sp,
                  fontWeight: FontWeight.w700,
                  color: Color(0xffFFFFFF),
                ),
              ),
              SizedBox(height: 24.h),
              Text(
                'The best movie streaming app of the century to make your days great!',
                textAlign: TextAlign.center,
                style: GoogleFonts.urbanist(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w500,
                  color: Color(0xffFFFFFF),
                ),
              ),
              SizedBox(height: 24.h),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (index) {
                  bool ischose = index == 0;
                  return Container(
                    width: ischose ? 32.w : 8.w,
                    height: 8.h,
                    margin: EdgeInsets.only(right: 6.w),
                    decoration: BoxDecoration(
                      color:
                          ischose
                              ? const Color(0xffE21221)
                              : const Color(0xffE0E0E0),
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  );
                }),
              ),
              SizedBox(height: 24.h),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ButtonTextWidget(
                  text: 'Get Started',
                  textStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: Color(0xffFFFFFF),
                  ),
                  color: Color(0xffE21221),
                  radius: 100,
                  onTap: () => handleChangePage(context),
                ),
              ),
              SizedBox(height: 36.h),
            ],
          ),
        ],
      ),
    );
  }
}
