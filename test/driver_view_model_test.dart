import 'package:flutter_test/flutter_test.dart';
import 'package:transcar/data/transcar_repository.dart';
import 'package:transcar/presentation/driver_view_model.dart';

class FakeRepository implements TranscarRepository {
  final List<bool> simulatedEvents = [];

  @override
  Future<void> saveBraking({
    required double magnitude,
    required bool simulated,
    double? latitude,
    double? longitude,
  }) async {
    simulatedEvents.add(simulated);
    expect(latitude, isNull);
    expect(longitude, isNull);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('el botón simula eventos completos sin posición disponible', () async {
    final repository = FakeRepository();
    final model = DriverViewModel(repository);
    addTearDown(model.dispose);

    model.setSimulated(true);
    model.simulateBraking();
    await Future<void>.delayed(const Duration(milliseconds: 450));
    expect(repository.simulatedEvents, [true]);
    expect(model.status, 'Frenazo guardado sin ubicación disponible.');

    await Future<void>.delayed(const Duration(seconds: 2));
    model.simulateBraking();
    await Future<void>.delayed(const Duration(milliseconds: 450));
    expect(repository.simulatedEvents, [true, true]);
  });
}
