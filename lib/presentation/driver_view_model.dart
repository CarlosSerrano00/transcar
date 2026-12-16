import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../data/transcar_repository.dart';
import '../domain/braking_detector.dart';

class DriverViewModel extends ChangeNotifier {
  DriverViewModel(this.repository);
  final TranscarRepository repository;
  final BrakingDetector _detector = BrakingDetector();
  final Stopwatch _clock = Stopwatch()..start();
  StreamSubscription<UserAccelerometerEvent>? _sensor;
  Timer? _positionTimer;
  Timer? _simulationTimer;
  Timer? _pulseTimer;
  bool _disposed = false;
  bool _positionBusy = false;
  bool _permissionGranted = false;
  Position? _lastPosition;
  bool simulated = false;
  double reading = 0;
  double sliderValue = 0;
  String? error;
  String? status;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> start() async {
    _startRealSensor();
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        error = 'Activa la ubicación para compartir la posición del vehículo.';
        _notify();
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (_disposed) return;
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        error = 'La ubicación se necesita para compartir la posición del vehículo con el supervisor durante el traslado y registrar los frenazos. Activa el permiso en ajustes.';
        _notify();
        return;
      }
      _permissionGranted = true;
      _positionTimer = Timer.periodic(
        const Duration(seconds: 15),
        (_) => _sendPosition(),
      );
      await _sendPosition();
    } catch (exception) {
      error = 'No se pudo obtener la ubicación: $exception';
      _notify();
    }
  }

  void _startRealSensor() {
    _sensor =
        userAccelerometerEventStream(
          samplingPeriod: const Duration(milliseconds: 50),
        ).listen(
          (event) {
            if (!simulated) {
              _accept(
                math.sqrt(
                  event.x * event.x + event.y * event.y + event.z * event.z,
                ),
              );
            }
          },
          onError: (Object exception) {
            error = 'No se pudo leer el sensor: $exception';
            _notify();
          },
        );
  }

  Future<void> _sendPosition() async {
    if (_positionBusy || _disposed || !_permissionGranted) return;
    _positionBusy = true;
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
      if (_disposed) return;
      _lastPosition = position;
      await repository.savePosition(position.latitude, position.longitude);
    } catch (exception) {
      error = 'No se pudo enviar la posición: $exception';
      _notify();
    } finally {
      _positionBusy = false;
    }
  }

  void _accept(double value) {
    if (_disposed) return;
    reading = value;
    if (_detector.addReading(value, _clock.elapsed)) _saveEvent(value);
    _notify();
  }

  Future<void> _saveEvent(double value) async {
    final lastPosition = _lastPosition;
    final location =
        lastPosition != null &&
            DateTime.now().difference(lastPosition.timestamp) <=
                const Duration(seconds: 30)
        ? lastPosition
        : null;
    final source = simulated;
    try {
      await repository.saveBraking(
        magnitude: value,
        simulated: source,
        latitude: location?.latitude,
        longitude: location?.longitude,
      );
      status = location == null
          ? 'Frenazo guardado sin ubicación disponible.'
          : 'Frenazo guardado.';
    } catch (exception) {
      error = 'No se pudo guardar el frenazo: $exception';
    }
    _notify();
  }

  void setSimulated(bool value) {
    if (simulated == value) return;
    simulated = value;
    _sensor?.cancel();
    _simulationTimer?.cancel();
    _pulseTimer?.cancel();
    _detector.resetReading();
    reading = 0;
    if (value) {
      _simulationTimer = Timer.periodic(
        const Duration(milliseconds: 50),
        (_) => _accept(sliderValue),
      );
    } else {
      _startRealSensor();
    }
    _notify();
  }

  void setSlider(double value) {
    sliderValue = value;
    _notify();
  }

  void simulateBraking() {
    if (!simulated) return;
    _pulseTimer?.cancel();
    sliderValue = 0;
    _accept(0);
    sliderValue = 8;
    _pulseTimer = Timer(const Duration(milliseconds: 300), () {
      sliderValue = 0;
      _accept(0);
    });
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    _sensor?.cancel();
    _positionTimer?.cancel();
    _simulationTimer?.cancel();
    _pulseTimer?.cancel();
    super.dispose();
  }
}
