class Message {
  final String id;
  final String content;
  final bool isUser;
  final DateTime timestamp;

  Message({
    required this.id,
    required this.content,
    required this.isUser,
    required this.timestamp,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    // Handle null timestamp - use current date as fallback
    DateTime timestamp;
    if (json['timestamp'] == null) {
      timestamp = DateTime.now();
    } else {
      try {
        timestamp = DateTime.parse(json['timestamp'].toString());
      } catch (e) {
        timestamp = DateTime.now(); // Fallback if parsing fails
      }
    }
    
    return Message(
      id: json['id'].toString(),
      content: json['content'].toString(),
      isUser: json['isUser'] is bool ? json['isUser'] : (json['isUser'] == 1 || json['isUser'] == '1' || json['isUser'] == true),
      timestamp: timestamp,
    );
  }
}