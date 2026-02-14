import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/athlete.dart';
import '../../shared/providers.dart';

class AthletesController extends Notifier<List<Athlete>> {
  @override
  List<Athlete> build() {
    return ref.read(athletesRepositoryProvider).getAll();
  }

  Future<void> add(Athlete athlete) async {
    await ref.read(athletesRepositoryProvider).add(athlete);
    state = ref.read(athletesRepositoryProvider).getAll();
  }

  Future<void> remove(String id) async {
    await ref.read(athletesRepositoryProvider).remove(id);
    state = ref.read(athletesRepositoryProvider).getAll();
  }
}

final athletesControllerProvider =
    NotifierProvider<AthletesController, List<Athlete>>(
  AthletesController.new,
);
