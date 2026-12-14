import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../constants/app_colors.dart';
import '../data/dummy_videos.dart';
import '../data/sport_categories.dart';
import '../models/video_model.dart';
import '../widgets/video_card.dart';
import 'video_router.dart';

/// Plays a video file stored inside the app (assets/videos/) with the
/// video_player package. Has play/pause, a progress bar and full screen.
class LocalVideoScreen extends StatefulWidget {
  final VideoModel video;

  const LocalVideoScreen({super.key, required this.video});

  @override
  State<LocalVideoScreen> createState() => _LocalVideoScreenState();
}

class _LocalVideoScreenState extends State<LocalVideoScreen> {
  late final VideoPlayerController _controller;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(widget.video.assetPath!);
    _controller.initialize().then((_) {
      if (!mounted) return;
      setState(() {});
      _controller.play();
    }).catchError((Object _) {
      if (mounted) setState(() => _hasError = true);
    });
    // Rebuild when play/pause state changes so the button icon updates.
    _controller.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose(); // release the video decoder
    super.dispose();
  }

  void _togglePlay() {
    _controller.value.isPlaying ? _controller.pause() : _controller.play();
  }

  Future<void> _openFullScreen() async {
    await SystemChrome.setPreferredOrientations(
        [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => _FullScreenVideo(controller: _controller),
      ),
    );
    await SystemChrome.setPreferredOrientations([]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  @override
  Widget build(BuildContext context) {
    final VideoModel video = widget.video;
    final sport = categoryByName(video.category);
    final bool ready = _controller.value.isInitialized;
    final List<VideoModel> related = relatedVideos(video);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Now Playing'),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          AspectRatio(
            aspectRatio: ready ? _controller.value.aspectRatio : 16 / 9,
            child: Container(
              color: Colors.black,
              alignment: Alignment.center,
              child: _hasError
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Could not play this file. Check the path in '
                        'dummy_videos.dart and that the file is in '
                        'assets/videos/ (then run flutter pub get).',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : ready
                      ? VideoPlayer(_controller)
                      : const CircularProgressIndicator(color: AppColors.accent),
            ),
          ),
          if (ready)
            VideoProgressIndicator(
              _controller,
              allowScrubbing: true,
              colors: const VideoProgressColors(
                playedColor: AppColors.accent,
                bufferedColor: AppColors.divider,
                backgroundColor: AppColors.card,
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                ElevatedButton.icon(
                  onPressed: ready ? _togglePlay : null,
                  icon: Icon(_controller.value.isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded),
                  label: Text(_controller.value.isPlaying ? 'Pause' : 'Play'),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: ready ? _openFullScreen : null,
                  icon: const Icon(Icons.fullscreen_rounded),
                  label: const Text('Full screen'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  video.title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(sport.icon, color: sport.color, size: 16),
                    const SizedBox(width: 6),
                    Text(video.category,
                        style: TextStyle(
                            color: sport.color, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 12),
                    Text(video.duration,
                        style: const TextStyle(color: AppColors.textMuted)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(video.description,
                    style: const TextStyle(
                        color: AppColors.textSecondary, height: 1.5)),
                const SizedBox(height: 24),
                const Text(
                  'Related Videos',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                for (final VideoModel v in related)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: VideoCard(
                      video: v,
                      isCompact: true,
                      onTap: () => openVideo(context, v, replace: true),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Full-screen landscape view that shares the same controller.
class _FullScreenVideo extends StatelessWidget {
  final VideoPlayerController controller;

  const _FullScreenVideo({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () => controller.value.isPlaying
            ? controller.pause()
            : controller.play(),
        child: Stack(
          children: [
            Center(
              child: AspectRatio(
                aspectRatio: controller.value.aspectRatio,
                child: VideoPlayer(controller),
              ),
            ),
            Positioned(
              top: 12,
              left: 12,
              child: SafeArea(
                child: IconButton(
                  icon: const Icon(Icons.fullscreen_exit_rounded,
                      color: Colors.white, size: 30),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: VideoProgressIndicator(controller, allowScrubbing: true),
            ),
          ],
        ),
      ),
    );
  }
}
