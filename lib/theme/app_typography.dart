import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/app_colors.dart';

class AppTypography {
  static TextStyle get h1 => GoogleFonts.inter(
        fontSize: 28.0,
        fontWeight: FontWeight.bold,
        color: AppColors.primaryText,
      );

  static TextStyle get h2 => GoogleFonts.inter(
        fontSize: 22.0,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryText,
      );

  static TextStyle get h3 => GoogleFonts.inter(
        fontSize: 18.0,
        fontWeight: FontWeight.w600,
        color: AppColors.primaryText,
      );

  static TextStyle get subtitle1 => GoogleFonts.inter(
        fontSize: 16.0,
        fontWeight: FontWeight.w600,
        color: AppColors.primaryText,
      );

  static TextStyle get subtitle2 => GoogleFonts.inter(
        fontSize: 14.0,
        fontWeight: FontWeight.w500,
        color: AppColors.secondaryText,
      );

  static TextStyle get body1 => GoogleFonts.inter(
        fontSize: 14.0,
        fontWeight: FontWeight.normal,
        color: AppColors.primaryText,
      );

  static TextStyle get body2 => GoogleFonts.inter(
        fontSize: 12.0,
        fontWeight: FontWeight.normal,
        color: AppColors.secondaryText,
      );

  static TextStyle get button => GoogleFonts.inter(
        fontSize: 14.0,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      );

  static TextStyle get caption => GoogleFonts.inter(
        fontSize: 11.0,
        fontWeight: FontWeight.w400,
        color: AppColors.secondaryText,
      );
}
