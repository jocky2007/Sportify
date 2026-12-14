/// A data model (blueprint) describing one highlight video.
///
/// Every video in the app is an instance of this class. Keeping data in a
/// model class makes the code type-safe and easy to read
/// (video.title instead of video['title']).
class VideoModel {
  /// The YouTube video ID: the part after "watch?v=" in a YouTube link.
  /// Example: https://www.youtube.com/watch?v=2o9Ebz5FzhY -> "2o9Ebz5FzhY"
  final String videoId;

  final String title;

  /// Must match one of the names in sport_categories.dart (e.g. 'Football').
  final String category;

  final String thumbnailUrl;
  final String description;

  /// Display-only text such as "13:28". It is not used for playback.
  final String duration;

  /// Name of the YouTube channel that published the video.
  final String channelName;

  /// Optional. If set (e.g. 'assets/videos/match1.mp4') the video is played
  /// from the app's own files instead of YouTube.
  final String? assetPath;

  const VideoModel({
    required this.videoId,
    required this.title,
    required this.category,
    required this.thumbnailUrl,
    required this.description,
    required this.duration,
    required this.channelName,
    this.assetPath,
  });
}
