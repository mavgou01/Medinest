import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const String databaseName = 'medinest.db';
  static const int databaseVersion = 4;

  Database? _database;

  Future<Database> get database async {
    return _database ??= await _open(
      join(await getDatabasesPath(), databaseName),
    );
  }

  Future<Database> openAt(String path) async {
    await close();
    _database = await _open(path);
    return _database!;
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  Future<Database> _open(String path) {
    return openDatabase(
      path,
      version: databaseVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  static Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  static Future<void> _onCreate(Database db, int version) async {
    final batch = db.batch();
    batch.execute('''
      CREATE TABLE medications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        dosage TEXT NOT NULL,
        frequency TEXT NOT NULL,
        times TEXT NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT,
        notes TEXT,
        is_active INTEGER NOT NULL DEFAULT 1,
        days TEXT,
        pills_left INTEGER
      )
    ''');
    batch.execute('''
      CREATE TABLE dose_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medication_id INTEGER NOT NULL,
        scheduled_at TEXT NOT NULL,
        status TEXT NOT NULL,
        logged_at TEXT NOT NULL,
        FOREIGN KEY (medication_id) REFERENCES medications (id) ON DELETE CASCADE
      )
    ''');
    batch.execute('''
      CREATE TABLE appointments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        doctor_name TEXT NOT NULL,
        specialty TEXT,
        location TEXT,
        date_time TEXT NOT NULL,
        notes TEXT
      )
    ''');
    batch.execute('''
      CREATE TABLE measurements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        value REAL NOT NULL,
        secondary_value REAL,
        measured_at TEXT NOT NULL,
        notes TEXT
      )
    ''');
    batch.execute(
      'CREATE INDEX idx_dose_logs_medication ON dose_logs (medication_id)',
    );
    _createUniqueDoseIndex(batch);
    batch.execute(
      'CREATE INDEX idx_measurements_type_date ON measurements (type, measured_at)',
    );
    _createProfileTable(batch);
    _createSettingsTable(batch);
    await batch.commit(noResult: true);
  }

  static Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    final batch = db.batch();
    if (oldVersion < 2) {
      _createProfileTable(batch);
    }
    if (oldVersion < 3) {
      batch.execute('ALTER TABLE medications ADD COLUMN days TEXT');
      batch.execute('ALTER TABLE medications ADD COLUMN pills_left INTEGER');
      _createUniqueDoseIndex(batch);
    }
    if (oldVersion < 4) {
      _createSettingsTable(batch);
      _createUniqueDoseIndex(batch);
    }
    await batch.commit(noResult: true);
  }

  static void _createProfileTable(Batch batch) {
    batch.execute('''
      CREATE TABLE IF NOT EXISTS profile (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        first_name TEXT NOT NULL,
        last_name TEXT NOT NULL,
        date_of_birth TEXT,
        sex TEXT,
        blood_type TEXT,
        height_cm REAL,
        weight_kg REAL,
        allergies TEXT,
        conditions TEXT,
        emergency_contact TEXT
      )
    ''');
  }

  static void _createSettingsTable(Batch batch) {
    batch.execute('''
      CREATE TABLE IF NOT EXISTS settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  Future<void> deleteAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      for (final table in [
        'dose_logs',
        'medications',
        'appointments',
        'measurements',
        'profile',
        'settings',
      ]) {
        await txn.delete(table);
      }
    });
  }

  static void _createUniqueDoseIndex(Batch batch) {
    batch.execute(
      'DELETE FROM dose_logs WHERE id NOT IN '
      '(SELECT MIN(id) FROM dose_logs GROUP BY medication_id, scheduled_at)',
    );
    batch.execute(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_dose_logs_unique '
      'ON dose_logs (medication_id, scheduled_at)',
    );
  }
}
