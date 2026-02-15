import 'enums.dart';

class Tournament {
  const Tournament({
    required this.id,
    required this.name,
    required this.date,
    required this.levelCode,
    this.isOutsideRegion = false,
    this.isOtherFederation = false,
  });

  final String id;
  final String name;
  final DateTime date;
  final TournamentLevelCode levelCode;
  final bool isOutsideRegion;
  final bool isOtherFederation;
}
