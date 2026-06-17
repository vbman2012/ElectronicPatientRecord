import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../models/audit.dart';

class DashboardService extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  // Dashboard Summary
  Future<Map<String, dynamic>> getDashboardSummary() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _apiClient.get('/dashboard/summary');
      
      final totalPatients = response['total_patients'] ?? 0;
      final visitsToday = response['visits_today'] ?? 0;
      final totalDocuments = response['total_documents'] ?? 0;
      final abnormalVitalsCount = response['abnormal_vitals_count'] ?? 0;
      
      final recentLogs = (response['recent_activities'] as List?)
          ?.map((log) => AuditLogModel.fromJson(log))
          .toList() ?? [];

      return {
        'total_patients': totalPatients,
        'visits_today': visitsToday,
        'total_documents': totalDocuments,
        'abnormal_vitals_count': abnormalVitalsCount,
        'recent_activities': recentLogs,
      };
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // System Audit Logs (Super Admin only)
  Future<Map<String, dynamic>> getAuditLogs({
    String? userId,
    String? action,
    String? entityType,
    int page = 1,
    int size = 20,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      String query = '?page=$page&size=$size';
      if (userId != null && userId.isNotEmpty) query += '&user_id=$userId';
      if (action != null && action.isNotEmpty) query += '&action=$action';
      if (entityType != null && entityType.isNotEmpty) query += '&entity_type=$entityType';

      final response = await _apiClient.get('/audit-logs$query');
      final items = (response['items'] as List)
          .map((item) => AuditLogModel.fromJson(item))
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
}
