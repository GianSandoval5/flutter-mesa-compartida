import 'package:flutter_test/flutter_test.dart';
import 'package:mesa_compartida/features/gatherings/data/dto.dart';
import '../support/fixtures.dart';

void main() {
  test('serializa y restaura reunión', () {
    final original = fixtureGathering();
    expect(GatheringDto(GatheringDto.fromDomain(original)).toDomain().title,
        original.title);
  });
  test('serializa y restaura aporte', () {
    final original = fixtureDish();
    final restored = DishDto(DishDto.fromDomain(original)).toDomain();
    expect(restored.category, original.category);
    expect(restored.servings, 4);
  });
}
