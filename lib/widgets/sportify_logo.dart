import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// The custom Sportify logo: a glowing gradient circle with a play icon
/// and a small football badge. Drawn entirely with Flutter widgets, so no
/// image file is needed.
///
/// StatelessWidget: it only depends on [size] and never changes by itself.
class SportifyLogo extends StatelessWidget {
  final double size;

  const SportifyLogo({super.key, this.size = 96});

  @override
  Widget build(BuildContext context) {
    // SizedBox gives the Stack a fixed size.
    return SizedBox(
      width: size,
      height: size,
      // Stack places widgets on top of each other.
      child: Stack(
        children: [
          // Main gradient circle with a soft glow.
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.accentGradient,
              boxShadow: [
                BoxShadow(
                  color: AppColors.accent.withValues(alpha: 0.45),
                  blurRadius: size * 0.35,
                  spreadRadius: size * 0.02,
                ),
              ],
            ),
            child: Icon(
              Icons.play_arrow_rounded,
              color: AppColors.background,
              size: size * 0.62,
            ),
          ),
          // Small football badge in the bottom-right corner.
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.all(size * 0.04),
              decoration: const BoxDecoration(
                color: AppColors.background,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.sports_soccer,
                color: AppColors.accent,
                size: size * 0.26,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The word "SPORTIFY" with the "IFY" part in the accent colour.
class SportifyWordmark extends StatelessWidget {
  final double fontSize;

  const SportifyWordmark({super.key, this.fontSize = 22});

  @override
  Widget build(BuildContext context) {
    final TextStyle baseStyle = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w900,
      letterSpacing: fontSize * 0.12,
      color: AppColors.textPrimary,
    );
    // Text.rich lets one Text widget use several styles.
    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: const [
          TextSpan(text: 'SPORT'),
          TextSpan(
            text: 'IFY',
            style: TextStyle(color: AppColors.accent),
          ),
        ],
      ),
    );
  }
}
