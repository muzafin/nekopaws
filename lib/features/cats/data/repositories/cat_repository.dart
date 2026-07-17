import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nekopaws/features/cats/data/models/cat_models.dart';
import 'package:uuid/uuid.dart';

// ============================================================
// CatRepository — CRUD Cloud Firestore untuk tabel `cats`
// ============================================================

class CatRepository {
  CatRepository._();
  static final CatRepository instance = CatRepository._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _uuid = const Uuid();
  static const _collection = 'cats';

  // ---- CREATE ----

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
      isSynced: true, // Firebase automatically syncs
      createdAt: DateTime.now().toIso8601String(),
    );
    
    await _firestore.collection(_collection).doc(cat.id).set(cat.toMap());
    return cat;
  }

  // ---- READ ----

  Future<List<CatModel>> getCatsByUser(String userId) async {
    final snapshot = await _firestore
        .collection(_collection)
        .where('user_id', isEqualTo: userId)
        .get();
        
    final cats = snapshot.docs.map((doc) => CatModel.fromMap(doc.data())).toList();
    // Sort lokal (terbaru di atas) agar tidak butuh Composite Index Firebase
    cats.sort((a, b) => (b.createdAt ?? '').compareTo(a.createdAt ?? ''));
    return cats;
  }

  Future<CatModel?> getCatById(String id) async {
    final doc = await _firestore.collection(_collection).doc(id).get();
    if (!doc.exists || doc.data() == null) return null;
    return CatModel.fromMap(doc.data()!);
  }

  // ---- UPDATE ----

  Future<void> updateCat(CatModel cat) async {
    await _firestore
        .collection(_collection)
        .doc(cat.id)
        .update(cat.copyWith(isSynced: true).toMap());
  }

  // ---- DELETE ----

  Future<void> deleteCat(String catId) async {
    await _firestore.collection(_collection).doc(catId).delete();
  }
}

// ============================================================
// FeedingLogRepository — CRUD Firestore
// ============================================================

class FeedingLogRepository {
  FeedingLogRepository._();
  static final FeedingLogRepository instance = FeedingLogRepository._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _uuid = const Uuid();
  static const _collection = 'feeding_logs';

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
      isSynced: true,
    );
    await _firestore.collection(_collection).doc(log.id).set(log.toMap());
    return log;
  }

  Future<List<FeedingLogModel>> getLogsByCat(String catId) async {
    final snap = await _firestore
        .collection(_collection)
        .where('cat_id', isEqualTo: catId)
        .get();
    
    final logs = snap.docs.map((d) => FeedingLogModel.fromMap(d.data())).toList();
    // Sort lokal agar tidak butuh Composite Index
    logs.sort((a, b) => (b.scheduledTime ?? '').compareTo(a.scheduledTime ?? ''));
    return logs;
  }

  Future<List<FeedingLogModel>> getPendingFeedings() async {
    // Note: Firestore requires index for complex queries.
    // For simplicity without setting up indexes manually via console, 
    // we fetch and filter locally if needed, or query simply.
    final now = DateTime.now().toIso8601String();
    final snap = await _firestore
        .collection(_collection)
        .where('scheduled_time', isGreaterThanOrEqualTo: now)
        .orderBy('scheduled_time', descending: false)
        .get();
        
    return snap.docs
        .map((d) => FeedingLogModel.fromMap(d.data()))
        .where((log) => !log.isFed)
        .toList();
  }

  Future<void> markFed(String logId) async {
    await _firestore.collection(_collection).doc(logId).update({
      'fed_at': DateTime.now().toIso8601String(),
      'is_synced': true,
    });
  }
}

// ============================================================
// HealthRecordRepository — CRUD Firestore
// ============================================================

class HealthRecordRepository {
  HealthRecordRepository._();
  static final HealthRecordRepository instance = HealthRecordRepository._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _uuid = const Uuid();
  static const _collection = 'health_records';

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
      isSynced: true,
    );
    await _firestore.collection(_collection).doc(record.id).set(record.toMap());
    return record;
  }

  Future<List<HealthRecordModel>> getRecordsByCat(String catId) async {
    final snap = await _firestore
        .collection(_collection)
        .where('cat_id', isEqualTo: catId)
        .get();
        
    final records = snap.docs.map((d) => HealthRecordModel.fromMap(d.data())).toList();
    // Sort lokal agar tidak butuh Composite Index
    records.sort((a, b) => (b.recordDate ?? '').compareTo(a.recordDate ?? ''));
    return records;
  }

  Future<List<HealthRecordModel>> getUpcomingDue({int withinDays = 30}) async {
    final limit = DateTime.now().add(Duration(days: withinDays)).toIso8601String();
    final snap = await _firestore
        .collection(_collection)
        .where('next_due_date', isLessThanOrEqualTo: limit)
        .orderBy('next_due_date', descending: false)
        .get();
        
    return snap.docs.map((d) => HealthRecordModel.fromMap(d.data())).toList();
  }
}
