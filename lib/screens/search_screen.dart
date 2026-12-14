import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../data/dummy_videos.dart';
import '../models/video_model.dart';
import '../widgets/video_card.dart';
import 'video_router.dart';

/// Search tab: filters videos by title while the user types.
///
/// Uses StatefulWidget + setState(): every keystroke updates [_results]
/// and Flutter rebuilds the list.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  // Start by showing all videos.
  List<VideoModel> _results = dummyVideos;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Called every time the text changes.
  void _onSearchChanged(String query) {
    setState(() {
      _results = searchVideosByTitle(query);
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _onSearchChanged('');
  }

  void _openVideo(VideoModel video) {
    // Hide the keyboard before leaving the screen.
    FocusScope.of(context).unfocus();
    openVideo(context, video);
  }

  @override
  Widget build(BuildContext context) {
    final bool hasQuery = _searchController.text.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          // ---------- Search field ----------
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Search highlights by title...',
                prefixIcon: const Icon(Icons.search),
                // Show a clear (X) button only when there is text.
                suffixIcon: hasQuery
                    ? IconButton(
                        tooltip: 'Clear',
                        icon: const Icon(Icons.close),
                        onPressed: _clearSearch,
                      )
                    : null,
              ),
            ),
          ),

          // ---------- Result count ----------
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    hasQuery
                        ? '${_results.length} result(s) for "${_searchController.text}"'
                        : 'All highlights',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ---------- Results ----------
          Expanded(
            child: _results.isEmpty
                ? const _NoResultsMessage()
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    // Dismiss the keyboard when the user scrolls.
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    itemCount: _results.length,
                    itemBuilder: (context, index) {
                      final VideoModel video = _results[index];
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

/// The "No results found" message.
class _NoResultsMessage extends StatelessWidget {
  const _NoResultsMessage();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded,
                color: AppColors.textMuted, size: 64),
            SizedBox(height: 16),
            Text(
              'No results found',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Try another word, like "Final" or "Highlights".',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
