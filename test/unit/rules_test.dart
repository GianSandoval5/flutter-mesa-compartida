import 'package:flutter_test/flutter_test.dart';
import 'package:mesa_compartida/features/gatherings/domain/models.dart';
import '../support/fixtures.dart';

void main() {
  group('reglas de mesa compartida', () {
    test('valida reunión y aporte', () {
      expect(
          () => validateGathering(Gathering(
              id: '',
              title: 'x',
              place: '',
              startsAt: fixedNow,
              guests: 1,
              status: GatheringStatus.planning)),
          throwsFormatException);
      expect(
          () => validateDish(DishCommitment(
              id: '',
              gatheringId: '',
              name: '',
              person: '',
              category: DishCategory.main,
              servings: 0,
              status: DishStatus.promised)),
          throwsFormatException);
    });
    test('evita duplicados sin depender de mayúsculas', () {
      expect(
          () => addDish([fixtureDish()],
              fixtureDish(id: 'dish-2', name: '  ENSALADA DE MUESTRA ')),
          throwsStateError);
      expect(addDish([], fixtureDish()).id, 'dish-1');
    });
    test('avanza aporte y no reabre una llegada', () {
      expect(advanceDish(fixtureDish()).status, DishStatus.ready);
      expect(advanceDish(fixtureDish(status: DishStatus.ready)).status,
          DishStatus.arrived);
      expect(() => advanceDish(fixtureDish(status: DishStatus.arrived)),
          throwsStateError);
    });
    test('abre recepción con aportes y cierra cuando todos llegaron', () {
      final event = fixtureGathering();
      expect(() => openArrivals(event, []), throwsStateError);
      final receiving = openArrivals(event, [fixtureDish()]);
      expect(receiving.status, GatheringStatus.arrivals);
      expect(
          () => closeGathering(receiving, [fixtureDish()]), throwsStateError);
      expect(
          closeGathering(receiving, [fixtureDish(status: DishStatus.arrived)])
              .status,
          GatheringStatus.closed);
    });
    test('calcula porciones y cobertura explicable', () {
      final dishes = [
        fixtureDish(),
        fixtureDish(id: 'dish-2', name: 'Bebida', status: DishStatus.ready)
      ];
      expect(totalServings(dishes), 8);
      expect(coverageFor(fixtureGathering(), dishes), 1);
    });
  });
}
