class VisitModel {
  final String id;
  final String patientId;
  final String doctorId;
  final DateTime date;
  final String? symptoms;
  final String? diagnosis;
  final String? treatment;
  final String? prescription;
  final String? notes;

  VisitModel({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.date,
    this.symptoms,
    this.diagnosis,
    this.treatment,
    this.prescription,
    this.notes,
  });

  factory VisitModel.fromJson(Map<String, dynamic> json) {
    return VisitModel(
      id: json['id'] ?? '',
      patientId: json['patient_id'] ?? '',
      doctorId: json['doctor_id'] ?? '',
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      symptoms: json['symptoms'],
      diagnosis: json['diagnosis'],
      treatment: json['treatment'],
      prescription: json['prescription'],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'symptoms': symptoms,
      'diagnosis': diagnosis,
      'treatment': treatment,
      'prescription': prescription,
      'notes': notes,
    };
  }
}
