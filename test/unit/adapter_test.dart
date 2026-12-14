import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mesa_compartida/features/gatherings/data/dto.dart';
import 'package:mesa_compartida/features/gatherings/data/mobilelab_repository.dart';
import '../support/fixtures.dart';

void main() {
  test('carga ambas colecciones declaradas', () async {
    final client = MockClient((request) async => request.url.path ==
            '/api/gatherings'
        ? http.Response(
            jsonEncode([GatheringDto.fromDomain(fixtureGathering())]), 200)
        : http.Response(jsonEncode([DishDto.fromDomain(fixtureDish())]), 200));
    final snapshot = await MobileLabGatheringRepository(
            endpoint: 'http://local', client: client)
        .load();
    expect(snapshot.gatherings, hasLength(1));
    expect(snapshot.dishes, hasLength(1));
  });
  test('guarda con PUT y elimina id escapado', () async {
    final calls = <String>[];
    final client = MockClient((request) async {
      calls.add('${request.method} ${request.url}');
      if (request.method == 'DELETE') return http.Response('', 204);
      return http.Response(request.body, 200);
    });
    final repository =
        MobileLabGatheringRepository(endpoint: 'http://local', client: client);
    await repository.saveGathering(fixtureGathering(id: 'con espacio'));
    await repository.saveDish(fixtureDish());
    await repository.deleteGathering('con espacio');
    expect(
        calls.first, contains('PUT http://local/api/gatherings/con%20espacio'));
    expect(calls.last, contains('DELETE'));
  });
  test('traduce HTTP, JSON y timeout', () async {
    final httpFailure = MobileLabGatheringRepository(
        endpoint: 'http://local',
        client: MockClient((_) async => http.Response('{}', 503)));
    expect(httpFailure.load(),
        throwsA(predicate((error) => error.toString().contains('503'))));
    final invalid = MobileLabGatheringRepository(
        endpoint: 'http://local',
        client: MockClient((_) async => http.Response('{}', 200)));
    expect(invalid.load(),
        throwsA(predicate((error) => error.toString().contains('no válidos'))));
    final timeout = MobileLabGatheringRepository(
        endpoint: 'http://local',
        timeout: const Duration(milliseconds: 1),
        client: MockClient((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          return http.Response('[]', 200);
        }));
    expect(timeout.load(),
        throwsA(predicate((error) => error.toString().contains('demoró'))));
  });
}
