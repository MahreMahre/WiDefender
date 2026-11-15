import '../models/threat_level.dart';

// Raw scan result before threat analysis — what wifi_scan package gives us
class RawNetwork {
  final String ssid;
  final String bssid;
  final int signalDbm;
  final String capabilities; // e.g. "[WPA2-PSK-CCMP][ESS]"

  RawNetwork({
    required this.ssid,
    required this.bssid,
    required this.signalDbm,
    required this.capabilities,
  });
}

// Analyzed network — what we actually store and display
class AnalyzedNetwork {
  final String ssid;
  final String bssid;
  final int signalDbm;
  final String encryption;
  final ThreatLevel threatLevel;
  final bool isEvilTwin;

  AnalyzedNetwork({
    required this.ssid,
    required this.bssid,
    required this.signalDbm,
    required this.encryption,
    required this.threatLevel,
    required this.isEvilTwin,
  });
}

class ThreatEngine {
  // Main entry point — takes raw scan results, returns fully analyzed networks
  static List<AnalyzedNetwork> analyze(List<RawNetwork> rawNetworks) {
    final List<AnalyzedNetwork> results = [];

    // Step 1: detect evil twins by grouping SSIDs with multiple BSSIDs
    final Map<String, List<RawNetwork>> grouped = {};
    for (final network in rawNetworks) {
      grouped.putIfAbsent(network.ssid, () => []).add(network);
    }
    final Set<String> evilTwinSsids = grouped.entries
        .where((entry) => entry.value.length > 1)
        .map((entry) => entry.key)
        .toSet();

    // Step 2: score each network individually
    for (final network in rawNetworks) {
      final encryption = _parseEncryption(network.capabilities);
      final isEvilTwin = evilTwinSsids.contains(network.ssid);
      final threatLevel = _scoreThreat(
        encryption: encryption,
        ssid: network.ssid,
        isEvilTwin: isEvilTwin,
      );

      results.add(AnalyzedNetwork(
        ssid: network.ssid,
        bssid: network.bssid,
        signalDbm: network.signalDbm,
        encryption: encryption,
        threatLevel: threatLevel,
        isEvilTwin: isEvilTwin,
      ));
    }

    return results;
  }

  // Reads the raw capabilities string and returns a clean encryption label
  static String _parseEncryption(String capabilities) {
    if (capabilities.contains('WPA3')) return 'WPA3';
    if (capabilities.contains('WPA2')) return 'WPA2';
    if (capabilities.contains('WPA')) return 'WPA';
    if (capabilities.contains('WEP')) return 'WEP';
    return 'Open'; // no encryption found in capabilities string
  }

  // Core scoring rules — see project plan for the full rule table
  static ThreatLevel _scoreThreat({
    required String encryption,
    required String ssid,
    required bool isEvilTwin,
  }) {
    // Evil twin always overrides everything else — most dangerous case
    if (isEvilTwin) return ThreatLevel.critical;

    // Open network — no encryption at all
    if (encryption == 'Open') return ThreatLevel.critical;

    // Hidden SSID is suspicious on its own
    if (ssid.trim().isEmpty) return ThreatLevel.high;

    switch (encryption) {
      case 'WEP':
        return ThreatLevel.high; // broken, crackable in minutes
      case 'WPA':
        return ThreatLevel.medium; // outdated TKIP
      case 'WPA2':
        return ThreatLevel.safe;
      case 'WPA3':
        return ThreatLevel.safe;
      default:
        return ThreatLevel.medium;
    }
  }
}