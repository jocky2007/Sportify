import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/app_constants.dart';
import '../models/match_model.dart';
import '../models/player_model.dart';

/// Talks to TheSportsDB (https://www.thesportsdb.com), a free, legal sports
/// database. The free key "123" is used.
///
/// FREE-TIER LIMITS: each request returns only a few results and there are
/// no true live scores (those are premium). So this app shows fixtures from
/// yesterday, today and tomorrow, and shows "LIVE" only if the API reports
/// an in-progress status.
class SportsApiService {
  SportsApiService._();

  static const Duration _timeout = Duration(seconds: 12);

  /// GET [path] and decode the JSON. Returns null on any error.
  static Future<Map<String, dynamic>?> _get(String path) async {
    try {
      final http.Response response =
          await http.get(Uri.parse('${AppConstants.sportsApiBase}/$path')).timeout(_timeout);
      if (response.statusCode != 200) return null;
      final dynamic data = jsonDecode(response.body);
      return data is Map<String, dynamic> ? data : null;
    } catch (_) {
      // No internet, timeout, bad JSON ... the caller shows "nothing found".
      return null;
    }
  }

  static String _dateText(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static List<MatchModel> _parseMatches(Map<String, dynamic>? data) {
    if (data == null) return [];
    final dynamic list = data['events'] ?? data['results'];
    if (list is! List) return [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(MatchModel.fromJson)
        .where((m) => m.id.isNotEmpty)
        .toList();
  }

  /// Matches from yesterday, today and tomorrow for several sports, plus the
  /// next Premier League and NBA fixtures. All requests run in parallel.
  /// Throws an Exception if every request failed (e.g. no internet).
  static Future<List<MatchModel>> fetchMatches() async {
    const List<String> sports = [
      'Soccer',
      'Basketball',
      'Cricket',
      'Motorsport',
      'Fighting',
      'Tennis',
    ];
    final DateTime today = DateTime.now();
    final List<String> days = [
      _dateText(today.subtract(const Duration(days: 1))),
      _dateText(today),
      _dateText(today.add(const Duration(days: 1))),
    ];

    final List<String> paths = [
      for (final String day in days)
        for (final String sport in sports) 'eventsday.php?d=$day&s=$sport',
      'eventsnextleague.php?id=4328', // English Premier League
      'eventsnextleague.php?id=4387', // NBA
    ];

    final List<Map<String, dynamic>?> responses =
        await Future.wait(paths.map(_get));

    if (responses.every((r) => r == null)) {
      throw Exception('Could not reach TheSportsDB. Check your internet.');
    }

    // Merge and remove duplicates by event id.
    final Map<String, MatchModel> unique = {};
    for (final Map<String, dynamic>? response in responses) {
      for (final MatchModel match in _parseMatches(response)) {
        unique[match.id] = match;
      }
    }

    final List<MatchModel> matches = unique.values.toList();
    // Live first, then by start time.
    matches.sort((a, b) {
      if (a.isLive != b.isLive) return a.isLive ? -1 : 1;
      final DateTime aTime = a.startTime ?? DateTime(2100);
      final DateTime bTime = b.startTime ?? DateTime(2100);
      return aTime.compareTo(bTime);
    });
    return matches;
  }

  /// Searches players by name, e.g. "Messi". The API wants underscores.
  static Future<List<PlayerModel>> searchPlayers(String name) async {
    final String query = Uri.encodeComponent(name.trim().replaceAll(' ', '_'));
    final Map<String, dynamic>? data = await _get('searchplayers.php?p=$query');
    if (data == null) {
      throw Exception('Could not reach TheSportsDB. Check your internet.');
    }
    final dynamic list = data['player'];
    if (list is! List) return [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(PlayerModel.fromJson)
        .toList();
  }

  /// Full profile (height, weight, description ...) for one player id.
  /// Returns null if it cannot be loaded.
  static Future<PlayerModel?> lookupPlayer(String id) async {
    final Map<String, dynamic>? data = await _get('lookupplayer.php?id=$id');
    final dynamic list = data?['players'];
    if (list is List && list.isNotEmpty && list.first is Map<String, dynamic>) {
      return PlayerModel.fromJson(list.first as Map<String, dynamic>);
    }
    return null;
  }

  /// Famous players shown before the user searches.
  static const List<String> featuredPlayerNames = [
    'Lionel Messi',
    'Cristiano Ronaldo',
    'LeBron James',
    'Stephen Curry',
    'Virat Kohli',
    'Novak Djokovic',
  ];

  static Future<List<PlayerModel>> fetchFeaturedPlayers() async {
    final List<List<PlayerModel>?> results = await Future.wait(
      featuredPlayerNames.map((String name) async {
        try {
          return await searchPlayers(name);
        } catch (_) {
          return null;
        }
      }),
    );
    if (results.every((r) => r == null)) {
      throw Exception('Could not reach TheSportsDB. Check your internet.');
    }
    return [
      for (final List<PlayerModel>? r in results)
        if (r != null && r.isNotEmpty) r.first,
    ];
  }
}
