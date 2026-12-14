import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../constants/app_colors.dart';
import '../data/dummy_videos.dart';
import '../data/sport_categories.dart';
import '../models/sport_category.dart';
import '../models/video_model.dart';
import '../services/youtube_service.dart';
import '../widgets/video_card.dart';
import 'video_router.dart';

/// Plays a YouTube video inside the app and lists related videos.
///
/// Lifecycle:
///  - initState(): create the YoutubePlayerController for the chosen video.
///  - dispose():   close the controller to release the player and memory.
///
/// The selected video arrives through the constructor (Navigator.push).
class VideoPlayerScreen extends StatefulWidget {
  final VideoModel video;

  const VideoPlayerScreen({super.key, required this.video});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late final YoutubePlayerController _controller;
  final ScrollController _scrollController = ScrollController();

  // The video currently playing. Changes when a related video is tapped.
  late VideoModel _currentVideo;

  @override
  void initState() {
    super.initState();
    _currentVideo = widget.video;
    _controller = YoutubeService.createController(_currentVideo.videoId);
  }

  @override
  void dispose() {
    // Always release the player when leaving the screen.
    _controller.close();
    _scrollController.dispose();
    super.dispose();
  }

  /// Loads another video into the SAME player (no new screen needed).
  void _playVideo(VideoModel video) {
    // A local file needs the local player screen.
    if (video.assetPath != null) {
      openVideo(context, video, replace: true);
      return;
    }
    setState(() {
      _currentVideo = video;
    });
    _controller.loadVideoById(videoId: video.videoId);

    // Scroll back to the top so the user sees the player.
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // YoutubePlayerScaffold handles FULL-SCREEN mode for us: when the user
    // taps the full-screen button in the player, it rotates the screen and
    // shows the video over the whole display. The `player` widget it gives
    // us is the actual video, which we place inside our own layout.
    return YoutubePlayerScaffold(
      controller: _controller,
      aspectRatio: 16 / 9,
      builder: (context, player) {
        return Scaffold(
          appBar: AppBar(
            // Back button using Navigator.pop.
            leading: IconButton(
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text('Now Playing'),
          ),
          // LayoutBuilder: side-by-side layout on wide screens (tablets),
          // stacked layout on phones.
          body: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 900) {
                return _buildWideLayout(player);
              }
              return _buildPhoneLayout(player);
            },
          ),
        );
      },
    );
  }

  /// Phone: player, details and related videos in one scrolling column.
  Widget _buildPhoneLayout(Widget player) {
    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        player,
        _buildPlayerControls(),
        _buildVideoDetails(),
        _buildRelatedSection(),
      ],
    );
  }

  /// Tablet: player + details on the left, related videos on the right.
  Widget _buildWideLayout(Widget player) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: ListView(
            controller: _scrollController,
            children: [
              player,
              _buildPlayerControls(),
              _buildVideoDetails(),
            ],
          ),
        ),
        Expanded(
          flex: 2,
          child: ListView(
            children: [_buildRelatedSection()],
          ),
        ),
      ],
    );
  }

  /// Play/Pause button and an error message if the video cannot be embedded.
  ///
  /// YoutubeValueBuilder rebuilds this part every time the player state
  /// changes (playing, paused, buffering, error...).
  Widget _buildPlayerControls() {
    return YoutubeValueBuilder(
      controller: _controller,
      builder: (context, value) {
        final bool isPlaying = value.playerState == PlayerState.playing;
        final bool hasError = value.error != YoutubeError.none;

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasError) _buildErrorBanner(),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: hasError
                        ? null
                        : () {
                            if (isPlaying) {
                              _controller.pauseVideo();
                            } else {
                              _controller.playVideo();
                            }
                          },
                    icon: Icon(
                      isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
                    label: Text(isPlaying ? 'Pause' : 'Play'),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Tip: tap the [ ] icon in the player for full screen.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildErrorBanner() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.5)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, color: AppColors.error),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'This video cannot be played inside the app (it may be '
              'removed, region-locked or embedding is disabled by the owner). '
              'Try another highlight, or replace its video ID in '
              'lib/data/dummy_videos.dart.',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  /// Title, sport, duration, channel and description of the current video.
  Widget _buildVideoDetails() {
    final SportCategory sport = categoryByName(_currentVideo.category);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _currentVideo.title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          // Wrap moves chips to the next line if there is not enough space.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _InfoChip(
                icon: sport.icon,
                label: _currentVideo.category,
                color: sport.color,
              ),
              _InfoChip(
                icon: Icons.schedule,
                label: _currentVideo.duration,
                color: AppColors.textSecondary,
              ),
              _InfoChip(
                icon: Icons.smart_display_outlined,
                label: _currentVideo.channelName,
                color: AppColors.secondaryAccent,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'About this video',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _currentVideo.description,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// "Related Videos": tapping one loads it into the player above.
  Widget _buildRelatedSection() {
    final List<VideoModel> related = relatedVideos(_currentVideo);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Related Videos',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          // ListView.builder inside a scrolling parent: shrinkWrap and
          // NeverScrollableScrollPhysics let the parent handle scrolling.
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: related.length,
            itemBuilder: (context, index) {
              final VideoModel video = related[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: VideoCard(
                  video: video,
                  isCompact: true,
                  onTap: () => _playVideo(video),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Small rounded label with an icon (sport, duration, channel).
class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 15),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
