import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/wifi_network.dart';
import '../models/scan_session.dart';

class DatabaseService {
  static Database? _database;

  // Singleton pattern — only one database connection for the whole app
  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'wifi_threat_map.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
  }

  // Runs once when the database is first created
  static Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE scan_sessions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        timestamp TEXT,
        latitude REAL,
        longitude REAL,
        total_found INTEGER,
        threats INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE wifi_networks(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id INTEGER,
        ssid TEXT,
        bssid TEXT,
        signal_dbm INTEGER,
        encryption TEXT,
        threat_level TEXT,
        is_evil_twin INTEGER,
        latitude REAL,
        longitude REAL,
        FOREIGN KEY (session_id) REFERENCES scan_sessions (id)
      )
    ''');
  }

  // --- Scan sessions ---

  static Future<int> insertSession(ScanSession session) async {
    final db = await database;
    return await db.insert('scan_sessions', session.toMap());
  }

  static Future<List<ScanSession>> getAllSessions() async {
    final db = await database;
    final maps = await db.query('scan_sessions', orderBy: 'timestamp DESC');
    return maps.map((map) => ScanSession.fromMap(map)).toList();
  }

  static Future<void> deleteSession(int sessionId) async {
    final db = await database;
    // Delete networks belonging to this session first (foreign key cleanup)
    await db.delete('wifi_networks', where: 'session_id = ?', whereArgs: [sessionId]);
    await db.delete('scan_sessions', where: 'id = ?', whereArgs: [sessionId]);
  }

  // --- Wifi networks ---

  static Future<void> insertNetworks(List<WifiNetwork> networks) async {
    final db = await database;
    final batch = db.batch(); // batch insert — much faster than one-by-one
    for (final network in networks) {
      batch.insert('wifi_networks', network.toMap());
    }
    await batch.commit(noResult: true);
  }

  static Future<List<WifiNetwork>> getNetworksForSession(int sessionId) async {
    final db = await database;
    final maps = await db.query(
      'wifi_networks',
      where: 'session_id = ?',
      whereArgs: [sessionId],
    );
    return maps.map((map) => WifiNetwork.fromMap(map)).toList();
  }

  static Future<List<WifiNetwork>> getAllNetworks() async {
    final db = await database;
    final maps = await db.query('wifi_networks', orderBy: 'id DESC');
    return maps.map((map) => WifiNetwork.fromMap(map)).toList();
  }

  // Used by dashboard stats — total threats ever detected
  static Future<int> getTotalThreatsCount() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT COUNT(*) as count FROM wifi_networks 
      WHERE threat_level != 'safe'
    ''');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}