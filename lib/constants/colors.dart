import 'package:flutter/material.dart';

class AppColors {
  static const Color gradientStart = Colors.blue; // light red
  static const Color gradientEnd = Colors.red;   // dark red

  static const LinearGradient appBarGradient = LinearGradient(
    colors: [gradientStart, gradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}