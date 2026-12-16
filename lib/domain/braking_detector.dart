class BrakingDetector {
  BrakingDetector({
    this.threshold = 5.0,
    this.minimumDuration = const Duration(milliseconds: 150),
    this.cooldown = const Duration(seconds: 2),
  });

  final double threshold;
  final Duration minimumDuration;
  final Duration cooldown;
  Duration? _aboveSince;
  Duration? _lastEvent;
  bool _latched = false;

  bool addReading(double magnitude, Duration elapsed) {
    if (magnitude < threshold) {
      _aboveSince = null;
      _latched = false;
      return false;
    }
    _aboveSince ??= elapsed;
    if (_latched || elapsed - _aboveSince! < minimumDuration) return false;
    _latched = true;
    if (_lastEvent != null && elapsed - _lastEvent! < cooldown) return false;
    _lastEvent = elapsed;
    return true;
  }

  void resetReading() {
    _aboveSince = null;
    _latched = false;
  }
}
