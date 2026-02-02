import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ButtonTextFilledWidget extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final Icon prefixIcon;
  final bool isPasswordField;
  final String? Function(String?)? validator;
  final void Function(String)? onFieldSubmitted;

  const ButtonTextFilledWidget({
    super.key,
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.isPasswordField = false,
    this.validator,
    this.onFieldSubmitted,
  });

  @override
  State<ButtonTextFilledWidget> createState() => _ButtonTextFilledWidgetState();
}

class _ButtonTextFilledWidgetState extends State<ButtonTextFilledWidget> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: widget.isPasswordField ? _obscureText : false,
      style: GoogleFonts.urbanist(color: Colors.white),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xff252836),
        hintText: widget.hintText,
        hintStyle: GoogleFonts.urbanist(color: Colors.grey),
        prefixIcon: widget.prefixIcon,
        prefixIconColor: Colors.grey,
        suffixIcon:
            widget.isPasswordField
                ? IconButton(
                  icon: Icon(
                    _obscureText ? Icons.visibility_off : Icons.visibility,
                    color: Colors.grey,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureText = !_obscureText;
                    });
                  },
                )
                : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        errorStyle: GoogleFonts.urbanist(color: Colors.redAccent),
      ),
      validator: widget.validator,
      onFieldSubmitted: widget.onFieldSubmitted,
    );
  }
}
