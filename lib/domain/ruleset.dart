import 'enums.dart';

class LevelRule {
  const LevelRule({
    required this.placePoints,
    this.winPoints = 0,
    this.ipponPoints = 0,
    this.participationPoints = 0,
    this.outsideRegionAddToAll = 0,
    this.participationCondition = ParticipationCondition.never,
    this.specialType = SpecialType.none,
    this.fsRecordInCategoryPoints = 0,
    this.fsRecordOverallPoints = 0,
  });

  /// Points for places 1, 2, 3 (already in x2 integer units).
  final Map<int, int> placePoints;
  final int winPoints;
  final int ipponPoints;
  final int participationPoints;
  final int outsideRegionAddToAll;
  final ParticipationCondition participationCondition;
  final SpecialType specialType;
  final int fsRecordInCategoryPoints;
  final int fsRecordOverallPoints;

  factory LevelRule.fromJson(Map<String, dynamic> json) {
    final placePts = <int, int>{};
    if (json['placePoints'] != null) {
      (json['placePoints'] as Map<String, dynamic>).forEach((k, v) {
        placePts[int.parse(k)] = v as int;
      });
    }

    return LevelRule(
      placePoints: placePts,
      winPoints: (json['winPoints'] as int?) ?? 0,
      ipponPoints: (json['ipponPoints'] as int?) ?? 0,
      participationPoints: (json['participationPoints'] as int?) ?? 0,
      outsideRegionAddToAll: (json['outsideRegionAddToAll'] as int?) ?? 0,
      participationCondition: ParticipationCondition.values.byName(
        (json['participationCondition'] as String?) ?? 'never',
      ),
      specialType: SpecialType.values.byName(
        (json['specialType'] as String?) ?? 'none',
      ),
      fsRecordInCategoryPoints:
          (json['fsRecordInCategoryPoints'] as int?) ?? 0,
      fsRecordOverallPoints: (json['fsRecordOverallPoints'] as int?) ?? 0,
    );
  }
}

class Ruleset {
  const Ruleset({
    required this.multiplier,
    required this.levels,
  });

  /// The multiplier used (e.g. 2 means all stored values = real * 2).
  final int multiplier;

  final Map<TournamentLevelCode, LevelRule> levels;

  factory Ruleset.fromJson(Map<String, dynamic> json) {
    final multiplier = json['multiplier'] as int;
    final levelsJson = json['levels'] as Map<String, dynamic>;
    final levels = <TournamentLevelCode, LevelRule>{};

    for (final entry in levelsJson.entries) {
      final code = TournamentLevelCode.values.byName(entry.key);
      levels[code] = LevelRule.fromJson(entry.value as Map<String, dynamic>);
    }

    return Ruleset(multiplier: multiplier, levels: levels);
  }
}
