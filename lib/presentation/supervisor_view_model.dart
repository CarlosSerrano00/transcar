import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import '../data/transcar_repository.dart';

class SupervisorViewModel extends ChangeNotifier {
  SupervisorViewModel(this.repository, this.orsKey);
  final TranscarRepository repository;
  final String orsKey;
  StreamSubscription<List<Map<String, dynamic>>>? _positions;
  StreamSubscription<List<Map<String, dynamic>>>? _alerts;
  bool _disposed = false;
  bool _initialRouteRequested = false;
  LatLng? position;
  RouteEstimate? estimate;
  bool loadingRoute = false;
  bool routeFailed = false;
  String? error;
  Map<String, dynamic>? latestAlert;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void start() {
    _positions = repository.positions().listen((rows) {
      if (rows.isEmpty) return;
      final row = rows.first;
      position = LatLng(
        (row['latitude'] as num).toDouble(),
        (row['longitude'] as num).toDouble(),
      );
      if (!_initialRouteRequested) {
        _initialRouteRequested = true;
        refreshRoute();
      }
      _notify();
    }, onError: (Object exception) {
      error = 'No se pudo recibir la posición: $exception';
      _notify();
    });
    _alerts = repository.alerts().listen((rows) {
      latestAlert = rows.isEmpty ? null : rows.first;
      _notify();
    }, onError: (Object exception) {
      error = 'No se pudieron recibir las alertas: $exception';
      _notify();
    });
  }

  Future<void> refreshRoute() async {
    final origin = position;
    if (origin == null || loadingRoute) return;
    loadingRoute = true;
    routeFailed = false;
    _notify();
    try {
      estimate = await repository.route(origin, orsKey);
    } catch (exception) {
      debugPrint('Error al calcular la ruta: $exception');
      estimate = null;
      routeFailed = true;
    } finally {
      loadingRoute = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _positions?.cancel();
    _alerts?.cancel();
    super.dispose();
  }
}
