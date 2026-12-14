import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/player_model.dart';
import '../services/sports_api_service.dart';
import '../widgets/network_thumbnail.dart';

/// Details of one player. The basic data is passed in; in initState() we ask
/// the API for the full profile (height, weight, biography).
class PlayerDetailScreen extends StatefulWidget {
  final PlayerModel player;

  const PlayerDetailScreen({super.key, required this.player});

  @override
  State<PlayerDetailScreen> createState() => _PlayerDetailScreenState();
}

class _PlayerDetailScreenState extends State<PlayerDetailScreen> {
  late PlayerModel _player;
  bool _isLoadingDetails = true;

  @override
  void initState() {
    super.initState();
    _player = widget.player;
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    final PlayerModel? full = await SportsApiService.lookupPlayer(_player.id);
    if (!mounted) return;
    setState(() {
      if (full != null) {
        _player = full;
      }
      _isLoadingDetails = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final String? image = _player.image;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(_player.name),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: image == null
                      ? Container(
                          color: AppColors.card,
                          alignment: Alignment.center,
                          child: const Icon(Icons.person_rounded,
                              size: 96, color: AppColors.textMuted),
                        )
                      : NetworkThumbnail(imageUrl: image),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _player.name,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${_player.team}${_player.sport.isEmpty ? '' : ' • ${_player.sport}'}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 18),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Column(
                  children: [
                    _row(Icons.sports, 'Position', _player.position),
                    _row(Icons.flag_outlined, 'Nationality', _player.nationality),
                    _row(Icons.cake_outlined, 'Born', _player.dateBorn),
                    _row(Icons.place_outlined, 'Birthplace', _player.birthLocation),
                    _row(Icons.numbers, 'Shirt number', _player.number),
                    _row(Icons.height, 'Height', _player.height),
                    _row(Icons.monitor_weight_outlined, 'Weight', _player.weight),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (_isLoadingDetails)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(color: AppColors.accent),
                  ),
                )
              else if (_player.description != null) ...[
                const Text(
                  'Biography',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _player.description!,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.55,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              const Text(
                'Data: TheSportsDB',
                style: TextStyle(color: AppColors.textMuted, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// One "icon  label ... value" row. Hidden when the API has no value.
  Widget _row(IconData icon, String label, String? value) {
    if (value == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.accent, size: 20),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
