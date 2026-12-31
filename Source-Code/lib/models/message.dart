class Message {
  final String id;
  final String sitRequestId;
  final String senderId;
  final String recipientId;
  final String body;
  final bool isRead;
  final DateTime sentAt;

  const Message({
    required this.id,
    required this.sitRequestId,
    required this.senderId,
    required this.recipientId,
    required this.body,
    this.isRead = false,
    required this.sentAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'sitRequestId': sitRequestId,
        'senderId': senderId,
        'recipientId': recipientId,
        'body': body,
        'isRead': isRead,
        'sentAt': sentAt.toIso8601String(),
      };

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        id: json['id'] as String,
        sitRequestId: json['sitRequestId'] as String,
        senderId: json['senderId'] as String,
        recipientId: json['recipientId'] as String,
        body: json['body'] as String? ?? '',
        isRead: json['isRead'] as bool? ?? false,
        sentAt: DateTime.parse(json['sentAt'] as String),
      );
}
