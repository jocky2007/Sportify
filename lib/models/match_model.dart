/// One match/event from TheSportsDB.
class MatchModel {
  final String id;
  final String title;
  final String sport;
  final String league;
  final String homeTeam;
  final String awayTeam;
  final String? homeScore;
  final String? awayScore;
  final String? homeBadge;
  final String? awayBadge;
  final String? thumbnail;
  final String? status;
  final DateTime? startTime; // already converted to the phone's local time

  const MatchModel({
    required this.id,
    required this.title,
    required this.sport,
    required this.league,
    required this.homeTeam,
    required this.awayTeam,
    this.homeScore,
    this.awayScore,
    this.homeBadge,
    this.awayBadge,
    this.thumbnail,
    this.status,
    this.startTime,
  });

  /// Builds a MatchModel from one JSON object of the API.
  factory MatchModel.fromJson(Map<String, dynamic> json) {
    String? clean(dynamic v) {
      if (v == null) return null;
      final String s = v.toString().trim();
      return s.isEmpty ? null : s;
    }

    // The API sends UTC time without a "Z"; we add it, then convert to local.
    DateTime? start;
    final String? stamp = clean(json['strTimestamp']);
    if (stamp != null) {
      start = DateTime.tryParse(stamp.endsWith('Z') ? stamp : '${stamp}Z')
          ?.toLocal();
    }

    final String home = clean(json['strHomeTeam']) ?? '';
    final String away = clean(json['strAwayTeam']) ?? '';
    return MatchModel(
      id: clean(json['idEvent']) ?? '',
      title: clean(json['strEvent']) ?? '$home vs $away',
      sport: clean(json['strSport']) ?? 'Sport',
      league: clean(json['strLeague']) ?? '',
      homeTeam: home,
      awayTeam: away,
      homeScore: clean(json['intHomeScore']),
      awayScore: clean(json['intAwayScore']),
      homeBadge: clean(json['strHomeTeamBadge']),
      awayBadge: clean(json['strAwayTeamBadge']),
      thumbnail: clean(json['strThumb']),
      status: clean(json['strStatus']),
      startTime: start,
    );
  }

  bool get hasTeams => homeTeam.isNotEmpty && awayTeam.isNotEmpty;
  bool get hasScore => homeScore != null && awayScore != null;

  bool get isFinished {
    final String s = (status ?? '').toLowerCase();
    return s.contains('finished') || s == 'ft' || s.contains('after');
  }

  bool get isNotStarted {
    final String s = (status ?? '').toLowerCase();
    return s.isEmpty || s.contains('not started') || s == 'ns' || s == 'tbd';
  }

  bool get isPostponed {
    final String s = (status ?? '').toLowerCase();
    return s.contains('postponed') || s.contains('cancel');
  }

  /// "live" only if the API reports an in-progress status (1H, HT, Q2 ...).
  bool get isLive => !isFinished && !isNotStarted && !isPostponed;

  /// Text for the status badge.
  String get statusLabel {
    if (isLive) return 'LIVE';
    if (isFinished) return 'FINISHED';
    if (isPostponed) return 'POSTPONED';
    return 'UPCOMING';
  }
}
