import 'package:flutter/material.dart';

import '../models/video_model.dart';
import 'local_video_screen.dart';

/// Opens the video player for [video]. [replace] swaps the current screen
/// instead of stacking a new one (used by "related videos").
void openVideo(BuildContext context, VideoModel video, {bool replace = false}) {
  final Route<void> route = MaterialPageRoute<void>(
    builder: (context) => LocalVideoScreen(video: video),
  );
  if (replace) {
    Navigator.pushReplacement(context, route);
  } else {
    Navigator.push(context, route);
  }
}
