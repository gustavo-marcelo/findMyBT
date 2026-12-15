import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BluetoothDeviceHit {
  final String id;
  final String name;
  final int rssi;

  const BluetoothDeviceHit({
    required this.id,
    required this.name,
    required this.rssi,
  });
}

class BluetoothScanService {
  StreamSubscription<List<ScanResult>>? _sub;
  final _controller = StreamController<List<BluetoothDeviceHit>>.broadcast();
  final Map<String, BluetoothDeviceHit> _latest = {};

  Stream<List<BluetoothDeviceHit>> get stream => _controller.stream;

  Future<bool> isSupported() => FlutterBluePlus.isSupported;

  Future<bool> isOn() async {
    final state = await FlutterBluePlus.adapterState.first;
    return state == BluetoothAdapterState.on;
  }

  Stream<BluetoothAdapterState> get adapterState => FlutterBluePlus.adapterState;

  Future<void> start() async {
    _latest.clear();
    await FlutterBluePlus.startScan(
      timeout: null,
      continuousUpdates: true,
      androidScanMode: AndroidScanMode.lowLatency,
    );
    await _sub?.cancel();
    _sub = FlutterBluePlus.scanResults.listen((results) {
      for (final r in results) {
        final id = r.device.remoteId.str;
        final platformName = r.device.platformName.trim();
        final advName = r.advertisementData.advName.trim();
        final name = platformName.isNotEmpty
            ? platformName
            : (advName.isNotEmpty ? advName : 'Dispositivo desconhecido');
        _latest[id] = BluetoothDeviceHit(id: id, name: name, rssi: r.rssi);
      }
      _controller.add(_latest.values.toList());
    });
  }

  Future<void> stop() async {
    await FlutterBluePlus.stopScan();
    await _sub?.cancel();
    _sub = null;
  }

  Future<void> dispose() async {
    await stop();
    await _controller.close();
  }
}
