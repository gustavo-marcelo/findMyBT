import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/bluetooth_scan_service.dart';
import '../../data/permission_service.dart';
import '../../data/wifi_scan_service.dart';
import '../../domain/distance_estimator.dart';
import '../../domain/signal_source.dart';

class ScanState {
  final bool isScanning;
  final bool isInitializing;
  final bool permissionsGranted;
  final String? errorMessage;
  final List<SignalSource> sources;
  final String? selectedSourceId;
  final DateTime? lastUpdated;

  const ScanState({
    this.isScanning = false,
    this.isInitializing = false,
    this.permissionsGranted = false,
    this.errorMessage,
    this.sources = const [],
    this.selectedSourceId,
    this.lastUpdated,
  });

  ScanState copyWith({
    bool? isScanning,
    bool? isInitializing,
    bool? permissionsGranted,
    String? errorMessage,
    bool clearError = false,
    List<SignalSource>? sources,
    String? selectedSourceId,
    bool clearSelected = false,
    DateTime? lastUpdated,
  }) {
    return ScanState(
      isScanning: isScanning ?? this.isScanning,
      isInitializing: isInitializing ?? this.isInitializing,
      permissionsGranted: permissionsGranted ?? this.permissionsGranted,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      sources: sources ?? this.sources,
      selectedSourceId:
          clearSelected ? null : (selectedSourceId ?? this.selectedSourceId),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  SignalSource? get selected {
    if (selectedSourceId == null) return null;
    for (final s in sources) {
      if (s.id == selectedSourceId) return s;
    }
    return null;
  }
}

final permissionServiceProvider = Provider<PermissionService>((ref) {
  return PermissionService();
});

final distanceEstimatorProvider = Provider<DistanceEstimator>((ref) {
  return const DistanceEstimator();
});

final bluetoothScanServiceProvider = Provider<BluetoothScanService>((ref) {
  final service = BluetoothScanService();
  ref.onDispose(service.dispose);
  return service;
});

final wifiScanServiceProvider = Provider<WifiScanService>((ref) {
  final service = WifiScanService();
  ref.onDispose(service.dispose);
  return service;
});

final scanControllerProvider =
    NotifierProvider<ScanController, ScanState>(ScanController.new);

class ScanController extends Notifier<ScanState> {
  StreamSubscription<List<BluetoothDeviceHit>>? _btSub;
  StreamSubscription<List<WifiDeviceHit>>? _wifiSub;
  final Map<String, SignalSource> _byId = {};
  final Map<String, double> _smoothed = {};

  // Heuristic reference values (approximate).
  static const int _btTxPower = -59; // typical BLE at 1m
  static const double _btN = 2.2;
  static const int _wifiTxPower = -40; // rough AP tx reference
  static const double _wifiN = 2.8;

  @override
  ScanState build() {
    ref.onDispose(() {
      _btSub?.cancel();
      _wifiSub?.cancel();
    });
    return const ScanState();
  }

  PermissionService get _permissions => ref.read(permissionServiceProvider);
  DistanceEstimator get _estimator => ref.read(distanceEstimatorProvider);
  BluetoothScanService get _bt => ref.read(bluetoothScanServiceProvider);
  WifiScanService get _wifi => ref.read(wifiScanServiceProvider);

  Future<void> initialize() async {
    state = state.copyWith(isInitializing: true, clearError: true);
    final granted = await _permissions.requestScanPermissions();
    state = state.copyWith(
      isInitializing: false,
      permissionsGranted: granted,
      errorMessage: granted
          ? null
          : 'Permissões necessárias não concedidas. Conceda Bluetooth, Localização e Wi-Fi para escanear.',
    );
  }

  Future<void> toggleScan() async {
    if (state.isScanning) {
      await stopScan();
    } else {
      await startScan();
    }
  }

  Future<void> startScan() async {
    state = state.copyWith(isInitializing: true, clearError: true);
    final granted = await _permissions.requestScanPermissions();
    if (!granted) {
      state = state.copyWith(
        isInitializing: false,
        permissionsGranted: false,
        errorMessage:
            'Permissões negadas. Habilite Bluetooth, Localização e Wi-Fi nas configurações.',
      );
      return;
    }

    final btSupported = await _bt.isSupported();
    if (!btSupported) {
      state = state.copyWith(
        isInitializing: false,
        permissionsGranted: true,
        errorMessage: 'Bluetooth não suportado neste dispositivo.',
      );
      return;
    }
    final btOn = await _bt.isOn();
    if (!btOn) {
      state = state.copyWith(
        isInitializing: false,
        permissionsGranted: true,
        errorMessage: 'Ligue o Bluetooth para iniciar a busca.',
      );
      return;
    }

    _byId.clear();
    _smoothed.clear();
    _btSub?.cancel();
    _wifiSub?.cancel();

    _btSub = _bt.stream.listen(_onBluetoothHits);
    _wifiSub = _wifi.stream.listen(_onWifiHits);

    await _bt.start();
    final wifiError = await _wifi.start();

    state = state.copyWith(
      isInitializing: false,
      isScanning: true,
      permissionsGranted: true,
      sources: [],
      lastUpdated: DateTime.now(),
      errorMessage: wifiError, // BT ok but Wi-Fi may have issues; show soft warning.
    );
  }

  Future<void> stopScan() async {
    await _bt.stop();
    await _wifi.stop();
    await _btSub?.cancel();
    await _wifiSub?.cancel();
    _btSub = null;
    _wifiSub = null;
    state = state.copyWith(isScanning: false);
  }

  void _onBluetoothHits(List<BluetoothDeviceHit> hits) {
    final now = DateTime.now();
    for (final hit in hits) {
      final id = 'bt:${hit.id}';
      final raw = _estimator.estimateMeters(
        rssi: hit.rssi,
        txPowerAt1m: _btTxPower,
        pathLossExponent: _btN,
      );
      final smoothed = _estimator.smoothDistance(_smoothed[id], raw);
      _smoothed[id] = smoothed;
      _byId[id] = SignalSource(
        id: id,
        name: hit.name,
        kind: SignalKind.bluetooth,
        rssi: hit.rssi,
        distanceMeters: smoothed,
        lastSeen: now,
        details: hit.id,
      );
    }
    _publish();
  }

  void _onWifiHits(List<WifiDeviceHit> hits) {
    final now = DateTime.now();
    for (final hit in hits) {
      final raw = _estimator.estimateMeters(
        rssi: hit.rssi,
        txPowerAt1m: _wifiTxPower,
        pathLossExponent: _wifiN,
      );
      final smoothed = _estimator.smoothDistance(_smoothed[hit.id], raw);
      _smoothed[hit.id] = smoothed;
      _byId[hit.id] = SignalSource(
        id: hit.id,
        name: hit.name,
        kind: SignalKind.wifi,
        rssi: hit.rssi,
        distanceMeters: smoothed,
        lastSeen: now,
        details: hit.id.replaceFirst('wifi:', ''),
        frequencyMhz: hit.frequencyMhz?.toDouble(),
      );
    }
    _publish();
  }

  void _publish() {
    final list = _byId.values.toList()
      ..sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    // Keep only recent-ish entries to avoid stale clutter.
    final cutoff = DateTime.now().subtract(const Duration(seconds: 30));
    final fresh = list.where((s) => s.lastSeen.isAfter(cutoff)).toList();
    state = state.copyWith(sources: fresh, lastUpdated: DateTime.now());
  }

  void selectSource(String? id) {
    if (id == null) {
      state = state.copyWith(clearSelected: true);
    } else {
      state = state.copyWith(selectedSourceId: id);
    }
  }

  Future<void> openSettings() => _permissions.openSettings();
}
