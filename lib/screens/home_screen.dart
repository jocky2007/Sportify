import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../data/dummy_videos.dart';
import '../data/sport_categories.dart';
import '../models/sport_category.dart';
import '../models/video_model.dart';
import '../services/auth_service.dart';
import '../widgets/featured_banner.dart';
import '../widgets/sport_category_card.dart';
import '../widgets/sportify_logo.dart';
import '../widgets/video_card.dart';
import 'video_router.dart';

/// Home tab: app bar, featured banner, categories and trending highlights.
///
/// StatefulWidget because the selected category changes, and the list of
/// trending videos is filtered with setState().
class HomeScreen extends StatefulWidget {
  /// Called when the profile icon is tapped (switches to the Profile tab).
  final VoidCallback onProfileTap;

  const HomeScreen({super.key, required this.onProfileTap});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // 'All' shows every video; otherwise only the selected sport.
  String _selectedCategory = allCategory.name;

  // "All" + the six sports, shown in the horizontal list.
  final List<SportCategory> _categories = [allCategory, ...sportCategories];

  void _onCategorySelected(String categoryName) {
    setState(() {
      _selectedCategory = categoryName;
    });
  }

  /// Opens the Video Player screen with Navigator.push.
  /// The selected video is passed to the next screen through its constructor.
  void _openVideo(VideoModel video) {
    openVideo(context, video);
  }

  @override
  Widget build(BuildContext context) {
    final List<VideoModel> trendingVideos =
        videosByCategory(_selectedCategory);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const Row(
          children: [
            SportifyLogo(size: 34),
            SizedBox(width: 10),
            SportifyWordmark(fontSize: 20),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: widget.onProfileTap,
          ),
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => AuthService.confirmLogout(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      // ListView makes the whole page scrollable.
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // ---------- B. Featured banner ----------
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: FeaturedBanner(
              video: featuredVideo,
              onWatchNow: () => _openVideo(featuredVideo),
            ),
          ),

          // ---------- C. Sports categories ----------
          const _SectionHeader(title: 'Sports Categories'),
          SizedBox(
            height: 112,
            // ListView.builder builds items lazily, only when visible.
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final SportCategory category = _categories[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: SportCategoryCard(
                    category: category,
                    isSelected: category.name == _selectedCategory,
                    onTap: () => _onCategorySelected(category.name),
                  ),
                );
              },
            ),
          ),

          // ---------- D. Trending highlights ----------
          _SectionHeader(
            title: _selectedCategory == allCategory.name
                ? 'Trending Highlights'
                : '$_selectedCategory Highlights',
            trailing: '${trendingVideos.length} videos',
          ),
          if (trendingVideos.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                child: Text('No highlights for this sport yet.'),
              ),
            )
          else
            _TrendingGrid(videos: trendingVideos, onVideoTap: _openVideo),
        ],
      ),
    );
  }
}

/// Responsive grid of large video cards.
///
/// LayoutBuilder gives us the available width, and we choose how many
/// columns to show: 1 on phones, 2 on large phones/small tablets, 3 on tablets.
class _TrendingGrid extends StatelessWidget {
  final List<VideoModel> videos;
  final ValueChanged<VideoModel> onVideoTap;

  const _TrendingGrid({required this.videos, required this.onVideoTap});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const double horizontalPadding = 16;
        const double spacing = 14;

        final double availableWidth = constraints.maxWidth;
        final int columnCount;
        if (availableWidth >= 900) {
          columnCount = 3;
        } else if (availableWidth >= 560) {
          columnCount = 2;
        } else {
          columnCount = 1;
        }

        // Width of one card, used to calculate its height:
        // 16:9 thumbnail + about 92 pixels for the title and info row.
        final double cardWidth = (availableWidth -
                horizontalPadding * 2 -
                spacing * (columnCount - 1)) /
            columnCount;
        final double cardHeight = cardWidth * 9 / 16 + 92;

        return GridView.builder(
          // shrinkWrap + NeverScrollableScrollPhysics: the grid sits inside
          // the page ListView, so the page scrolls, not the grid.
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: horizontalPadding),
          itemCount: videos.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columnCount,
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
            mainAxisExtent: cardHeight,
          ),
          itemBuilder: (context, index) {
            final VideoModel video = videos[index];
            return VideoCard(
              video: video,
              onTap: () => onVideoTap(video),
            );
          },
        );
      },
    );
  }
}

/// A section title with optional small text on the right.
class _SectionHeader extends StatelessWidget {
  final String title;
  final String? trailing;

  const _SectionHeader({required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 26, 16, 14),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              gradient: AppColors.accentGradient,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (trailing != null)
            Text(
              trailing!,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 13,
              ),
            ),
        ],
      ),
    );
  }
}
