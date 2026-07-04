import 'package:flutter/material.dart';

/// Premium dark palette for the Todo module UI.
abstract final class AppPalette {
  static const Color primary = Color(0xFFFF6B4A);
  static const Color primaryDark = Color(0xFFE85A3A);
  static const Color accent = Color(0xFF2DD4BF);
  static const Color surface = Color(0xFF0B1220);
  static const Color surfaceElevated = Color(0xFF141C2E);
  static const Color cardLight = Color(0xFF1A2336);
  static const Color cardBorder = Color(0xFF2A3548);
  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E293B), Color(0xFF0F172A), Color(0xFF134E4A)],
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B1220), Color(0xFF111827), Color(0xFF0F172A)],
  );

  static const LinearGradient accentGlow = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, Color(0xFFFF8F6B)],
  );

  static Color priorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return const Color(0xFFFF5C7A);
      case 'medium':
        return const Color(0xFFFFB020);
      case 'low':
        return accent;
      default:
        return textSecondary;
    }
  }
}
