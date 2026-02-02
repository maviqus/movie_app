import 'package:flutter/material.dart';

bool isMobile(context) {
  double size = MediaQuery.sizeOf(context).width;
  return size <= 500.0;
}

bool isTablet(context) {
  double size = MediaQuery.sizeOf(context).width;
  return size > 500.0 && size <= 1024.0;
}

bool isDesktop(context) {
  double size = MediaQuery.sizeOf(context).width;
  return size > 1024.0;
}
