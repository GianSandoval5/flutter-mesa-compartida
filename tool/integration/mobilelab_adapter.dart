import 'dart:convert';
import 'dart:io';

Future<HttpClientResponse> request(String method, Uri uri,
    {Map<String, dynamic>? body}) async {
  final client = HttpClient();
  try {
    final req = await client.openUrl(method, uri);
    req.headers.contentType = ContentType.json;
    if (body != null) req.write(jsonEncode(body));
    final response = await req.close();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final text = await utf8.decoder.bind(response).join();
      throw StateError('$method $uri -> ${response.statusCode}: $text');
    }
    return response;
  } finally {
    client.close();
  }
}

Future<Map<String, dynamic>> readJson(HttpClientResponse response) async =>
    jsonDecode(await utf8.decoder.bind(response).join())
        as Map<String, dynamic>;

Future<void> main(List<String> args) async {
  if (args.length != 2) {
    throw ArgumentError('Uso: adapter URL write|restart');
  }
  final base = args[0];
  const eventId = 'integration-gathering';
  const dishId = 'integration-dish';
  final eventUri = Uri.parse('$base/api/gatherings/$eventId');
  final dishUri = Uri.parse('$base/api/dish-commitments/$dishId');
  if (args[1] == 'write') {
    final event = await readJson(await request('PUT', eventUri, body: {
      'id': eventId,
      'title': 'Mesa sintética de integración',
      'place': 'Sandbox',
      'startsAt': '2026-12-14T10:00:00.000Z',
      'guests': 6,
      'status': 'planning',
      'note': 'Dato sintético',
      'demo': true
    }));
    final dish = await readJson(await request('PUT', dishUri, body: {
      'id': dishId,
      'gatheringId': eventId,
      'name': 'Aporte sintético',
      'person': 'Persona Demo',
      'category': 'main',
      'servings': 6,
      'status': 'promised',
      'dietaryNote': 'Dato sintético',
      'demo': true
    }));
    if (event['id'] != eventId || dish['id'] != dishId) {
      throw StateError('PUT no confirmó los documentos');
    }
    return;
  }
  if (args[1] == 'restart') {
    final event = await readJson(await request('GET', eventUri));
    final dish = await readJson(await request('GET', dishUri));
    if (event['guests'] != 6 || dish['servings'] != 6) {
      throw StateError('Los documentos no sobrevivieron al reinicio');
    }
    await request('DELETE', dishUri);
    await request('DELETE', eventUri);
    return;
  }
  throw ArgumentError('Fase desconocida');
}
