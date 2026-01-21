import 'package:flutter/material.dart';

class AppColors {
  // Primary colors
  static const Color primaryBlue = Color(0xFF1E3C72);
  static const Color primaryBlueLight = Color(0xFF2A5298);
  static const Color accentTeal = Color(0xFF009688);
  
  // Background colors
  static const Color backgroundLight = Color(0xFFF5F5F5);
  static const Color cardBackground = Colors.white;
  
  // Status colors
  static Color successGreen = Colors.green.shade400;
  static Color warningOrange = Colors.orange.shade400;
  static Color errorRed = Colors.red.shade400;
  static Color infoBlue = Colors.blue.shade400;
  
  // GPA colors (based on grade thresholds)
  static Color getGPAColor(double gpa) {
    if (gpa >= 3.5) return Colors.green.shade400;
    if (gpa >= 3.0) return Colors.blue.shade400;
    if (gpa >= 2.5) return Colors.orange.shade400;
    return Colors.red.shade400;
  }
  
  // Progress colors (based on percentage)
  static Color getProgressColor(double percent) {
    if (percent >= 80) return Colors.green;
    if (percent >= 60) return Colors.blue;
    if (percent >= 40) return Colors.orange;
    return Colors.red;
  }
}