import 'enums.dart';
import 'ruleset.dart';
import 'tournament.dart';

class CalculationResult {
  const CalculationResult({
    required this.points,
    required this.breakdown,
    required this.effectiveLevel,
  });

  final int points;
  final Map<String, int> breakdown;
  final TournamentLevelCode effectiveLevel;
}

CalculationResult calculatePoints({
  required Ruleset ruleset,
  required Tournament tournament,
  required Discipline discipline,
  required int? place,
  required int winsCount,
  required int ipponCount,
  required bool participationMark,
  required bool recordInCategory,
  required bool recordOverall,
}) {
  // A) Determine effective level.
  // DS/FS are special levels — not downgraded even if isOtherFederation.
  var effectiveLevel = tournament.levelCode;
  if (tournament.isOtherFederation &&
      effectiveLevel != TournamentLevelCode.ds &&
      effectiveLevel != TournamentLevelCode.fs) {
    effectiveLevel = downgradeLevelByOne(effectiveLevel);
  }

  // B) Get the rule for the effective level.
  final rule = ruleset.levels[effectiveLevel];
  if (rule == null) {
    return CalculationResult(
      points: 0,
      breakdown: const {},
      effectiveLevel: effectiveLevel,
    );
  }

  final breakdown = <String, int>{};
  var total = 0;

  // C) Compute base points by discipline / special type.
  if (rule.specialType == SpecialType.ds) {
    // DS: participation only
    final pts = participationMark ? rule.participationPoints : 0;
    breakdown['participation'] = pts;
    total += pts;
  } else if (rule.specialType == SpecialType.fs) {
    // FS: place + records
    final placePts = (place != null) ? (rule.placePoints[place] ?? 0) : 0;
    breakdown['place'] = placePts;
    total += placePts;

    final recCat = recordInCategory ? rule.fsRecordInCategoryPoints : 0;
    final recAll = recordOverall ? rule.fsRecordOverallPoints : 0;
    if (recCat > 0 || recAll > 0) {
      breakdown['records'] = recCat + recAll;
      total += recCat + recAll;
    }
  } else {
    // Normal levels: kata or kumite
    final placePts = (place != null) ? (rule.placePoints[place] ?? 0) : 0;
    breakdown['place'] = placePts;
    total += placePts;

    if (discipline == Discipline.kumite) {
      final winPts = winsCount * rule.winPoints;
      breakdown['wins'] = winPts;
      total += winPts;

      // NL: ippon is always 0 regardless of ruleset value.
      final effectiveIpponPoints =
          (effectiveLevel == TournamentLevelCode.nl) ? 0 : rule.ipponPoints;
      final ipponPts = ipponCount * effectiveIpponPoints;
      breakdown['ippon'] = ipponPts;
      total += ipponPts;
    }
    // Kata: only place points, wins/ippon not counted.

    // Participation
    final shouldAddParticipation = participationMark &&
        (rule.participationCondition == ParticipationCondition.always ||
            (rule.participationCondition ==
                    ParticipationCondition.onlyOutsideRegion &&
                tournament.isOutsideRegion));
    if (shouldAddParticipation) {
      breakdown['participation'] = rule.participationPoints;
      total += rule.participationPoints;
    }
  }

  // D) Outside region bonus (not for DS/FS).
  if (tournament.isOutsideRegion &&
      rule.specialType == SpecialType.none &&
      rule.outsideRegionAddToAll > 0) {
    breakdown['outside_bonus'] = rule.outsideRegionAddToAll;
    total += rule.outsideRegionAddToAll;
  }

  return CalculationResult(
    points: total,
    breakdown: breakdown,
    effectiveLevel: effectiveLevel,
  );
}
