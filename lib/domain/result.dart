import 'enums.dart';

class Result {
  const Result({
    required this.id,
    required this.athleteId,
    required this.tournamentId,
    required this.discipline,
    this.place,
    this.winsCount = 0,
    this.ipponCount = 0,
    this.participationMark = false,
    this.recordInCategory = false,
    this.recordOverall = false,
    this.computedPoints = 0,
    this.computedBreakdown = const {},
  });

  final String id;
  final String athleteId;
  final String tournamentId;
  final Discipline discipline;
  final int? place;
  final int winsCount;
  final int ipponCount;
  final bool participationMark;
  final bool recordInCategory;
  final bool recordOverall;

  /// Points stored as integer (x2 multiplier). Display = computedPoints / multiplier.
  final int computedPoints;

  /// Breakdown of how points were computed.
  /// Keys: place, wins, ippon, participation, outside_bonus, records
  final Map<String, int> computedBreakdown;
}
