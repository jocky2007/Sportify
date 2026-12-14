/// A player from TheSportsDB.
class PlayerModel {
  final String id;
  final String name;
  final String team;
  final String sport;
  final String? position;
  final String? nationality;
  final String? dateBorn;
  final String? height;
  final String? weight;
  final String? number;
  final String? birthLocation;
  final String? description;
  final String? thumbnail;
  final String? cutout;

  const PlayerModel({
    required this.id,
    required this.name,
    required this.team,
    required this.sport,
    this.position,
    this.nationality,
    this.dateBorn,
    this.height,
    this.weight,
    this.number,
    this.birthLocation,
    this.description,
    this.thumbnail,
    this.cutout,
  });

  factory PlayerModel.fromJson(Map<String, dynamic> json) {
    String? clean(dynamic v) {
      if (v == null) return null;
      final String s = v.toString().trim();
      return s.isEmpty ? null : s;
    }

    return PlayerModel(
      id: clean(json['idPlayer']) ?? '',
      name: clean(json['strPlayer']) ?? 'Unknown player',
      team: clean(json['strTeam']) ?? 'No team',
      sport: clean(json['strSport']) ?? '',
      position: clean(json['strPosition']),
      nationality: clean(json['strNationality']),
      dateBorn: clean(json['dateBorn']),
      height: clean(json['strHeight']),
      weight: clean(json['strWeight']),
      number: clean(json['strNumber']),
      birthLocation: clean(json['strBirthLocation']),
      description: clean(json['strDescriptionEN']),
      thumbnail: clean(json['strThumb']),
      cutout: clean(json['strCutout']),
    );
  }

  /// Best available picture of the player.
  String? get image => thumbnail ?? cutout;
}
