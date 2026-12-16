import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const destination = LatLng(-0.2105, -78.4910);

class RouteEstimate {
  const RouteEstimate(this.meters, this.seconds);
  final double meters;
  final double seconds;
}

class TranscarRepository {
  TranscarRepository(this.client, {this.httpClient});
  final SupabaseClient client;
  final http.Client? httpClient;

  Stream<List<Map<String, dynamic>>> positions() => client
      .from('positions')
      .stream(primaryKey: ['id'])
      .order('created_at', ascending: false)
      .limit(1);

  Stream<List<Map<String, dynamic>>> messages() => client
      .from('messages')
      .stream(primaryKey: ['id'])
      .order('created_at');

  Stream<List<Map<String, dynamic>>> alerts() => client
      .from('braking_events')
      .stream(primaryKey: ['id'])
      .eq('is_alert', true)
      .order('created_at', ascending: false)
      .limit(1);

  Future<void> savePosition(double latitude, double longitude) async {
    await client.from('positions').insert({
      'latitude': latitude,
      'longitude': longitude,
    });
  }

  Future<void> saveBraking({
    required double magnitude,
    required bool simulated,
    double? latitude,
    double? longitude,
  }) async {
    await client.from('braking_events').insert({
      'magnitude': magnitude,
      'simulated': simulated,
      'latitude': latitude,
      'longitude': longitude,
    });
  }

  Future<void> sendMessage(String role, String text) async {
    await client.from('messages').insert({'sender': role, 'body': text});
  }

  Future<RouteEstimate> route(LatLng origin, String key) async {
    if (key.isEmpty) throw StateError('Falta configurar ORS_API_KEY');
    final uri = Uri.parse(
      'https://api.heigit.org/openrouteservice/v2/directions/driving-car',
    );
    final headers = {'Authorization': key, 'Content-Type': 'application/json'};
    final body = jsonEncode({
      'coordinates': [
        [origin.longitude, origin.latitude],
        [destination.longitude, destination.latitude],
      ],
    });
    final response = await (httpClient == null
            ? http.post(uri, headers: headers, body: body)
            : httpClient!.post(uri, headers: headers, body: body))
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw StateError('Error de rutas HTTP ${response.statusCode}');
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final routes = json['routes'] as List<dynamic>;
    if (routes.isEmpty) throw StateError('La API no devolvió una ruta');
    final summary = (routes.first as Map<String, dynamic>)['summary']
        as Map<String, dynamic>;
    return RouteEstimate(
      (summary['distance'] as num).toDouble(),
      (summary['duration'] as num).toDouble(),
    );
  }
}
