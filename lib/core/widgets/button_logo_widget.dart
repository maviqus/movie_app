import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ButtonLogoWidget extends StatelessWidget {
  final Widget logo;
  final String? text;
  final VoidCallback? onTap;
  final double height;
  final double? width;
  final Color color;
  final Color? borderColor;
  final double? borderWidth;
  final double borderRadius;
  final TextStyle? textStyle;

  const ButtonLogoWidget({
    super.key,
    required this.logo,
    this.text,
    this.onTap,
    this.height = 56.0,
    this.width,
    this.color = Colors.transparent,
    this.borderColor,
    this.borderWidth,
    this.borderRadius = 8.0,
    this.textStyle,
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
          surfaceTintColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            side:
                borderColor != null
                    ? BorderSide(color: borderColor!, width: borderWidth ?? 1.0)
                    : BorderSide.none,
          ),
          padding: EdgeInsets.zero,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            logo,
            if (text != null) ...[
              const SizedBox(width: 12),
              Text(
                text!,
                style:
                    textStyle ??
                    GoogleFonts.urbanist(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
