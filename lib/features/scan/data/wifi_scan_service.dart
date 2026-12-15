import 'dart:async';

import 'package:wifi_scan/wifi_scan.dart';

class WifiDeviceHit {
  final String id;
  final String name;
  final int rssi;
  final int? frequencyMhz;

  const WifiDeviceHit({
    required this.id,
    required this.name,
    required this.rssi,
    this.frequencyMhz,
  });
}

class WifiScanService {
  final _controller = StreamController<List<WifiDeviceHit>>.broadcast();
  Timer? _timer;
  StreamSubscription<List<WiFiAccessPoint>>? _sub;
  bool _running = false;

  Stream<List<WifiDeviceHit>> get stream => _controller.stream;

  Future<bool> canScan() async {
    final can = await WiFiScan.instance.canStartScan(askPermissions: false);
    return can == CanStartScan.yes;
  }

  Future<String?> start() async {
    if (_running) return null;
    final can = await WiFiScan.instance.canStartScan(askPermissions: false);
    if (can != CanStartScan.yes) {
      return _mapCanStart(can);
    }

    _running = true;
    _sub?.cancel();
    _sub = WiFiScan.instance.onScannedResultsAvailable.listen((results) {
      _emit(results);
    });

    // Trigger initial scan and then periodic scans.
    await _triggerScan();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      _triggerScan();
    });
    return null;
  }

  Future<void> _triggerScan() async {
    if (!_running) return;
    try {
      final can = await WiFiScan.instance.canStartScan(askPermissions: false);
      if (can == CanStartScan.yes) {
        await WiFiScan.instance.startScan();
      }
      final results = await WiFiScan.instance.getScannedResults();
      _emit(results);
    } catch (_) {
      // Ignore transient scan errors; next tick will retry.
    }
  }

  void _emit(List<WiFiAccessPoint> results) {
    final mapped = <String, WifiDeviceHit>{};
    for (final ap in results) {
      final ssid = ap.ssid.trim();
      final bssid = ap.bssid.trim();
      final name = ssid.isNotEmpty ? ssid : 'Rede oculta/desconhecida';
      final id = bssid.isNotEmpty ? 'wifi:$bssid' : 'wifi:$name:${ap.frequency}';
      mapped[id] = WifiDeviceHit(
        id: id,
        name: name,
        rssi: ap.level,
        frequencyMhz: ap.frequency,
      );
    }
    final list = mapped.values.toList()
      ..sort((a, b) => b.rssi.compareTo(a.rssi));
    _controller.add(list);
  }

  String _mapCanStart(CanStartScan can) {
    return switch (can) {
      CanStartScan.notSupported => 'Wi-Fi scan não suportado neste dispositivo.',
      CanStartScan.noLocationPermissionRequired =>
        'Permissão de localização necessária para Wi-Fi.',
      CanStartScan.noLocationPermissionDenied =>
        'Permissão de localização negada para Wi-Fi.',
      CanStartScan.noLocationPermissionUpgradeAccuracy =>
        'Permissão de localização precisa necessária para Wi-Fi.',
      CanStartScan.noLocationServiceDisabled =>
        'Ative a localização para escanear Wi-Fi.',
      CanStartScan.failed => 'Falha ao iniciar scan de Wi-Fi.',
      CanStartScan.yes => 'OK',
    };
  }

  Future<void> stop() async {
    _running = false;
    _timer?.cancel();
    _timer = null;
    await _sub?.cancel();
    _sub = null;
  }

  Future<void> dispose() async {
    await stop();
    await _controller.close();
  }
}
