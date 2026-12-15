import 'dart:io';

import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  Future<bool> requestScanPermissions() async {
    if (!Platform.isAndroid) return false;

    final permissions = <Permission>[
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
      Permission.nearbyWifiDevices,
    ];

    final statuses = await permissions.request();

    final bluetoothOk =
        (statuses[Permission.bluetoothScan]?.isGranted ?? false) &&
            (statuses[Permission.bluetoothConnect]?.isGranted ?? false);
    final locationOk = statuses[Permission.locationWhenInUse]?.isGranted ?? false;
    // nearbyWifiDevices may not exist on Android 12; location can be enough.
    final wifiOk = (statuses[Permission.nearbyWifiDevices]?.isGranted ?? false) ||
        locationOk;

    return bluetoothOk && locationOk && wifiOk;
  }

  Future<bool> openSettings() => openAppSettings();
}
