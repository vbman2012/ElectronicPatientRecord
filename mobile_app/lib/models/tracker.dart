class SugarReadingModel {
  final String id;
  final String patientId;
  final String recordedById;
  final double readingValue;
  final String readingType; // fasting, postprandial, bedtime, random
  final DateTime recordedAt;
  final String? notes;

  SugarReadingModel({
    required this.id,
    required this.patientId,
    required this.recordedById,
    required this.readingValue,
    required this.readingType,
    required this.recordedAt,
    this.notes,
  });

  factory SugarReadingModel.fromJson(Map<String, dynamic> json) {
    return SugarReadingModel(
      id: json['id'] ?? '',
      patientId: json['patient_id'] ?? '',
      recordedById: json['recorded_by_id'] ?? '',
      readingValue: (json['reading_value'] as num?)?.toDouble() ?? 0.0,
      readingType: json['reading_type'] ?? 'random',
      recordedAt: json['recorded_at'] != null 
          ? DateTime.parse(json['recorded_at'])
          : DateTime.now(),
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reading_value': readingValue,
      'reading_type': readingType,
      'recorded_at': recordedAt.toIso8601String(),
      'notes': notes,
    };
  }

  bool get isAbnormal {
    if (readingType == 'fasting') {
      return readingValue >= 100.0;
    } else {
      return readingValue >= 140.0;
    }
  }
}

class BloodPressureReadingModel {
  final String id;
  final String patientId;
  final String recordedById;
  final int systolic;
  final int diastolic;
  final int pulse;
  final DateTime recordedAt;
  final String? notes;

  BloodPressureReadingModel({
    required this.id,
    required this.patientId,
    required this.recordedById,
    required this.systolic,
    required this.diastolic,
    required this.pulse,
    required this.recordedAt,
    this.notes,
  });

  factory BloodPressureReadingModel.fromJson(Map<String, dynamic> json) {
    return BloodPressureReadingModel(
      id: json['id'] ?? '',
      patientId: json['patient_id'] ?? '',
      recordedById: json['recorded_by_id'] ?? '',
      systolic: json['systolic'] ?? 120,
      diastolic: json['diastolic'] ?? 80,
      pulse: json['pulse'] ?? 70,
      recordedAt: json['recorded_at'] != null 
          ? DateTime.parse(json['recorded_at'])
          : DateTime.now(),
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'systolic': systolic,
      'diastolic': diastolic,
      'pulse': pulse,
      'recorded_at': recordedAt.toIso8601String(),
      'notes': notes,
    };
  }

  bool get isAbnormal {
    return systolic >= 120 || diastolic >= 80;
  }
}
