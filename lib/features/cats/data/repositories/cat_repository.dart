import 'package:nekopaws/features/cats/data/models/cat_models.dart';
import 'package:nekopaws/core/database/app_database.dart';
import 'package:uuid/uuid.dart';

class CatRepository {
  CatRepository._();
  static final CatRepository instance = CatRepository._();

  final AppDatabase _db = AppDatabase.instance;
  final _uuid = const Uuid();
  static const _table = 'cats';

  Future<CatModel> addCat({
    required String userId,
    required String name,
    String? breed,
    String? gender,
    String? birthDate,
    String? photoPath,
    String? notes,
  }) async {
    final cat = CatModel(
      id: _uuid.v4(),
      userId: userId,
      name: name,
      breed: breed,
      gender: gender,
      birthDate: birthDate,
      photoPath: photoPath,
      notes: notes,
      isSynced: false,
      createdAt: DateTime.now().toIso8601String(),
    );
    
    final db = await _db.database;
    await db.insert(_table, cat.toMap());
    return cat;
  }

  Future<List<CatModel>> getCatsByUser(String userId) async {
    final db = await _db.database;
    final maps = await db.query(
      _table,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => CatModel.fromMap(map)).toList();
  }

  Future<CatModel?> getCatById(String id) async {
    final db = await _db.database;
    final maps = await db.query(
      _table,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return CatModel.fromMap(maps.first);
  }

  Future<void> updateCat(CatModel cat) async {
    final db = await _db.database;
    await db.update(
      _table,
      cat.toMap(),
      where: 'id = ?',
      whereArgs: [cat.id],
    );
  }

  Future<void> deleteCat(String catId) async {
    final db = await _db.database;
    await db.delete(
      _table,
      where: 'id = ?',
      whereArgs: [catId],
    );
  }
}

class FeedingLogRepository {
  FeedingLogRepository._();
  static final FeedingLogRepository instance = FeedingLogRepository._();

  final AppDatabase _db = AppDatabase.instance;
  final _uuid = const Uuid();
  static const _table = 'feeding_logs';

  Future<FeedingLogModel> addFeedingLog({
    required String catId,
    required DateTime scheduledTime,
    String? notes,
  }) async {
    final log = FeedingLogModel(
      id: _uuid.v4(),
      catId: catId,
      scheduledTime: scheduledTime.toIso8601String(),
      notes: notes,
      isSynced: false,
    );
    final db = await _db.database;
    await db.insert(_table, log.toMap());
    return log;
  }

  Future<List<FeedingLogModel>> getLogsByCat(String catId) async {
    final db = await _db.database;
    final maps = await db.query(
      _table,
      where: 'cat_id = ?',
      whereArgs: [catId],
      orderBy: 'scheduled_time ASC',
    );
    return maps.map((map) => FeedingLogModel.fromMap(map)).toList();
  }

  Future<List<FeedingLogModel>> getPendingFeedings() async {
    final db = await _db.database;
    final now = DateTime.now().toIso8601String();
    final maps = await db.query(
      _table,
      where: 'scheduled_time >= ? AND fed_at IS NULL',
      whereArgs: [now],
      orderBy: 'scheduled_time ASC',
    );
    return maps.map((map) => FeedingLogModel.fromMap(map)).toList();
  }

  Future<void> markFed(String logId) async {
    final db = await _db.database;
    await db.update(
      _table,
      {
        'fed_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [logId],
    );
  }
}

class HealthRecordRepository {
  HealthRecordRepository._();
  static final HealthRecordRepository instance = HealthRecordRepository._();

  final AppDatabase _db = AppDatabase.instance;
  final _uuid = const Uuid();
  static const _table = 'health_records';

  Future<HealthRecordModel> addRecord({
    required String catId,
    required HealthRecordType type,
    required DateTime recordDate,
    String? vetName,
    DateTime? nextDueDate,
    String? notes,
  }) async {
    final record = HealthRecordModel(
      id: _uuid.v4(),
      catId: catId,
      type: type,
      recordDate: recordDate.toIso8601String(),
      vetName: vetName,
      nextDueDate: nextDueDate?.toIso8601String(),
      notes: notes,
      isSynced: false,
    );
    final db = await _db.database;
    await db.insert(_table, record.toMap());
    return record;
  }

  Future<List<HealthRecordModel>> getRecordsByCat(String catId) async {
    final db = await _db.database;
    final maps = await db.query(
      _table,
      where: 'cat_id = ?',
      whereArgs: [catId],
      orderBy: 'record_date ASC',
    );
    return maps.map((map) => HealthRecordModel.fromMap(map)).toList();
  }

  Future<List<HealthRecordModel>> getUpcomingDue({int withinDays = 30}) async {
    final limit = DateTime.now().add(Duration(days: withinDays)).toIso8601String();
    final db = await _db.database;
    final maps = await db.query(
      _table,
      where: 'next_due_date <= ?',
      whereArgs: [limit],
      orderBy: 'next_due_date ASC',
    );
    return maps.map((map) => HealthRecordModel.fromMap(map)).toList();
  }
}
