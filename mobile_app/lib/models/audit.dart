class AuditLogModel {
  final String id;
  final String? userId;
  final String action;
  final String entityType;
  final String? entityId;
  final DateTime timestamp;
  final String? ipAddress;
  final Map<String, dynamic>? details;
  final String? userEmail;

  AuditLogModel({
    required this.id,
    this.userId,
    required this.action,
    required this.entityType,
    this.entityId,
    required this.timestamp,
    this.ipAddress,
    this.details,
    this.userEmail,
  });

  factory AuditLogModel.fromJson(Map<String, dynamic> json) {
    return AuditLogModel(
      id: json['id'] ?? '',
      userId: json['user_id'],
      action: json['action'] ?? '',
      entityType: json['entity_type'] ?? '',
      entityId: json['entity_id'],
      timestamp: json['timestamp'] != null 
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
      ipAddress: json['ip_address'],
      details: json['details'] is Map<String, dynamic> ? json['details'] : null,
      userEmail: json['user_email'],
    );
  }
}
