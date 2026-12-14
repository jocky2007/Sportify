import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../data/sport_categories.dart';
import '../models/sport_category.dart';
import '../models/video_model.dart';
import 'network_thumbnail.dart';

/// A reusable card that displays one highlight video.
///
/// Two layouts:
///  - large (default): big thumbnail on top, used in the Home grid.
///  - compact: small thumbnail on the left, used in lists
///    (Sports, Search and Related Videos).
///
/// The card does not decide what happens on tap; the parent passes an
/// [onTap] callback. This keeps the widget reusable.
class VideoCard extends StatelessWidget {
  final VideoModel video;
  final VoidCallback onTap;
  final bool isCompact;

  const VideoCard({
    super.key,
    required this.video,
    required this.onTap,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    final SportCategory sport = categoryByName(video.category);

    // Material + InkWell gives the ripple effect when the card is tapped.
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: isCompact ? _buildCompact(sport) : _buildLarge(sport),
      ),
    );
  }

  /// Large layout: thumbnail on top, details underneath.
  Widget _buildLarge(SportCategory sport) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: _ThumbnailWithOverlay(
            video: video,
            sport: sport,
            playIconSize: 30,
            showCategoryBadge: true,
          ),
        ),
        // Expanded fills the remaining height given by the grid.
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  video.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    height: 1.3,
                  ),
                ),
                const Spacer(),
                _MetaRow(video: video, sport: sport),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Compact layout: thumbnail on the left, details on the right.
  Widget _buildCompact(SportCategory sport) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: _ThumbnailWithOverlay(
                  video: video,
                  sport: sport,
                  playIconSize: 22,
                  showCategoryBadge: false,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Expanded lets the text use all remaining width in the Row.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  video.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  video.channelName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                _MetaRow(video: video, sport: sport),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Thumbnail image with a dark gradient, a play button and badges on top.
/// Demonstrates Stack + Positioned.
class _ThumbnailWithOverlay extends StatelessWidget {
  final VideoModel video;
  final SportCategory sport;
  final double playIconSize;
  final bool showCategoryBadge;

  const _ThumbnailWithOverlay({
    required this.video,
    required this.sport,
    required this.playIconSize,
    required this.showCategoryBadge,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        VideoThumbnail(video: video),
        // Gradient makes the badges readable on bright thumbnails.
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black.withValues(alpha: 0.55),
              ],
            ),
          ),
        ),
        // Play button in the centre.
        Center(
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.9),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.play_arrow_rounded,
              color: AppColors.background,
              size: playIconSize,
            ),
          ),
        ),
        // Duration badge (bottom-right).
        Positioned(
          right: 8,
          bottom: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              video.duration,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        // Category badge (top-left), only on large cards.
        if (showCategoryBadge)
          Positioned(
            left: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: sport.color,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                video.category.toUpperCase(),
                style: const TextStyle(
                  color: AppColors.background,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Row with the sport icon, sport name and duration.
class _MetaRow extends StatelessWidget {
  final VideoModel video;
  final SportCategory sport;

  const _MetaRow({required this.video, required this.sport});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(sport.icon, color: sport.color, size: 15),
        const SizedBox(width: 5),
        // Flexible lets the text shrink (with "...") if space is tight,
        // instead of overflowing.
        Flexible(
          child: Text(
            video.category,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: sport.color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Icon(Icons.schedule, color: AppColors.textMuted, size: 13),
        const SizedBox(width: 3),
        Text(
          video.duration,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
      ],
    );
  }
}
