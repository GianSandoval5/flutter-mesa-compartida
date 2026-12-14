import 'package:flutter_test/flutter_test.dart';
import 'package:mesa_compartida/features/gatherings/presentation/gathering_store.dart';
import '../support/fixtures.dart';

void main() {
  test('carga, guarda y elimina sin perder separación', () async {
    final repository = MemoryRepository(
        gatherings: [fixtureGathering()], dishes: [fixtureDish()]);
    final store = GatheringStore(repository);
    await store.refresh();
    expect(store.forEvent('event-1'), hasLength(1));
    await store.saveDish(fixtureDish(name: 'Actualizado'));
    expect(store.dishes.single.name, 'Actualizado');
    await store.deleteGathering('event-1');
    expect(store.gatherings, isEmpty);
  });
  test('expone error y recupera loading', () async {
    final store = GatheringStore(
        MemoryRepository(failure: Exception('servicio detenido')));
    await store.refresh();
    expect(store.error, contains('servicio detenido'));
    expect(store.loading, isFalse);
  });
}
