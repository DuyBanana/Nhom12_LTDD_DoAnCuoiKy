class MessageModel {
  const MessageModel({
    required this.id,
    required this.text,
    required this.isMe,
    required this.time,
    this.seen = false,
  });

  final String id;
  final String text;
  final bool isMe;
  final String time;
  final bool seen;
}
