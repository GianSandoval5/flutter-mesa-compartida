import 'package:mesa_compartida/features/gatherings/domain/models.dart';
import 'package:mesa_compartida/features/gatherings/domain/repository.dart';

final fixedNow = DateTime.utc(2026, 12, 13, 15);
Gathering fixtureGathering(
        {String id = 'event-1',
        GatheringStatus status = GatheringStatus.planning}) =>
    Gathering(
        id: id,
        title: 'Almuerzo de demostración',
        place: 'Patio de muestra',
        startsAt: fixedNow.add(const Duration(days: 2)),
        guests: 8,
        status: status,
        note: 'Datos sintéticos');
DishCommitment fixtureDish(
        {String id = 'dish-1',
        String name = 'Ensalada de muestra',
        DishStatus status = DishStatus.promised}) =>
    DishCommitment(
        id: id,
        gatheringId: 'event-1',
        name: name,
        person: 'Persona Demo',
        category: DishCategory.side,
        servings: 4,
        status: status,
        dietaryNote: 'Información sintética');

class MemoryRepository implements GatheringRepository {
  MemoryRepository(
      {List<Gathering>? gatherings, List<DishCommitment>? dishes, this.failure})
      : gatherings = [...?gatherings],
        dishes = [...?dishes];
  List<Gathering> gatherings;
  List<DishCommitment> dishes;
  final Object? failure;
  void check() {
    if (failure != null) throw failure!;
  }

  @override
  Future<GatheringSnapshot> load() async {
    check();
    return GatheringSnapshot(gatherings: [...gatherings], dishes: [...dishes]);
  }

  @override
  Future<Gathering> saveGathering(Gathering value) async {
    check();
    gatherings = [...gatherings.where((item) => item.id != value.id), value];
    return value;
  }

  @override
  Future<DishCommitment> saveDish(DishCommitment value) async {
    check();
    dishes = [...dishes.where((item) => item.id != value.id), value];
    return value;
  }

  @override
  Future<void> deleteGathering(String id) async {
    check();
    gatherings = gatherings.where((item) => item.id != id).toList();
  }
}
