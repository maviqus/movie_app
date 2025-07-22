import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ButtonTextWidget extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final Color color;
  final double radius;
  final TextStyle? textStyle;
  final double? height;
  final double? width;
  final Color? borderColor;
  final double? borderWidth;

  const ButtonTextWidget({
    super.key,
    required this.text,
    this.onTap,
    this.color = Colors.redAccent,
    this.radius = 8.0,
    this.textStyle,
    this.height = 56.0,
    this.width,
    this.borderColor,
    this.borderWidth,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
            side:
                borderColor != null
                    ? BorderSide(color: borderColor!, width: borderWidth ?? 1.0)
                    : BorderSide.none,
          ),
        ),
        child: Text(
          text,
          style:
              textStyle ??
              GoogleFonts.urbanist(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
        ),
      ),
    );
  }
}
