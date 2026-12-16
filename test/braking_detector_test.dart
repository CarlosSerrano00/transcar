import 'package:flutter_test/flutter_test.dart';
import 'package:transcar/domain/braking_detector.dart';

void main() {
  test('un pico corto no es un frenazo', () {
    final detector = BrakingDetector();
    expect(detector.addReading(6, Duration.zero), isFalse);
    expect(detector.addReading(6, const Duration(milliseconds: 100)), isFalse);
    expect(detector.addReading(0, const Duration(milliseconds: 110)), isFalse);
  });

  test(
    'una señal sostenida genera un solo evento y respeta el antirrebote',
    () {
      final detector = BrakingDetector();
      expect(detector.addReading(8, Duration.zero), isFalse);
      expect(detector.addReading(8, const Duration(milliseconds: 150)), isTrue);
      expect(
        detector.addReading(8, const Duration(milliseconds: 500)),
        isFalse,
      );
      detector.addReading(0, const Duration(milliseconds: 600));
      detector.addReading(8, const Duration(milliseconds: 700));
      expect(
        detector.addReading(8, const Duration(milliseconds: 850)),
        isFalse,
      );
      detector.addReading(0, const Duration(seconds: 2));
      detector.addReading(8, const Duration(milliseconds: 2200));
      expect(
        detector.addReading(8, const Duration(milliseconds: 2350)),
        isTrue,
      );
    },
  );

  test('cambiar de fuente conserva el antirrebote', () {
    final detector = BrakingDetector();
    detector.addReading(8, Duration.zero);
    expect(detector.addReading(8, const Duration(milliseconds: 150)), isTrue);
    detector.resetReading();
    detector.addReading(8, const Duration(milliseconds: 300));
    expect(detector.addReading(8, const Duration(milliseconds: 450)), isFalse);
  });
}
