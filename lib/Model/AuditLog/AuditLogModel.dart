import 'dart:convert';

class AuditLogModel {
  final int id;
  final String entityType;
  final int entityId;
  final String action;
  final String? oldValue;
  final String? newValue;
  final String? changes;
  final String userId;
  final String createdDate;
  final String createdTime;

  AuditLogModel({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.action,
    this.oldValue,
    this.newValue,
    this.changes,
    required this.userId,
    required this.createdDate,
    required this.createdTime,
  });

  Map<String, dynamic>? get changesMap {
    if (changes == null || changes!.isEmpty) return null;
    try {
      return jsonDecode(changes!);
    } catch (e) {
      return null;
    }
  }

  factory AuditLogModel.fromJson(Map<String, dynamic> json) {
    return AuditLogModel(
      id: json['id'] ?? 0,
      entityType: json['entityType'] ?? '',
      entityId: json['entityId'] ?? 0,
      action: json['action'] ?? '',
      oldValue: json['oldValue']?.toString(),
      newValue: json['newValue']?.toString(),
      changes: json['changes']?.toString(),
      userId: json['userId'] ?? '',
      createdDate: json['created_date'] ?? '',
      createdTime: json['created_time'] ?? '',
    );
  }
}
