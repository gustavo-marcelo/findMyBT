enum SignalKind { bluetooth, wifi }

extension SignalKindX on SignalKind {
  String get label => switch (this) {
        SignalKind.bluetooth => 'Bluetooth',
        SignalKind.wifi => 'Wi-Fi',
      };

  String get shortLabel => switch (this) {
        SignalKind.bluetooth => 'BT',
        SignalKind.wifi => 'WF',
      };
}

class SignalSource {
  final String id;
  final String name;
  final SignalKind kind;
  final int rssi;
  final double distanceMeters;
  final DateTime lastSeen;
  final String? details;
  final double? frequencyMhz;

  const SignalSource({
    required this.id,
    required this.name,
    required this.kind,
    required this.rssi,
    required this.distanceMeters,
    required this.lastSeen,
    this.details,
    this.frequencyMhz,
  });

  SignalSource copyWith({
    String? id,
    String? name,
    SignalKind? kind,
    int? rssi,
    double? distanceMeters,
    DateTime? lastSeen,
    String? details,
    double? frequencyMhz,
  }) {
    return SignalSource(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      rssi: rssi ?? this.rssi,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      lastSeen: lastSeen ?? this.lastSeen,
      details: details ?? this.details,
      frequencyMhz: frequencyMhz ?? this.frequencyMhz,
    );
  }
}
