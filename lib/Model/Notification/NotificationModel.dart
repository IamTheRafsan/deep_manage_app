class NotificationModel {
  final String id;
  final String title;
  final String message;
  final bool readStatus;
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
    this.userId,
    this.userName,
    this.deleted = false,
    this.created_date,
    this.created_time,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'].toString(),
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      readStatus: json['readStatus'] ?? false,
      userId: json['user']?['id']?.toString() ?? json['user_id']?.toString(),
      userName: json['user']?['firstName'] ?? json['user_name'],
      deleted: json['deleted'] ?? false,
      created_date: json['created_date'] ?? '',
      created_time: json['created_time'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'readStatus': readStatus,
      'deleted': deleted,
    };
  }
}
