import 'package:flutter/material.dart';

bool isMobile(context) {
  double size = MediaQuery.sizeOf(context).width;
  return size <= 500.0;
}
