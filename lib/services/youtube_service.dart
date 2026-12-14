import 'package:youtube_player_iframe/youtube_player_iframe.dart';

/// Small helper class for everything related to YouTube.
/// Screens call these methods instead of repeating YouTube settings.
class YoutubeService {
  YoutubeService._();

  /// Creates a YouTube player controller for [videoId].
  ///
  /// The controller is the "remote control" of the player: we use it to
  /// play, pause and load other videos. The screen that creates it must also
  /// close it in dispose() to free memory.
  static YoutubePlayerController createController(String videoId) {
    return YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showControls: true, // YouTube's own play/pause/seek bar
        showFullscreenButton: true, // full-screen button in the player
        mute: false,
        strictRelatedVideos: true, // end-screen suggestions from same channel
      ),
    );
  }

  /// Builds a thumbnail URL from a video ID.
  /// Quality options: default, mqdefault, hqdefault, sddefault, maxresdefault.
  static String thumbnailUrl(String videoId, {String quality = 'hqdefault'}) {
    return 'https://img.youtube.com/vi/$videoId/$quality.jpg';
  }

  /// Extracts the 11-character video ID from a YouTube link.
  /// Works for links like:
  ///   https://www.youtube.com/watch?v=2o9Ebz5FzhY
  ///   https://youtu.be/2o9Ebz5FzhY
  ///   https://www.youtube.com/shorts/2o9Ebz5FzhY
  /// Returns null if no ID is found.
  static String? extractVideoId(String url) {
    final RegExp pattern = RegExp(
      r'(?:v=|youtu\.be/|shorts/|embed/)([A-Za-z0-9_-]{11})',
    );
    final RegExpMatch? match = pattern.firstMatch(url);
    return match?.group(1);
  }
}
