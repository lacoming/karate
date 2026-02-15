import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:karate_rating_app/data/ruleset_loader.dart';
import 'package:karate_rating_app/domain/enums.dart';
import 'package:karate_rating_app/domain/rules_engine.dart';
import 'package:karate_rating_app/domain/ruleset.dart';
import 'package:karate_rating_app/domain/tournament.dart';

late Ruleset ruleset;

Tournament _tournament(
  TournamentLevelCode level, {
  bool isOutsideRegion = false,
  bool isOtherFederation = false,
}) {
  return Tournament(
    id: 'test',
    name: 'Test Tournament',
    date: DateTime(2025, 1, 1),
    levelCode: level,
    isOutsideRegion: isOutsideRegion,
    isOtherFederation: isOtherFederation,
  );
}

void main() {
  setUpAll(() {
    final jsonStr = File('assets/rules/ruleset_v1.json').readAsStringSync();
    ruleset = loadRulesetFromString(jsonStr);
  });

  // Test 1: NL kumite — ippon не считается
  test('NL kumite: ippon is ignored', () {
    final t = _tournament(TournamentLevelCode.nl);
    final result = calculatePoints(
      ruleset: ruleset,
      tournament: t,
      discipline: Discipline.kumite,
      place: 1,
      winsCount: 2,
      ipponCount: 5,
      participationMark: false,
      recordInCategory: false,
      recordOverall: false,
    );

    // place=1 -> 6, wins=2*1=2, ippon=0 (NL ignores ippon)
    expect(result.points, 6 + 2 + 0);
    expect(result.breakdown['place'], 6);
    expect(result.breakdown['wins'], 2);
    expect(result.breakdown['ippon'], 0);
    expect(result.effectiveLevel, TournamentLevelCode.nl);
  });

  // Test 2: ML kumite — ippon считается + outside bonus
  test('ML kumite: ippon counted + outside region bonus', () {
    final t = _tournament(TournamentLevelCode.ml, isOutsideRegion: true);
    final result = calculatePoints(
      ruleset: ruleset,
      tournament: t,
      discipline: Discipline.kumite,
      place: 1,
      winsCount: 2,
      ipponCount: 5,
      participationMark: true,
      recordInCategory: false,
      recordOverall: false,
    );

    // place=1 -> 9, wins=2*1=2, ippon=5*1=5
    // participation (onlyOutsideRegion && isOutsideRegion) -> 1
    // outside_bonus -> 2
    expect(result.points, 9 + 2 + 5 + 1 + 2);
    expect(result.breakdown['place'], 9);
    expect(result.breakdown['wins'], 2);
    expect(result.breakdown['ippon'], 5);
    expect(result.breakdown['participation'], 1);
    expect(result.breakdown['outside_bonus'], 2);
  });

  // Test 3: SL kata — только place, wins/ippon не влияют
  test('SL kata: only place points, wins/ippon ignored', () {
    final t = _tournament(TournamentLevelCode.sl);
    final result = calculatePoints(
      ruleset: ruleset,
      tournament: t,
      discipline: Discipline.kata,
      place: 2,
      winsCount: 10,
      ipponCount: 10,
      participationMark: false,
      recordInCategory: false,
      recordOverall: false,
    );

    // place=2 -> 10, wins/ippon not counted for kata
    expect(result.points, 10);
    expect(result.breakdown['place'], 10);
    expect(result.breakdown.containsKey('wins'), false);
    expect(result.breakdown.containsKey('ippon'), false);
  });

  // Test 4: other federation — FO понижается до PCHK
  test('Other federation: FO downgrades to PCHK', () {
    final t = _tournament(TournamentLevelCode.fo, isOtherFederation: true);
    final result = calculatePoints(
      ruleset: ruleset,
      tournament: t,
      discipline: Discipline.kumite,
      place: 1,
      winsCount: 0,
      ipponCount: 0,
      participationMark: false,
      recordInCategory: false,
      recordOverall: false,
    );

    // Effective level: PCHK, place=1 -> 15
    expect(result.effectiveLevel, TournamentLevelCode.pchk);
    expect(result.breakdown['place'], 15);
    expect(result.points, 15);
  });

  // Test 5: participationCondition=onlyOutsideRegion:
  // участие начисляется только если outsideRegion==true
  test('onlyOutsideRegion: participation only when outside region', () {
    // ML has onlyOutsideRegion condition
    // Case A: not outside region — no participation
    final tLocal = _tournament(TournamentLevelCode.ml);
    final rLocal = calculatePoints(
      ruleset: ruleset,
      tournament: tLocal,
      discipline: Discipline.kumite,
      place: null,
      winsCount: 0,
      ipponCount: 0,
      participationMark: true,
      recordInCategory: false,
      recordOverall: false,
    );
    expect(rLocal.breakdown.containsKey('participation'), false);

    // Case B: outside region — participation added
    final tOut = _tournament(TournamentLevelCode.ml, isOutsideRegion: true);
    final rOut = calculatePoints(
      ruleset: ruleset,
      tournament: tOut,
      discipline: Discipline.kumite,
      place: null,
      winsCount: 0,
      ipponCount: 0,
      participationMark: true,
      recordInCategory: false,
      recordOverall: false,
    );
    expect(rOut.breakdown['participation'], 1);
  });

  // Test 6: participationCondition=always (FO) —
  // участие начисляется даже если outsideRegion==false
  test('always: participation even without outside region', () {
    final t = _tournament(TournamentLevelCode.fo);
    final result = calculatePoints(
      ruleset: ruleset,
      tournament: t,
      discipline: Discipline.kumite,
      place: null,
      winsCount: 0,
      ipponCount: 0,
      participationMark: true,
      recordInCategory: false,
      recordOverall: false,
    );
    expect(result.breakdown['participation'], 2);
  });

  // Test 7: DS — participationMark true -> points, false -> 0
  test('DS: participation mark gives points, false gives 0', () {
    final t = _tournament(TournamentLevelCode.ds);

    final rTrue = calculatePoints(
      ruleset: ruleset,
      tournament: t,
      discipline: Discipline.marathon,
      place: null,
      winsCount: 0,
      ipponCount: 0,
      participationMark: true,
      recordInCategory: false,
      recordOverall: false,
    );
    // DS participationPoints = 4 (in x2 units = 2.0 real points)
    expect(rTrue.points, 4);
    expect(rTrue.breakdown['participation'], 4);

    final rFalse = calculatePoints(
      ruleset: ruleset,
      tournament: t,
      discipline: Discipline.marathon,
      place: null,
      winsCount: 0,
      ipponCount: 0,
      participationMark: false,
      recordInCategory: false,
      recordOverall: false,
    );
    expect(rFalse.points, 0);
  });

  // Test 8: FS — place + recordInCategory + recordOverall суммируются
  test('FS: place + records sum up', () {
    final t = _tournament(TournamentLevelCode.fs);
    final result = calculatePoints(
      ruleset: ruleset,
      tournament: t,
      discipline: Discipline.functional,
      place: 1,
      winsCount: 0,
      ipponCount: 0,
      participationMark: false,
      recordInCategory: true,
      recordOverall: true,
    );

    // place=1 -> 12, recordInCategory -> 10, recordOverall -> 20
    expect(result.breakdown['place'], 12);
    expect(result.breakdown['records'], 30);
    expect(result.points, 42);
  });

  // Test 9: downgrade at NL stays NL
  test('Other federation at NL stays NL', () {
    final t = _tournament(TournamentLevelCode.nl, isOtherFederation: true);
    final result = calculatePoints(
      ruleset: ruleset,
      tournament: t,
      discipline: Discipline.kumite,
      place: 1,
      winsCount: 0,
      ipponCount: 0,
      participationMark: false,
      recordInCategory: false,
      recordOverall: false,
    );
    expect(result.effectiveLevel, TournamentLevelCode.nl);
    expect(result.breakdown['place'], 6);
  });

  // Test 10: DS/FS not downgraded by isOtherFederation
  test('DS is not downgraded by isOtherFederation', () {
    final t = _tournament(TournamentLevelCode.ds, isOtherFederation: true);
    final result = calculatePoints(
      ruleset: ruleset,
      tournament: t,
      discipline: Discipline.marathon,
      place: null,
      winsCount: 0,
      ipponCount: 0,
      participationMark: true,
      recordInCategory: false,
      recordOverall: false,
    );
    expect(result.effectiveLevel, TournamentLevelCode.ds);
    expect(result.points, 4);
  });
}
