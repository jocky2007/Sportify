import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../models/video_model.dart';
import 'network_thumbnail.dart';

/// The large promotional banner at the top of the Home screen.
///
/// Uses a Stack: background image -> dark gradient -> text and button.
/// Its height is based on the screen size (MediaQuery), so it looks good on
/// small phones and large tablets.
class FeaturedBanner extends StatelessWidget {
  final VideoModel video;
  final VoidCallback onWatchNow;

  const FeaturedBanner({
    super.key,
    required this.video,
    required this.onWatchNow,
  });

  @override
  Widget build(BuildContext context) {
    // MediaQuery tells us the size of the screen.
    final Size screenSize = MediaQuery.sizeOf(context);
    // 32% of the screen height, but never smaller than 250 or larger than 340.
    final double bannerHeight =
        (screenSize.height * 0.32).clamp(250.0, 340.0).toDouble();
    final bool isWideScreen = screenSize.width > 600;

    return Container(
      height: bannerHeight,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.15),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          VideoThumbnail(video: video),
          // Gradient from left (dark) to right (transparent) so text is
          // readable while the image still shows.
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
                colors: [
                  AppColors.background.withValues(alpha: 0.95),
                  AppColors.background.withValues(alpha: 0.55),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: AppColors.accentGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'FEATURED',
                    style: TextStyle(
                      color: AppColors.background,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  AppConstants.featuredTitle,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: isWideScreen ? 30 : 24,
                    fontWeight: FontWeight.w900,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  AppConstants.featuredSubtitle,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: onWatchNow,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Watch Now'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
