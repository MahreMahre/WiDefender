// Represents a single detected Wi-Fi network from a scan
class WifiNetwork {
  final int? id;
  final int? sessionId;
  final String ssid;
  final String bssid;
  final int signalDbm;
  final String encryption; // e.g. "WPA2", "WPA3", "WEP", "Open"
  final String threatLevel; // "critical" | "high" | "medium" | "safe"
  final bool isEvilTwin;
  final double latitude;
  final double longitude;

  WifiNetwork({
    this.id,
    this.sessionId,
    required this.ssid,
    required this.bssid,
    required this.signalDbm,
    required this.encryption,
    required this.threatLevel,
    this.isEvilTwin = false,
    required this.latitude,
    required this.longitude,
  });

  // Convert a WifiNetwork into a Map for sqflite storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'session_id': sessionId,
      'ssid': ssid,
      'bssid': bssid,
      'signal_dbm': signalDbm,
      'encryption': encryption,
      'threat_level': threatLevel,
      'is_evil_twin': isEvilTwin ? 1 : 0,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  // Create a WifiNetwork from a database row
  factory WifiNetwork.fromMap(Map<String, dynamic> map) {
    return WifiNetwork(
      id: map['id'],
      sessionId: map['session_id'],
      ssid: map['ssid'],
      bssid: map['bssid'],
      signalDbm: map['signal_dbm'],
      encryption: map['encryption'],
      threatLevel: map['threat_level'],
      isEvilTwin: map['is_evil_twin'] == 1,
      latitude: map['latitude'],
      longitude: map['longitude'],
    );
  }
}