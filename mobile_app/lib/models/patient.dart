class PatientModel {
  final String id;
  final String patientId;
  final String fullName;
  final String gender;
  final DateTime dateOfBirth;
  final String? phone;
  final String? address;
  final String? bloodType;
  final String? allergies;
  final String? chronicDiseases;
  final String? notes;
  final DateTime createdAt;

  PatientModel({
    required this.id,
    required this.patientId,
    required this.fullName,
    required this.gender,
    required this.dateOfBirth,
    this.phone,
    this.address,
    this.bloodType,
    this.allergies,
    this.chronicDiseases,
    this.notes,
    required this.createdAt,
  });

  factory PatientModel.fromJson(Map<String, dynamic> json) {
    return PatientModel(
      id: json['id'] ?? '',
      patientId: json['patient_id'] ?? '',
      fullName: json['full_name'] ?? '',
      gender: json['gender'] ?? 'male',
      dateOfBirth: json['date_of_birth'] != null 
          ? DateTime.parse(json['date_of_birth'])
          : DateTime.now(),
      phone: json['phone'],
      address: json['address'],
      bloodType: json['blood_type'],
      allergies: json['allergies'],
      chronicDiseases: json['chronic_diseases'],
      notes: json['notes'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'full_name': fullName,
      'gender': gender,
      'date_of_birth': '${dateOfBirth.year.toString().padLeft(4, '0')}-${dateOfBirth.month.toString().padLeft(2, '0')}-${dateOfBirth.day.toString().padLeft(2, '0')}',
      'phone': phone,
      'address': address,
      'blood_type': bloodType,
      'allergies': allergies,
      'chronic_diseases': chronicDiseases,
      'notes': notes,
    };
  }
}
