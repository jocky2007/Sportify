import '../models/video_model.dart';

/// Local dummy data: videos stored INSIDE the app (assets/videos/).
///
/// HOW TO ADD YOUR OWN VIDEO:
///   1. Copy your .mp4 file into the assets/videos/ folder.
///   2. Add (or edit) a VideoModel below:
///        - videoId:   any unique text, e.g. 'local-7'
///        - category:  Football, Basketball, Cricket, Tennis, Formula 1 or UFC
///        - assetPath: 'assets/videos/<your file name>.mp4'
///        - thumbnailUrl: '' (placeholder), or a picture you also put in
///          assets/videos/, e.g. 'assets/videos/football1.jpg'
///   3. Run `flutter pub get`, then fully stop and re-run the app.
///
/// The entries below point to file names that do not exist yet: put your
/// videos in assets/videos/ with the same names, or change the names here.
const List<VideoModel> dummyVideos = [
  VideoModel(
    videoId: 'local-1',
    title: 'FC BARCELONA 1 - 2 REAL MADRID | HIGHLIGHTS LALIGA EA SPORTS',
    category: 'Football',
    thumbnailUrl: 'https://img.youtube.com/vi/VzRr1zWFl8U/hqdefault.jpg', // empty = a sport-coloured placeholder is shown
    description: 'Real Madrid claimed a 2-1 victory over FC Barcelona in #ElClásico at Spotify Camp Nou, moving to within three points of the leaders. Mbappé gave the visitors the lead in the first half, Raphinha equalised after the break from Pedri’s pass, and the French striker struck again in the 87th minute to complete his brace after a fine move involving Bellingham and Camavinga. The win allowed Real Madrid to close the gap and ended Barça’s perfect run in LALIGA EA SPORTS.',
    duration: '3:14',
    channelName: 'LALIGA',
    assetPath: 'assets/videos/football1.mp4',
  ),
  VideoModel(
    videoId: 'local-2',
    title: 'Syracuse vs. Oklahoma Game Highlights | 2026-27 ACC Men basketball',
    category: 'Basketball',
    thumbnailUrl: 'https://img.youtube.com/vi/bJweff4JIR0/hqdefault.jpg', // empty = a sport-coloured placeholder is shown
    description: 'Syracuse vs. Oklahoma: Syracuse picked up an impressive 66-62 road victory over Oklahoma in the SEC/ACC Challenge, using a strong defensive effort to secure the win',
    duration: '2:56',
    channelName: 'ACC',
    assetPath: 'assets/videos/basketball1.mp4',
  ),
  VideoModel(
    videoId: 'local-3',
    title: 'Virat Kohli Makes The Australian Cricket Team Pay | The Test | Prime Video India',
    category: 'Cricket',
    thumbnailUrl: 'https://img.youtube.com/vi/Ft4SYtajZO8/hqdefault.jpg', // empty = a sport-coloured placeholder is shown
    description: 'Virat Kohli knows what the target is and finishes the game. A memorable century by Virat Kohli in Mohali leaves the Australian team under stress, captured in the sports documentary series The Test',
    duration: '2:45',
    channelName: 'Prime Video',
    assetPath: 'assets/videos/cricket1.mp4',
  ),
  VideoModel(
    videoId: 'local-4',
    title: 'Carlos Alcaraz INHUMAN POINT against Taylor Fritz! (Paris Masters 2026)',
    category: 'Tennis',
    thumbnailUrl: 'https://img.youtube.com/vi/11gKjjUwvnc/hqdefault.jpg', // empty = a sport-coloured placeholder is shown
    description: 'Inhuman point from Carlos Alcaraz against Taylor Fritz in the quarterfinals of the 2026 Rolex Paris Masters. Carlitos is incredible.',
    duration: '1:24',
    channelName: 'Tennis Legend',
    assetPath: 'assets/videos/tennis1.mp4',
  ),
  VideoModel(
    videoId: 'local-5',
    title: 'Lewis Hamilton s Pole Lap | 2026 Mexico City Grand Prix | Pirelli',
    category: 'Formula 1',
    thumbnailUrl: 'https://img.youtube.com/vi/2J4PA64Gn3s/hqdefault.jpg', // empty = a sport-coloured placeholder is shown
    description: 'Join Lewis Hamilton as he claimed his first Ferrari pole, and 105th career pole ahead of the 2026 Mexico City Grand Prix',
    duration: '1:47',
    channelName: 'Formula one',
    assetPath: 'assets/videos/f1_1.mp4',
  ),
  VideoModel(
    videoId: 'local-6',
    title: 'Conor s team vs Khabibs team at UFC 229',
    category: 'UFC',
    thumbnailUrl: 'https://img.youtube.com/vi/ptoim84WAnU/hqdefault.jpg', // empty = a sport-coloured placeholder is shown
    description: 'Brutal team fight breaks out',
    duration: '1:44',
    channelName: 'Fight Club',
    assetPath: 'assets/videos/ufc1.mp4',
  ),
];

/// The video shown in the Featured banner on the Home screen
/// (the first video in the list above).
final VideoModel featuredVideo = dummyVideos.first;

// ---------------------------------------------------------------------------
// Helper functions that work on the dummy data.
// Keeping the filtering logic here keeps the screens short and simple.
// ---------------------------------------------------------------------------

/// Returns every video that belongs to [category].
/// Passing 'All' returns the full list.
List<VideoModel> videosByCategory(String category) {
  if (category == 'All') {
    return dummyVideos;
  }
  return dummyVideos.where((video) => video.category == category).toList();
}

/// Returns videos whose TITLE contains [query] (case-insensitive).
List<VideoModel> searchVideosByTitle(String query) {
  final String cleanQuery = query.trim().toLowerCase();
  if (cleanQuery.isEmpty) {
    return dummyVideos;
  }
  return dummyVideos
      .where((video) => video.title.toLowerCase().contains(cleanQuery))
      .toList();
}

/// Related videos for [current]: same sport first, then the rest.
/// The current video itself is never included.
List<VideoModel> relatedVideos(VideoModel current) {
  final List<VideoModel> sameSport = dummyVideos
      .where((video) =>
          video.category == current.category &&
          video.videoId != current.videoId)
      .toList();
  final List<VideoModel> otherSports = dummyVideos
      .where((video) => video.category != current.category)
      .toList();
  return [...sameSport, ...otherSports];
}
