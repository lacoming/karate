import '../domain/athlete.dart';
import '../domain/athletes_repository.dart';

class MockAthletesRepository implements AthletesRepository {
  final List<Athlete> _athletes = [];

  @override
  List<Athlete> getAll() => List.unmodifiable(_athletes);

  @override
  Athlete? getById(String id) {
    for (final a in _athletes) {
      if (a.id == id) return a;
    }
    return null;
  }

  @override
  Future<void> add(Athlete athlete) async {
    _athletes.add(athlete);
  }

  @override
  Future<void> remove(String id) async {
    _athletes.removeWhere((a) => a.id == id);
  }
}
