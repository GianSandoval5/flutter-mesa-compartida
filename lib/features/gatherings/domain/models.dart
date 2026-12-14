enum GatheringStatus { planning, arrivals, closed }

enum DishCategory { main, side, dessert, drink, supplies }

enum DishStatus { promised, ready, arrived }

class Gathering {
  const Gathering(
      {required this.id,
      required this.title,
      required this.place,
      required this.startsAt,
      required this.guests,
      required this.status,
      this.note = '',
      this.demo = false});
  final String id;
  final String title;
  final String place;
  final DateTime startsAt;
  final int guests;
  final GatheringStatus status;
  final String note;
  final bool demo;

  Gathering copyWith({GatheringStatus? status}) => Gathering(
      id: id,
      title: title,
      place: place,
      startsAt: startsAt,
      guests: guests,
      status: status ?? this.status,
      note: note,
      demo: demo);
}

class DishCommitment {
  const DishCommitment(
      {required this.id,
      required this.gatheringId,
      required this.name,
      required this.person,
      required this.category,
      required this.servings,
      required this.status,
      this.dietaryNote = '',
      this.demo = false});
  final String id;
  final String gatheringId;
  final String name;
  final String person;
  final DishCategory category;
  final int servings;
  final DishStatus status;
  final String dietaryNote;
  final bool demo;

  DishCommitment copyWith({DishStatus? status}) => DishCommitment(
      id: id,
      gatheringId: gatheringId,
      name: name,
      person: person,
      category: category,
      servings: servings,
      status: status ?? this.status,
      dietaryNote: dietaryNote,
      demo: demo);
}

class GatheringSnapshot {
  const GatheringSnapshot({required this.gatherings, required this.dishes});
  final List<Gathering> gatherings;
  final List<DishCommitment> dishes;
}

Gathering validateGathering(Gathering value) {
  if (value.id.trim().isEmpty ||
      value.title.trim().length < 3 ||
      value.title.length > 80 ||
      value.place.trim().length < 2 ||
      value.place.length > 100 ||
      value.guests < 2 ||
      value.guests > 200 ||
      value.note.length > 240) {
    throw const FormatException('Reunión inválida');
  }
  return value;
}

DishCommitment validateDish(DishCommitment value) {
  if (value.id.trim().isEmpty ||
      value.gatheringId.trim().isEmpty ||
      value.name.trim().length < 2 ||
      value.name.length > 80 ||
      value.person.trim().length < 2 ||
      value.person.length > 60 ||
      value.servings < 1 ||
      value.servings > 200 ||
      value.dietaryNote.length > 160) {
    throw const FormatException('Aporte inválido');
  }
  return value;
}

DishCommitment addDish(List<DishCommitment> current, DishCommitment value) {
  validateDish(value);
  final normalized = value.name.trim().toLowerCase();
  if (current.any((item) =>
      item.gatheringId == value.gatheringId &&
      item.name.trim().toLowerCase() == normalized)) {
    throw StateError('Ya existe un aporte con ese nombre');
  }
  return value;
}

DishCommitment advanceDish(DishCommitment value) => switch (value.status) {
      DishStatus.promised => value.copyWith(status: DishStatus.ready),
      DishStatus.ready => value.copyWith(status: DishStatus.arrived),
      DishStatus.arrived => throw StateError('El aporte ya llegó'),
    };

Gathering openArrivals(Gathering value, List<DishCommitment> dishes) {
  if (value.status != GatheringStatus.planning) {
    throw StateError('La recepción ya fue iniciada');
  }
  if (!dishes.any((item) => item.gatheringId == value.id)) {
    throw StateError('Añade al menos un aporte');
  }
  return value.copyWith(status: GatheringStatus.arrivals);
}

Gathering closeGathering(Gathering value, List<DishCommitment> dishes) {
  final related = dishes.where((item) => item.gatheringId == value.id).toList();
  if (value.status != GatheringStatus.arrivals ||
      related.any((item) => item.status != DishStatus.arrived)) {
    throw StateError('Confirma la llegada de todos los aportes');
  }
  return value.copyWith(status: GatheringStatus.closed);
}

int totalServings(Iterable<DishCommitment> dishes) =>
    dishes.fold(0, (sum, item) => sum + item.servings);
double coverageFor(Gathering event, Iterable<DishCommitment> dishes) =>
    event.guests == 0 ? 0 : totalServings(dishes) / event.guests;

String categoryLabel(DishCategory value) => switch (value) {
      DishCategory.main => 'Plato principal',
      DishCategory.side => 'Acompañamiento',
      DishCategory.dessert => 'Postre',
      DishCategory.drink => 'Bebida',
      DishCategory.supplies => 'Insumos'
    };
String dishStatusLabel(DishStatus value) => switch (value) {
      DishStatus.promised => 'Comprometido',
      DishStatus.ready => 'Listo',
      DishStatus.arrived => 'Llegó'
    };
String gatheringStatusLabel(GatheringStatus value) => switch (value) {
      GatheringStatus.planning => 'Planificando',
      GatheringStatus.arrivals => 'Recibiendo',
      GatheringStatus.closed => 'Cerrada'
    };
