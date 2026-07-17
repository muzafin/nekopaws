import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

// ============================================================
// AppDatabase — SQLite singleton menggunakan sqflite
// Versi: 1
// Tabel: cats, feeding_logs, health_records
// Skema sesuai spesifikasi Konsep Nekopaws Bagian 6
// ============================================================

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'nekopaws.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      // Aktifkan foreign key support
      onOpen: (db) => db.execute('PRAGMA foreign_keys = ON'),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE cats (
        id TEXT PRIMARY KEY,
        user_id TEXT,
        name TEXT NOT NULL,
        breed TEXT,
        gender TEXT,
        birth_date TEXT,
        photo_path TEXT,
        notes TEXT,
        is_synced INTEGER DEFAULT 0,
        created_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE feeding_logs (
        id TEXT PRIMARY KEY,
        cat_id TEXT NOT NULL,
        scheduled_time TEXT,
        fed_at TEXT,
        notes TEXT,
        is_synced INTEGER DEFAULT 0,
        FOREIGN KEY (cat_id) REFERENCES cats(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE health_records (
        id TEXT PRIMARY KEY,
        cat_id TEXT NOT NULL,
        type TEXT,
        record_date TEXT,
        vet_name TEXT,
        next_due_date TEXT,
        notes TEXT,
        is_synced INTEGER DEFAULT 0,
        FOREIGN KEY (cat_id) REFERENCES cats(id) ON DELETE CASCADE
      )
    ''');

    // Index untuk performa query
    await db.execute(
      'CREATE INDEX idx_cats_user_id ON cats(user_id)',
    );
    await db.execute(
      'CREATE INDEX idx_feeding_logs_cat_id ON feeding_logs(cat_id)',
    );
    await db.execute(
      'CREATE INDEX idx_health_records_cat_id ON health_records(cat_id)',
    );
    await db.execute(
      'CREATE INDEX idx_feeding_logs_scheduled_time ON feeding_logs(scheduled_time)',
    );
    await db.execute(
      'CREATE INDEX idx_health_records_next_due ON health_records(next_due_date)',
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Tambahkan migrasi di sini saat versi naik
  }

  /// Tutup koneksi database (biasanya tidak perlu dipanggil manual)
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }

  /// Reset database (untuk testing / logout clear)
  Future<void> clearAll() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('health_records');
      await txn.delete('feeding_logs');
      await txn.delete('cats');
    });
  }
}
