import 'dart:io';
import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../models/patient.dart';
import '../models/visit.dart';
import '../models/tracker.dart';
import '../models/document.dart';

class PatientService extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  // Search & filter patients
  Future<Map<String, dynamic>> getPatients({
    String? search,
    String? gender,
    String? bloodType,
    int page = 1,
    int size = 20,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      String query = '?page=$page&size=$size';
      if (search != null && search.isNotEmpty) query += '&search=${Uri.encodeComponent(search)}';
      if (gender != null && gender.isNotEmpty && gender != 'All') query += '&gender=$gender';
      if (bloodType != null && bloodType.isNotEmpty && bloodType != 'All') query += '&blood_type=${Uri.encodeComponent(bloodType)}';

      final response = await _apiClient.get('/patients$query');
      final items = (response['items'] as List)
          .map((item) => PatientModel.fromJson(item))
          .toList();
      return {
        'items': items,
        'total': response['total'] ?? 0,
      };
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<PatientModel> getPatient(String id) async {
    try {
      final response = await _apiClient.get('/patients/$id');
      return PatientModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<PatientModel> createPatient(PatientModel patient) async {
    try {
      final response = await _apiClient.post('/patients', body: patient.toJson());
      return PatientModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<PatientModel> updatePatient(String id, PatientModel patient) async {
    try {
      final response = await _apiClient.put('/patients/$id', body: patient.toJson());
      return PatientModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deletePatient(String id) async {
    try {
      await _apiClient.delete('/patients/$id');
    } catch (e) {
      rethrow;
    }
  }

  // Get Patient Timeline Feed
  Future<List<dynamic>> getPatientTimeline(String id) async {
    try {
      final response = await _apiClient.get('/patients/$id/timeline');
      if (response is List) {
        return response;
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  // Visit Consultations
  Future<List<VisitModel>> getVisits(String patientId) async {
    try {
      final response = await _apiClient.get('/patients/$patientId/visits');
      return (response as List).map((v) => VisitModel.fromJson(v)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<VisitModel> createVisit(String patientId, VisitModel visit) async {
    try {
      final response = await _apiClient.post('/patients/$patientId/visits', body: visit.toJson());
      return VisitModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<VisitModel> updateVisit(String patientId, String visitId, VisitModel visit) async {
    try {
      final response = await _apiClient.put('/patients/$patientId/visits/$visitId', body: visit.toJson());
      return VisitModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteVisit(String patientId, String visitId) async {
    try {
      await _apiClient.delete('/patients/$patientId/visits/$visitId');
    } catch (e) {
      rethrow;
    }
  }

  // Vitals: Glucose
  Future<List<SugarReadingModel>> getSugarReadings(String patientId) async {
    try {
      final response = await _apiClient.get('/patients/$patientId/sugar');
      return (response as List).map((s) => SugarReadingModel.fromJson(s)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<SugarReadingModel> logSugarReading(String patientId, SugarReadingModel reading) async {
    try {
      final response = await _apiClient.post('/patients/$patientId/sugar', body: reading.toJson());
      return SugarReadingModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteSugarReading(String patientId, String readingId) async {
    try {
      await _apiClient.delete('/patients/$patientId/sugar/$readingId');
    } catch (e) {
      rethrow;
    }
  }

  // Vitals: Blood Pressure
  Future<List<BloodPressureReadingModel>> getBpReadings(String patientId) async {
    try {
      final response = await _apiClient.get('/patients/$patientId/bp');
      return (response as List).map((bp) => BloodPressureReadingModel.fromJson(bp)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<BloodPressureReadingModel> logBpReading(String patientId, BloodPressureReadingModel reading) async {
    try {
      final response = await _apiClient.post('/patients/$patientId/bp', body: reading.toJson());
      return BloodPressureReadingModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteBpReading(String patientId, String readingId) async {
    try {
      await _apiClient.delete('/patients/$patientId/bp/$readingId');
    } catch (e) {
      rethrow;
    }
  }

  // Documents
  Future<List<DocumentModel>> getDocuments(String patientId) async {
    try {
      final response = await _apiClient.get('/patients/$patientId/documents');
      return (response as List).map((doc) => DocumentModel.fromJson(doc)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<DocumentModel> uploadDocument(
    String patientId, {
    required File file,
    required String fileName,
    required String category,
    required DateTime docDate,
    String? issuingAuthority,
    String? notes,
    String? tags,
    bool saveAsPdf = false,
  }) async {
    final fields = {
      'file_name': fileName,
      'category': category,
      'document_date': '${docDate.year.toString().padLeft(4, '0')}-${docDate.month.toString().padLeft(2, '0')}-${docDate.day.toString().padLeft(2, '0')}',
      'save_as_pdf': saveAsPdf.toString(),
    };
    if (issuingAuthority != null) fields['issuing_authority'] = issuingAuthority;
    if (notes != null) fields['notes'] = notes;
    if (tags != null) fields['tags'] = tags;

    try {
      final response = await _apiClient.postMultipart(
        '/patients/$patientId/documents',
        fields: fields,
        file: file,
        fileParamName: 'file',
      );
      return DocumentModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteDocument(String patientId, String docId) async {
    try {
      await _apiClient.delete('/patients/$patientId/documents/$docId');
    } catch (e) {
      rethrow;
    }
  }

  // OCR Processing Scanner Pipeline
  Future<Map<String, dynamic>> processScannedImage(File file, {
    String mode = 'color_enhanced',
    bool autoCrop = true,
    String language = 'eng+ara',
  }) async {
    try {
      final fields = {
        'mode': mode,
        'auto_crop': autoCrop.toString(),
        'language': language,
      };
      final response = await _apiClient.postMultipart(
        '/patients/documents/process-scan',
        fields: fields,
        file: file,
        fileParamName: 'file',
      );
      return response; // Contains "processed_image" (base64) and "ocr_text"
    } catch (e) {
      rethrow;
    }
  }
}
