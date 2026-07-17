// ============================================================
// CatModel — Model data kucing untuk SQLite
// Sesuai skema tabel `cats` di AppDatabase
// ============================================================

class CatModel {
  final String id;
  final String? userId;
  final String name;
  final String? breed;
  final String? gender;
  final String? birthDate;
  final String? photoPath;
  final String? notes;
  final bool isSynced;
  final String? createdAt;

  const CatModel({
    required this.id,
    this.userId,
    required this.name,
    this.breed,
    this.gender,
    this.birthDate,
    this.photoPath,
    this.notes,
    this.isSynced = false,
    this.createdAt,
  });

  // Factory dari map SQLite
  factory CatModel.fromMap(Map<String, dynamic> map) {
    return CatModel(
      id: map['id'] as String,
      userId: map['user_id'] as String?,
      name: map['name'] as String,
      breed: map['breed'] as String?,
      gender: map['gender'] as String?,
      birthDate: map['birth_date'] as String?,
      photoPath: map['photo_path'] as String?,
      notes: map['notes'] as String?,
      isSynced: (map['is_synced'] as int? ?? 0) == 1,
      createdAt: map['created_at'] as String?,
    );
  }

  // Konversi ke map untuk SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'breed': breed,
      'gender': gender,
      'birth_date': birthDate,
      'photo_path': photoPath,
      'notes': notes,
      'is_synced': isSynced ? 1 : 0,
      'created_at': createdAt ?? DateTime.now().toIso8601String(),
    };
  }

  // copyWith untuk immutable updates
  CatModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? breed,
    String? gender,
    String? birthDate,
    String? photoPath,
    String? notes,
    bool? isSynced,
    String? createdAt,
  }) {
    return CatModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      breed: breed ?? this.breed,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      photoPath: photoPath ?? this.photoPath,
      notes: notes ?? this.notes,
      isSynced: isSynced ?? this.isSynced,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() => 'CatModel(id: $id, name: $name, breed: $breed)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CatModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

// ============================================================
// FeedingLogModel — Model jadwal makan untuk SQLite
// Tabel: feeding_logs
// ============================================================

class FeedingLogModel {
  final String id;
  final String catId;
  final String? scheduledTime;
  final String? fedAt;
  final String? notes;
  final bool isSynced;

  const FeedingLogModel({
    required this.id,
    required this.catId,
    this.scheduledTime,
    this.fedAt,
    this.notes,
    this.isSynced = false,
  });

  factory FeedingLogModel.fromMap(Map<String, dynamic> map) {
    return FeedingLogModel(
      id: map['id'] as String,
      catId: map['cat_id'] as String,
      scheduledTime: map['scheduled_time'] as String?,
      fedAt: map['fed_at'] as String?,
      notes: map['notes'] as String?,
      isSynced: (map['is_synced'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cat_id': catId,
      'scheduled_time': scheduledTime,
      'fed_at': fedAt,
      'notes': notes,
      'is_synced': isSynced ? 1 : 0,
    };
  }

  FeedingLogModel copyWith({
    String? id,
    String? catId,
    String? scheduledTime,
    String? fedAt,
    String? notes,
    bool? isSynced,
  }) {
    return FeedingLogModel(
      id: id ?? this.id,
      catId: catId ?? this.catId,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      fedAt: fedAt ?? this.fedAt,
      notes: notes ?? this.notes,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  /// Apakah jadwal ini sudah diberi makan?
  bool get isFed => fedAt != null;

  /// Jadwal berikutnya sebagai DateTime
  DateTime? get scheduledDateTime => scheduledTime != null
      ? DateTime.tryParse(scheduledTime!)
      : null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FeedingLogModel && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

// ============================================================
// HealthRecordModel — Model riwayat kesehatan untuk SQLite
// Tabel: health_records
// Type: vaksin | kebiri | cacing | checkup
// ============================================================

enum HealthRecordType {
  vaksin('vaksin', 'Vaksinasi'),
  kebiri('kebiri', 'Kebiri'),
  cacing('cacing', 'Obat Cacing'),
  checkup('checkup', 'Check-up');

  final String value;
  final String label;
  const HealthRecordType(this.value, this.label);

  static HealthRecordType fromString(String? value) {
    return HealthRecordType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => HealthRecordType.checkup,
    );
  }
}

class HealthRecordModel {
  final String id;
  final String catId;
  final HealthRecordType type;
  final String? recordDate;
  final String? vetName;
  final String? nextDueDate;
  final String? notes;
  final bool isSynced;

  const HealthRecordModel({
    required this.id,
    required this.catId,
    required this.type,
    this.recordDate,
    this.vetName,
    this.nextDueDate,
    this.notes,
    this.isSynced = false,
  });

  factory HealthRecordModel.fromMap(Map<String, dynamic> map) {
    return HealthRecordModel(
      id: map['id'] as String,
      catId: map['cat_id'] as String,
      type: HealthRecordType.fromString(map['type'] as String?),
      recordDate: map['record_date'] as String?,
      vetName: map['vet_name'] as String?,
      nextDueDate: map['next_due_date'] as String?,
      notes: map['notes'] as String?,
      isSynced: (map['is_synced'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cat_id': catId,
      'type': type.value,
      'record_date': recordDate,
      'vet_name': vetName,
      'next_due_date': nextDueDate,
      'notes': notes,
      'is_synced': isSynced ? 1 : 0,
    };
  }

  HealthRecordModel copyWith({
    String? id,
    String? catId,
    HealthRecordType? type,
    String? recordDate,
    String? vetName,
    String? nextDueDate,
    String? notes,
    bool? isSynced,
  }) {
    return HealthRecordModel(
      id: id ?? this.id,
      catId: catId ?? this.catId,
      type: type ?? this.type,
      recordDate: recordDate ?? this.recordDate,
      vetName: vetName ?? this.vetName,
      nextDueDate: nextDueDate ?? this.nextDueDate,
      notes: notes ?? this.notes,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  /// Apakah jadwal berikutnya sudah dekat? (dalam 7 hari)
  bool get isDueSoon {
    if (nextDueDate == null) return false;
    final due = DateTime.tryParse(nextDueDate!);
    if (due == null) return false;
    return due.difference(DateTime.now()).inDays <= 7;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HealthRecordModel && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
