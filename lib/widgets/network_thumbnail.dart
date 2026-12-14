import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../data/sport_categories.dart';
import '../models/video_model.dart';

/// Shows a thumbnail with Image.network and handles loading and errors.
///
/// - loadingBuilder shows a spinner while the image downloads.
/// - errorBuilder shows an icon if there is no internet or the URL is broken,
///   so the app never shows a red error box.
class NetworkThumbnail extends StatelessWidget {
  final String imageUrl;
  final BoxFit fit;

  const NetworkThumbnail({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return Image.network(
      imageUrl,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, loadingProgress) {
        // loadingProgress is null when the image has finished loading.
        if (loadingProgress == null) {
          return child;
        }
        return Container(
          color: AppColors.surface,
          alignment: Alignment.center,
          child: const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.accent,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: AppColors.surface,
          alignment: Alignment.center,
          child: const Icon(
            Icons.broken_image_outlined,
            color: AppColors.textMuted,
            size: 32,
          ),
        );
      },
    );
  }
}

/// Thumbnail of a video: an asset picture ('assets/...'), a web picture, or
/// (when thumbnailUrl is empty) a placeholder with the sport's icon.
class VideoThumbnail extends StatelessWidget {
  final VideoModel video;

  const VideoThumbnail({super.key, required this.video});

  @override
  Widget build(BuildContext context) {
    final String url = video.thumbnailUrl;
    if (url.startsWith('assets/')) {
      return Image.asset(
        url,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stack) => _placeholder(),
      );
    }
    if (url.isEmpty) {
      return _placeholder();
    }
    return NetworkThumbnail(imageUrl: url);
  }

  Widget _placeholder() {
    final sport = categoryByName(video.category);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            sport.color.withValues(alpha: 0.45),
            AppColors.surface,
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Icon(sport.icon,
          color: sport.color.withValues(alpha: 0.7), size: 48),
    );
  }
}
