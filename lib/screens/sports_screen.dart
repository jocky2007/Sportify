import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../data/dummy_videos.dart';
import '../data/sport_categories.dart';
import '../models/sport_category.dart';
import '../models/video_model.dart';
import '../widgets/sport_category_card.dart';
import '../widgets/video_card.dart';
import 'video_router.dart';

/// Sports tab: pick a sport, see its highlight videos.
///
/// StatefulWidget because the selected sport changes with setState().
class SportsScreen extends StatefulWidget {
  const SportsScreen({super.key});

  @override
  State<SportsScreen> createState() => _SportsScreenState();
}

class _SportsScreenState extends State<SportsScreen> {
  // Start with the first sport (Football) selected.
  SportCategory _selectedSport = sportCategories.first;

  void _selectSport(SportCategory sport) {
    setState(() {
      _selectedSport = sport;
    });
  }

  void _openVideo(VideoModel video) {
    openVideo(context, video);
  }

  @override
  Widget build(BuildContext context) {
    final List<VideoModel> sportVideos = videosByCategory(_selectedSport.name);

    return Scaffold(
      appBar: AppBar(title: const Text('Sports')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Text(
              'Choose a sport to see its highlights',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
          ),

          // Horizontal list of the six sports.
          SizedBox(
            height: 112,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: sportCategories.length,
              itemBuilder: (context, index) {
                final SportCategory sport = sportCategories[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: SportCategoryCard(
                    category: sport,
                    isSelected: sport.name == _selectedSport.name,
                    onTap: () => _selectSport(sport),
                  ),
                );
              },
            ),
          ),

          // Header for the selected sport.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 12),
            child: Row(
              children: [
                Icon(_selectedSport.icon, color: _selectedSport.color),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${_selectedSport.name} Highlights',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  '${sportVideos.length} '
                  '${sportVideos.length == 1 ? 'video' : 'videos'}',
                  style: const TextStyle(color: AppColors.textMuted),
                ),
              ],
            ),
          ),

          // Expanded gives the list all remaining height so it can scroll.
          Expanded(
            child: sportVideos.isEmpty
                ? _EmptySportMessage(sportName: _selectedSport.name)
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: sportVideos.length,
                    itemBuilder: (context, index) {
                      final VideoModel video = sportVideos[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: VideoCard(
                          video: video,
                          isCompact: true,
                          onTap: () => _openVideo(video),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// Shown when a sport has no videos in the dummy data.
class _EmptySportMessage extends StatelessWidget {
  final String sportName;

  const _EmptySportMessage({required this.sportName});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.videocam_off_outlined,
              color: AppColors.textMuted, size: 56),
          const SizedBox(height: 12),
          Text(
            'No $sportName highlights yet',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
