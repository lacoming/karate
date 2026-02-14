import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_athletes_repository.dart';
import '../domain/athletes_repository.dart';

final athletesRepositoryProvider = Provider<AthletesRepository>(
  (ref) => MockAthletesRepository(),
);
