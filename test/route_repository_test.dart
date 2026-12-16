import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:transcar/data/transcar_repository.dart';

void main() {
  final supabase = SupabaseClient('https://example.supabase.co', 'example-key');

  test('consulta la ruta por carretera con longitud y latitud en el orden esperado', () async {
    final client = MockClient((request) async {
      expect(request.url.host, 'api.heigit.org');
      expect(request.url.path, '/openrouteservice/v2/directions/driving-car');
      expect(request.headers['Authorization'], 'test-key');
      expect(jsonDecode(request.body), {
        'coordinates': [
          [-78.5, -0.2],
          [-78.4910, -0.2105],
        ],
      });
      return http.Response(
        '{"routes":[{"summary":{"distance":1234,"duration":600}}]}',
        200,
      );
    });
    final repository = TranscarRepository(supabase, httpClient: client);
    final estimate = await repository.route(
      const LatLng(-0.2, -78.5),
      'test-key',
    );
    expect(estimate.meters, 1234);
    expect(estimate.seconds, 600);
    client.close();
  });

  test('una respuesta de error no se presenta como ruta válida', () async {
    final client = MockClient(
      (_) async => http.Response('quota exceeded', 429),
    );
    final repository = TranscarRepository(supabase, httpClient: client);
    await expectLater(
      repository.route(const LatLng(-0.2, -78.5), 'test-key'),
      throwsStateError,
    );
    client.close();
  });
}
