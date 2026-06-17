class DocumentModel {
  final String id;
  final String patientId;
  final String uploadedById;
  final String fileName;
  final String category; // prescription, lab_result, radiology, report, medical_image
  final DateTime documentDate;
  final String? issuingAuthority;
  final String? notes;
  final String? tags;
  final String fileType;
  final String filePath;

  DocumentModel({
    required this.id,
    required this.patientId,
    required this.uploadedById,
    required this.fileName,
    required this.category,
    required this.documentDate,
    this.issuingAuthority,
    this.notes,
    this.tags,
    required this.fileType,
    required this.filePath,
  });

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
      id: json['id'] ?? '',
      patientId: json['patient_id'] ?? '',
      uploadedById: json['uploaded_by_id'] ?? '',
      fileName: json['file_name'] ?? '',
      category: json['category'] ?? 'report',
      documentDate: json['document_date'] != null 
          ? DateTime.parse(json['document_date'])
          : DateTime.now(),
      issuingAuthority: json['issuing_authority'],
      notes: json['notes'],
      tags: json['tags'],
      fileType: json['file_type'] ?? '',
      filePath: json['file_path'] ?? '',
    );
  }
}
