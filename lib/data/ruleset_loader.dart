import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/ruleset.dart';

Future<Ruleset> loadRulesetFromAssets([AssetBundle? bundle]) async {
  final b = bundle ?? rootBundle;
  final jsonStr = await b.loadString('assets/rules/ruleset_v1.json');
  final jsonMap = json.decode(jsonStr) as Map<String, dynamic>;
  return Ruleset.fromJson(jsonMap);
}

/// Load ruleset from a raw JSON string (useful for tests).
Ruleset loadRulesetFromString(String jsonStr) {
  final jsonMap = json.decode(jsonStr) as Map<String, dynamic>;
  return Ruleset.fromJson(jsonMap);
}
