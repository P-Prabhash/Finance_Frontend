import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import 'app_typography.dart';
import 'component_theme.dart';

ThemeData get lightThemeData => ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: AppColors.primaryPurple,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primaryPurple,
        secondary: AppColors.secondaryPurple,
        surface: AppColors.cardBackground,
        error: AppColors.expense,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.primaryText,
        onError: Colors.white,
      ),
      elevatedButtonTheme: ComponentTheme.elevatedButtonTheme,
      inputDecorationTheme: ComponentTheme.inputDecorationTheme,
      cardTheme: ComponentTheme.cardTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        iconTheme: const IconThemeData(color: AppColors.primaryText),
        titleTextStyle: AppTypography.h3,
      ),
      dividerColor: AppColors.border,
    );
