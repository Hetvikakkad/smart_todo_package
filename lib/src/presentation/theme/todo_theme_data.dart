import 'package:flutter/material.dart';

import 'app_palette.dart';

/// Theme customization for the Todo module UI.
class TodoThemeData {
  const TodoThemeData({
    this.primaryColor,
    this.cardRadius = 16.0,
    this.cardElevation = 0.0,
    this.addButtonStyle,
    this.titleTextStyle,
    this.subtitleTextStyle,
    this.scaffoldBackgroundColor,
    this.appBarBackgroundColor,
    this.appBarForegroundColor,
  });

  final Color? primaryColor;
  final double cardRadius;
  final double cardElevation;
  final ButtonStyle? addButtonStyle;
  final TextStyle? titleTextStyle;
  final TextStyle? subtitleTextStyle;
  final Color? scaffoldBackgroundColor;
  final Color? appBarBackgroundColor;
  final Color? appBarForegroundColor;

  ThemeData mergeWith(ThemeData base) {
    final primary = primaryColor ?? AppPalette.primary;
    return base.copyWith(
      colorScheme: base.colorScheme.copyWith(
        primary: primary,
        secondary: AppPalette.accent,
      ),
      scaffoldBackgroundColor:
          scaffoldBackgroundColor ?? AppPalette.surface,
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: appBarBackgroundColor ?? primary,
        foregroundColor: appBarForegroundColor ?? Colors.white,
        elevation: 0,
      ),
      textTheme: base.textTheme.copyWith(
        titleMedium: titleTextStyle ??
            base.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppPalette.textPrimary,
            ),
        bodyMedium: subtitleTextStyle ??
            base.textTheme.bodyMedium?.copyWith(
              color: AppPalette.textSecondary,
            ),
      ),
      cardTheme: base.cardTheme.copyWith(
        elevation: cardElevation,
        color: AppPalette.cardLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
      ),
      floatingActionButtonTheme: base.floatingActionButtonTheme.copyWith(
        backgroundColor: primary,
        foregroundColor: Colors.white,
      ),
    );
  }
}
