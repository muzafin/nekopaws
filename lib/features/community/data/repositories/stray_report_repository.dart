import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

// ============================================================
// Model: StrayReport
// ============================================================

class StrayReport {
  final String id;
  final String reporterId;
  final double latitude;
  final double longitude;
  final String condition;
  final String notes;
  final String? photoUrl;
  final DateTime createdAt;

  StrayReport({
    required this.id,
    required this.reporterId,
    required this.latitude,
    required this.longitude,
    required this.condition,
    required this.notes,
    this.photoUrl,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'reporter_id': reporterId,
      'latitude': latitude,
      'longitude': longitude,
      'condition': condition,
      'notes': notes,
      'photo_url': photoUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory StrayReport.fromMap(Map<String, dynamic> map) {
    return StrayReport(
      id: map['id'],
      reporterId: map['reporter_id'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      condition: map['condition'],
      notes: map['notes'],
      photoUrl: map['photo_url'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}

// ============================================================
// Repository: StrayReportRepository
// ============================================================

class StrayReportRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _uuid = const Uuid();
  static const _collection = 'stray_reports';

  /// Tambah laporan baru
  Future<StrayReport> addReport({
    required String reporterId,
    required double latitude,
    required double longitude,
    required String condition,
    required String notes,
    String? photoUrl,
  }) async {
    final report = StrayReport(
      id: _uuid.v4(),
      reporterId: reporterId,
      latitude: latitude,
      longitude: longitude,
      condition: condition,
      notes: notes,
      photoUrl: photoUrl,
      createdAt: DateTime.now(),
    );

    await _firestore.collection(_collection).doc(report.id).set(report.toMap());
    return report;
  }

  /// Ambil semua laporan (Realtime Stream)
  Stream<List<StrayReport>> getReportsStream() {
    return _firestore
        .collection(_collection)
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => StrayReport.fromMap(doc.data())).toList();
    });
  }
}

// ============================================================
// Providers
// ============================================================

final strayReportRepositoryProvider = Provider<StrayReportRepository>((ref) {
  return StrayReportRepository();
});

final strayReportsStreamProvider = StreamProvider.autoDispose<List<StrayReport>>((ref) {
  return ref.watch(strayReportRepositoryProvider).getReportsStream();
});
