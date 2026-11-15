// Represents one complete scan session (a single "run" of the scanner)
class ScanSession {
  final int? id;
  final String timestamp; // ISO 8601 string
  final double latitude;
  final double longitude;
  final int totalFound;
  final int threatsFound;

  ScanSession({
    this.id,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
    required this.totalFound,
    required this.threatsFound,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestamp': timestamp,
      'latitude': latitude,
      'longitude': longitude,
      'total_found': totalFound,
      'threats': threatsFound,
    };
  }

  factory ScanSession.fromMap(Map<String, dynamic> map) {
    return ScanSession(
      id: map['id'],
      timestamp: map['timestamp'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      totalFound: map['total_found'],
      threatsFound: map['threats'],
    );
  }
}