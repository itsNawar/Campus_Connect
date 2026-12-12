class NotificationModel {
  final String id;
  final String recipientUid;
  final String senderUid;
  final String senderName;
  final String senderProfilePic;
  final String
      type; // 'friend_request', 'friend_accept', 'comment', 'upvote', 'award'
  final String title;
  final String body;
  final String? postId;
  final bool isRead;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.recipientUid,
    required this.senderUid,
    required this.senderName,
    required this.senderProfilePic,
    required this.type,
    required this.title,
    required this.body,
    this.postId,
    this.isRead = false,
    required this.createdAt,
  });

  NotificationModel copyWith({
    String? id,
    String? recipientUid,
    String? senderUid,
    String? senderName,
    String? senderProfilePic,
    String? type,
    String? title,
    String? body,
    String? postId,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      recipientUid: recipientUid ?? this.recipientUid,
      senderUid: senderUid ?? this.senderUid,
      senderName: senderName ?? this.senderName,
      senderProfilePic: senderProfilePic ?? this.senderProfilePic,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      postId: postId ?? this.postId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'recipientUid': recipientUid,
      'senderUid': senderUid,
      'senderName': senderName,
      'senderProfilePic': senderProfilePic,
      'type': type,
      'title': title,
      'body': body,
      'postId': postId,
      'isRead': isRead,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'] ?? '',
      recipientUid: map['recipientUid'] ?? '',
      senderUid: map['senderUid'] ?? '',
      senderName: map['senderName'] ?? '',
      senderProfilePic: map['senderProfilePic'] ?? '',
      type: map['type'] ?? 'comment',
      title: map['title'] ?? '',
      body: map['body'] ?? '',
      postId: map['postId'],
      isRead: map['isRead'] ?? false,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        map['createdAt'] ?? DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }
}
