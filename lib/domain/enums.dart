enum Discipline { kumite, kata, functional, marathon }

enum TournamentLevelCode {
  nl,
  ml,
  sl,
  pchk,
  fo,
  vs,
  ms,
  es,
  chm,
  ds,
  fs,
}

/// Ordered list from lowest to highest for level downgrade logic.
/// DS and FS are special and not in this chain.
const List<TournamentLevelCode> levelDowngradeChain = [
  TournamentLevelCode.nl,
  TournamentLevelCode.ml,
  TournamentLevelCode.sl,
  TournamentLevelCode.pchk,
  TournamentLevelCode.fo,
  TournamentLevelCode.vs,
  TournamentLevelCode.ms,
  TournamentLevelCode.es,
  TournamentLevelCode.chm,
];

TournamentLevelCode downgradeLevelByOne(TournamentLevelCode level) {
  final idx = levelDowngradeChain.indexOf(level);
  if (idx <= 0) return TournamentLevelCode.nl;
  return levelDowngradeChain[idx - 1];
}

enum ParticipationCondition { never, onlyOutsideRegion, always }

enum SpecialType { none, ds, fs }
