import 'package:flutter/material.dart';

class AppColors {
  // Primary Palette matching Reference Image & Prompt (Purple/Indigo SaaS Theme)
  static const Color primaryPurple = Color(0xFF6D28D9);
  static const Color secondaryPurple = Color(0xFF7C3AED);
  static const Color darkIndigo = Color(0xFF312E81);
  static const Color sidebarBackground = Color(0xFF171B49);
  static const Color background = Color(0xFFF5F7FC);
  static const Color cardBackground = Color(0xFFFFFFFF);

  // Typography Colors
  static const Color primaryText = Color(0xFF111827);
  static const Color secondaryText = Color(0xFF64748B);
  static const Color border = Color(0xFFE2E8F0);

  // Financial Indicator Colors
  static const Color income = Color(0xFF16A34A);
  static const Color expense = Color(0xFFDC2626);
  static const Color budgetWarning = Color(0xFFF59E0B);
  static const Color information = Color(0xFF2563EB);

  // Gradient definitions
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryPurple, secondaryPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient splashGradient = LinearGradient(
    colors: [primaryPurple, darkIndigo],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
