import 'package:flutter/material.dart';

/// All colours used in Sportify live in one place.
/// Changing a value here updates the whole app.
class AppColors {
  // Private constructor: this class only holds constants and is never created.
  AppColors._();

  // Backgrounds (very dark navy, like a night stadium).
  static const Color background = Color(0xFF070B14);
  static const Color surface = Color(0xFF0F1626);
  static const Color card = Color(0xFF161F33);

  // Accent colours (electric green + electric blue).
  static const Color accent = Color(0xFF00E676);
  static const Color accentDark = Color(0xFF00B85C);
  static const Color secondaryAccent = Color(0xFF00B4FF);

  // Text colours.
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFF9CA3AF);
  static const Color textMuted = Color(0xFF6B7280);

  // Other UI colours.
  static const Color divider = Color(0xFF1F2A40);
  static const Color error = Color(0xFFFF5252);

  /// Gradient used for the logo, avatar and highlighted elements.
  static const LinearGradient accentGradient = LinearGradient(
    colors: [accent, secondaryAccent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
