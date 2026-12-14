import 'package:flutter/foundation.dart';
import '../domain/models.dart';
import '../domain/repository.dart';

class GatheringStore extends ChangeNotifier {
  GatheringStore(this._repository);
  final GatheringRepository _repository;
  List<Gathering> gatherings = [];
  List<DishCommitment> dishes = [];
  bool loading = false;
  String? error;
  Gathering? byId(String id) {
    for (final item in gatherings) {
      if (item.id == id) return item;
    }
    return null;
  }

  List<DishCommitment> forEvent(String id) =>
      dishes.where((item) => item.gatheringId == id).toList();
  Future<void> refresh() => _run(() async {
        final value = await _repository.load();
        gatherings = value.gatherings;
        dishes = value.dishes;
      });
  Future<bool> saveGathering(Gathering value) async {
    var ok = false;
    await _run(() async {
      final saved = await _repository.saveGathering(value);
      gatherings = [...gatherings.where((item) => item.id != saved.id), saved];
      ok = true;
    });
    return ok;
  }

  Future<bool> saveDish(DishCommitment value) async {
    var ok = false;
    await _run(() async {
      final saved = await _repository.saveDish(value);
      dishes = [...dishes.where((item) => item.id != saved.id), saved];
      ok = true;
    });
    return ok;
  }

  Future<bool> deleteGathering(String id) async {
    var ok = false;
    await _run(() async {
      await _repository.deleteGathering(id);
      gatherings = gatherings.where((item) => item.id != id).toList();
      ok = true;
    });
    return ok;
  }

  Future<void> _run(Future<void> Function() operation) async {
    if (loading) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      await operation();
    } catch (caught) {
      error = caught.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
