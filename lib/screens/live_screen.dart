import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/match_model.dart';
import '../models/player_model.dart';
import '../services/sports_api_service.dart';
import '../widgets/network_thumbnail.dart';
import 'player_detail_screen.dart';

/// "Live" tab with two sub-tabs: Matches and Players. Data comes from
/// TheSportsDB over the internet (see SportsApiService).
class LiveScreen extends StatelessWidget {
  const LiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // DefaultTabController + TabBar + TabBarView = swipeable tabs.
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Live & Players'),
          bottom: const TabBar(
            indicatorColor: AppColors.accent,
            labelColor: AppColors.accent,
            unselectedLabelColor: AppColors.textSecondary,
            tabs: [
              Tab(icon: Icon(Icons.sports_score), text: 'Matches'),
              Tab(icon: Icon(Icons.groups_rounded), text: 'Players'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _MatchesTab(),
            _PlayersTab(),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// Matches tab
// =============================================================================

class _MatchesTab extends StatefulWidget {
  const _MatchesTab();

  @override
  State<_MatchesTab> createState() => _MatchesTabState();
}

// AutomaticKeepAliveClientMixin keeps the loaded data when swiping tabs.
class _MatchesTabState extends State<_MatchesTab>
    with AutomaticKeepAliveClientMixin {
  List<MatchModel> _matches = [];
  bool _isLoading = true;
  String? _error;
  String _filter = 'All';

  static const List<String> _filters = [
    'All',
    'Live',
    'Today',
    'Upcoming',
    'Finished',
  ];

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadMatches();
  }

  Future<void> _loadMatches() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final List<MatchModel> matches = await SportsApiService.fetchMatches();
      if (!mounted) return;
      setState(() {
        _matches = matches;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  bool _isToday(MatchModel m) {
    final DateTime? t = m.startTime;
    if (t == null) return false;
    final DateTime now = DateTime.now();
    return t.year == now.year && t.month == now.month && t.day == now.day;
  }

  List<MatchModel> get _visibleMatches {
    switch (_filter) {
      case 'Live':
        return _matches.where((m) => m.isLive).toList();
      case 'Today':
        return _matches.where(_isToday).toList();
      case 'Upcoming':
        return _matches.where((m) => !m.isFinished && !m.isLive).toList();
      case 'Finished':
        return _matches.where((m) => m.isFinished).toList();
      default:
        return _matches;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // required by AutomaticKeepAliveClientMixin

    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accent),
      );
    }
    if (_error != null) {
      return _MessageView(
        icon: Icons.wifi_off_rounded,
        title: 'Could not load matches',
        message: _error!,
        onRetry: _loadMatches,
      );
    }

    final List<MatchModel> visible = _visibleMatches;
    final int liveCount = _matches.where((m) => m.isLive).length;

    return Column(
      children: [
        // Filter chips.
        SizedBox(
          height: 52,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            itemCount: _filters.length,
            itemBuilder: (context, index) {
              final String f = _filters[index];
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(f == 'Live' ? 'Live ($liveCount)' : f),
                  selected: _filter == f,
                  selectedColor: AppColors.accent,
                  backgroundColor: AppColors.card,
                  labelStyle: TextStyle(
                    color: _filter == f
                        ? AppColors.background
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                  side: const BorderSide(color: AppColors.divider),
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _filter = f),
                ),
              );
            },
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 6),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Free data source: shows fixtures and results. True minute-by-minute '
              'live scores need a paid plan.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
          ),
        ),
        Expanded(
          // RefreshIndicator = pull down to reload.
          child: RefreshIndicator(
            color: AppColors.accent,
            backgroundColor: AppColors.card,
            onRefresh: _loadMatches,
            child: visible.isEmpty
                ? ListView(
                    // A ListView is needed so pull-to-refresh works when empty.
                    children: const [
                      SizedBox(height: 80),
                      _MessageView(
                        icon: Icons.event_busy_outlined,
                        title: 'No matches here',
                        message: 'Try another filter or pull down to refresh.',
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: visible.length,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _MatchCard(match: visible[index]),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _MatchCard extends StatelessWidget {
  final MatchModel match;

  const _MatchCard({required this.match});

  String _timeText() {
    final DateTime? t = match.startTime;
    if (t == null) return '';
    const List<String> months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final String hh = t.hour.toString().padLeft(2, '0');
    final String mm = t.minute.toString().padLeft(2, '0');
    return '${t.day} ${months[t.month - 1]}, $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final Color statusColor = match.isLive
        ? AppColors.error
        : match.isFinished
            ? AppColors.textMuted
            : AppColors.secondaryAccent;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: match.isLive ? AppColors.error : AppColors.divider,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  match.league.isEmpty
                      ? match.sport
                      : '${match.sport} • ${match.league}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  match.statusLabel,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (match.hasTeams)
            Row(
              children: [
                Expanded(
                  child: _TeamColumn(name: match.homeTeam, badge: match.homeBadge),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    match.hasScore
                        ? '${match.homeScore} - ${match.awayScore}'
                        : 'VS',
                    style: TextStyle(
                      color: match.hasScore
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                      fontSize: match.hasScore ? 24 : 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Expanded(
                  child: _TeamColumn(name: match.awayTeam, badge: match.awayBadge),
                ),
              ],
            )
          else
            // Events without two teams (F1 race, golf ...): show the title.
            Text(
              match.title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          if (_timeText().isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.schedule,
                    size: 14, color: AppColors.textMuted),
                const SizedBox(width: 5),
                Text(
                  _timeText(),
                  style: const TextStyle(
                      color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _TeamColumn extends StatelessWidget {
  final String name;
  final String? badge;

  const _TeamColumn({required this.name, this.badge});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 48,
          height: 48,
          child: badge == null
              ? const Icon(Icons.shield_outlined,
                  color: AppColors.textMuted, size: 36)
              : NetworkThumbnail(imageUrl: badge!, fit: BoxFit.contain),
        ),
        const SizedBox(height: 6),
        Text(
          name,
          maxLines: 2,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}

// =============================================================================
// Players tab
// =============================================================================

class _PlayersTab extends StatefulWidget {
  const _PlayersTab();

  @override
  State<_PlayersTab> createState() => _PlayersTabState();
}

class _PlayersTabState extends State<_PlayersTab>
    with AutomaticKeepAliveClientMixin {
  final TextEditingController _searchController = TextEditingController();
  List<PlayerModel> _players = [];
  bool _isLoading = true;
  String? _error;
  bool _isSearching = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadFeatured();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFeatured() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _isSearching = false;
    });
    try {
      final List<PlayerModel> players =
          await SportsApiService.fetchFeaturedPlayers();
      if (!mounted) return;
      setState(() {
        _players = players;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _search(String text) async {
    final String query = text.trim();
    if (query.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Type at least 3 letters to search.')),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _isLoading = true;
      _error = null;
      _isSearching = true;
    });
    try {
      final List<PlayerModel> players =
          await SportsApiService.searchPlayers(query);
      if (!mounted) return;
      setState(() {
        _players = players;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: _search,
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Search a player, e.g. Messi',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                tooltip: 'Search',
                icon: const Icon(Icons.arrow_forward_rounded),
                onPressed: () => _search(_searchController.text),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              _isSearching ? 'Search results' : 'Featured players',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        Expanded(child: _buildBody()),
      ],
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accent),
      );
    }
    if (_error != null) {
      return _MessageView(
        icon: Icons.wifi_off_rounded,
        title: 'Could not load players',
        message: _error!,
        onRetry: _loadFeatured,
      );
    }
    if (_players.isEmpty) {
      return const _MessageView(
        icon: Icons.person_search_outlined,
        title: 'No players found',
        message: 'Check the spelling or try the full name.',
      );
    }

    // GridView.builder: 2 columns on phones, more on wide screens.
    return LayoutBuilder(
      builder: (context, constraints) {
        final int columns = constraints.maxWidth >= 900
            ? 4
            : constraints.maxWidth >= 560
                ? 3
                : 2;
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          itemCount: _players.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.78,
          ),
          itemBuilder: (context, index) =>
              _PlayerCard(player: _players[index]),
        );
      },
    );
  }
}

class _PlayerCard extends StatelessWidget {
  final PlayerModel player;

  const _PlayerCard({required this.player});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PlayerDetailScreen(player: player),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: player.image == null
                  ? Container(
                      color: AppColors.surface,
                      alignment: Alignment.center,
                      child: const Icon(Icons.person_rounded,
                          size: 64, color: AppColors.textMuted),
                    )
                  : NetworkThumbnail(imageUrl: player.image!),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    player.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    player.team,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// Shared message view (errors / empty states)
// =============================================================================

class _MessageView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? onRetry;

  const _MessageView({
    required this.icon,
    required this.title,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.textMuted, size: 56),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try again'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
