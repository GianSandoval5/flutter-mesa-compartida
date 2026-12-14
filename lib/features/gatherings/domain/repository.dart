import 'models.dart';

abstract interface class GatheringRepository {
  Future<GatheringSnapshot> load();
  Future<Gathering> saveGathering(Gathering value);
  Future<DishCommitment> saveDish(DishCommitment value);
  Future<void> deleteGathering(String id);
}
