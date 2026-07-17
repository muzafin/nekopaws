import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// ============================================================
// BookmarkDatabase — SQLite lokal untuk Bookmark Kucing Liar
// Menyimpan data laporan yang di-bookmark oleh pengguna
// ============================================================

class BookmarkedReport {
  final String id;
  final String condition;
  final String notes;
  final double latitude;
  final double longitude;
  final String createdAt;

  BookmarkedReport({
    required this.id,
    required this.condition,
    required this.notes,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'condition': condition,
        'notes': notes,
        'latitude': latitude,
        'longitude': longitude,
        'created_at': createdAt,
      };

  factory BookmarkedReport.fromMap(Map<String, dynamic> map) =>
      BookmarkedReport(
        id: map['id'],
        condition: map['condition'],
        notes: map['notes'],
        latitude: map['latitude'],
        longitude: map['longitude'],
        createdAt: map['created_at'],
      );
}

class BookmarkDatabase {
  BookmarkDatabase._();
  static final BookmarkDatabase instance = BookmarkDatabase._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'nekopaws_bookmarks.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE bookmarks (
            id TEXT PRIMARY KEY,
            condition TEXT NOT NULL,
            notes TEXT NOT NULL,
            latitude REAL NOT NULL,
            longitude REAL NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
  }

  /// Tambah bookmark
  Future<void> addBookmark(BookmarkedReport report) async {
    final db = await database;
    await db.insert(
      'bookmarks',
      report.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Hapus bookmark berdasarkan id
  Future<void> removeBookmark(String id) async {
    final db = await database;
    await db.delete('bookmarks', where: 'id = ?', whereArgs: [id]);
  }

  /// Cek apakah sudah di-bookmark
  Future<bool> isBookmarked(String id) async {
    final db = await database;
    final result =
        await db.query('bookmarks', where: 'id = ?', whereArgs: [id]);
    return result.isNotEmpty;
  }

  /// Ambil semua bookmark
  Future<List<BookmarkedReport>> getAllBookmarks() async {
    final db = await database;
    final maps = await db.query('bookmarks', orderBy: 'created_at DESC');
    return maps.map((m) => BookmarkedReport.fromMap(m)).toList();
  }

  /// Hapus semua bookmark
  Future<void> clearAll() async {
    final db = await database;
    await db.delete('bookmarks');
  }
}
