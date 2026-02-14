import 'athlete.dart';

abstract class AthletesRepository {
  List<Athlete> getAll();
  Athlete? getById(String id);
  Future<void> add(Athlete athlete);
  Future<void> remove(String id);
}
