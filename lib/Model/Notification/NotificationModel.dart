class NotificationModel {
  final String id;
  final String title;
  final String message;
  final bool readStatus;
  final String? imageUrl;
  final String targetAudience;
  final String? targetTenantIds;
  final String? userId;
  final String? userName;
  final bool deleted;
  final String? created_date;
  final String? created_time;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    this.readStatus = false,
    this.imageUrl,
    this.targetAudience = 'ALL',
    this.targetTenantIds,
    this.userId,
    this.userName,
    this.deleted = false,
    this.created_date,
    this.created_time,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      readStatus: json['readStatus'] ?? false,
      imageUrl: json['imageUrl'] ?? json['image_url'],
      targetAudience: json['targetAudience'] ?? json['target_audience'] ?? 'ALL',
      targetTenantIds: json['targetTenantIds'] ?? json['target_tenant_ids'] ?? json['targetTenantId'] ?? json['target_tenant_id'],
      userId: json['user']?['id']?.toString() ?? json['user_id']?.toString(),
      userName: json['user']?['firstName'] ?? json['user_name'],
      deleted: json['deleted'] ?? false,
      created_date: json['created_date']?.toString() ?? '',
      created_time: json['created_time']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'readStatus': readStatus,
      'imageUrl': imageUrl,
      'targetAudience': targetAudience,
      'targetTenantIds': targetTenantIds,
      'deleted': deleted,
      'created_date': created_date,
      'created_time': created_time,
    };
  }
}
