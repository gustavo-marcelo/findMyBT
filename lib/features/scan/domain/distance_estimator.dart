import 'dart:math' as math;

class DistanceEstimator {
  const DistanceEstimator();

  /// Estimates distance in meters from RSSI using log-distance path loss model.
  /// d = 10 ^ ((txPower - rssi) / (10 * n))
  double estimateMeters({
    required int rssi,
    required int txPowerAt1m,
    required double pathLossExponent,
  }) {
    final exponent = (txPowerAt1m - rssi) / (10 * pathLossExponent);
    final raw = math.pow(10, exponent).toDouble();
    if (raw.isNaN || raw.isInfinite) return 99.0;
    return raw.clamp(0.1, 99.0);
  }

  double smoothDistance(double? previous, double current) {
    if (previous == null) return current;
    // Exponential smoothing to reduce RSSI jitter.
    return (previous * 0.7) + (current * 0.3);
  }

  String formatMeters(double meters) {
    if (meters >= 20) return '> 20 m';
    if (meters >= 10) return '${meters.toStringAsFixed(1)} m';
    return '${meters.toStringAsFixed(2)} m';
  }

  String proximityLabel(double meters) {
    if (meters <= 1.0) return 'Muito perto';
    if (meters <= 3.0) return 'Perto';
    if (meters <= 8.0) return 'Médio';
    return 'Longe';
  }
}
