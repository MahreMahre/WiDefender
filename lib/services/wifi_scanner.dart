import 'package:wifi_scan/wifi_scan.dart';
import 'threat_engine.dart';

class WifiScannerService {
  // Checks if the device can scan and asks for the needed permission
  static Future<bool> canScan() async {
    final canStartScan = await WiFiScan.instance.canStartScan();
    return canStartScan == CanStartScan.yes;
  }

  // Triggers a fresh Wi-Fi scan and returns the raw results
  static Future<List<RawNetwork>> scan() async {
    final canScanNow = await canScan();
    if (!canScanNow) {
      throw Exception('Cannot start Wi-Fi scan — check permissions and location services');
    }

    // Start the scan
    await WiFiScan.instance.startScan();

    // Give the scan a moment to gather results
    await Future.delayed(const Duration(seconds: 2));

    // Get the actual access point results
    final canGetResults = await WiFiScan.instance.canGetScannedResults();
    if (canGetResults != CanGetScannedResults.yes) {
      throw Exception('Cannot get scan results — check permissions');
    }

    final results = await WiFiScan.instance.getScannedResults();

    // Convert package's AP objects into our own RawNetwork model
    return results.map((ap) {
      return RawNetwork(
        ssid: ap.ssid.isNotEmpty ? ap.ssid : '(Hidden Network)',
        bssid: ap.bssid,
        signalDbm: ap.level,
        capabilities: ap.capabilities,
      );
    }).toList();
  }
}