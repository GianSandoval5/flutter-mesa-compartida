import '../domain/models.dart';

class GatheringDto {
  const GatheringDto(this.json);
  final Map<String, dynamic> json;
  Gathering toDomain() => validateGathering(Gathering(
      id: json['id'] as String,
      title: json['title'] as String,
      place: json['place'] as String,
      startsAt: DateTime.parse(json['startsAt'] as String),
      guests: json['guests'] as int,
      status: GatheringStatus.values.byName(json['status'] as String),
      note: json['note'] as String? ?? '',
      demo: json['demo'] as bool? ?? false));
  static Map<String, dynamic> fromDomain(Gathering value) => {
        'id': value.id,
        'title': value.title,
        'place': value.place,
        'startsAt': value.startsAt.toUtc().toIso8601String(),
        'guests': value.guests,
        'status': value.status.name,
        'note': value.note,
        'demo': value.demo
      };
}

class DishDto {
  const DishDto(this.json);
  final Map<String, dynamic> json;
  DishCommitment toDomain() => validateDish(DishCommitment(
      id: json['id'] as String,
      gatheringId: json['gatheringId'] as String,
      name: json['name'] as String,
      person: json['person'] as String,
      category: DishCategory.values.byName(json['category'] as String),
      servings: json['servings'] as int,
      status: DishStatus.values.byName(json['status'] as String),
      dietaryNote: json['dietaryNote'] as String? ?? '',
      demo: json['demo'] as bool? ?? false));
  static Map<String, dynamic> fromDomain(DishCommitment value) => {
        'id': value.id,
        'gatheringId': value.gatheringId,
        'name': value.name,
        'person': value.person,
        'category': value.category.name,
        'servings': value.servings,
        'status': value.status.name,
        'dietaryNote': value.dietaryNote,
        'demo': value.demo
      };
}
