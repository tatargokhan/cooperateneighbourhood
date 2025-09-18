import 'user.dart';

enum MessageType {
  text,
  image,
  system,
}

class Message {
  final String id;
  final String conversationId;
  final User sender;
  final String content;
  final MessageType type;
  final DateTime createdAt;
  final bool isRead;
  final String? imageUrl;

  const Message({
    required this.id,
    required this.conversationId,
    required this.sender,
    required this.content,
    required this.type,
    required this.createdAt,
    this.isRead = false,
    this.imageUrl,
  });

  Message copyWith({
    String? id,
    String? conversationId,
    User? sender,
    String? content,
    MessageType? type,
    DateTime? createdAt,
    bool? isRead,
    String? imageUrl,
  }) {
    return Message(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      sender: sender ?? this.sender,
      content: content ?? this.content,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(createdAt);
    
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} dakika önce';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} saat önce';
    } else {
      return '${difference.inDays} gün önce';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversationId': conversationId,
      'sender': sender.toJson(),
      'content': content,
      'type': type.name,
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead,
      'imageUrl': imageUrl,
    };
  }

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] ?? '',
      conversationId: json['conversationId'] ?? '',
      sender: User.fromJson(json['sender'] ?? {}),
      content: json['content'] ?? '',
      type: MessageType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => MessageType.text,
      ),
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      isRead: json['isRead'] ?? false,
      imageUrl: json['imageUrl'],
    );
  }
}

class Conversation {
  final String id;
  final String helpRequestId;
  final User participant1;
  final User participant2;
  final List<Message> messages;
  final DateTime lastMessageTime;
  final int unreadCount;

  const Conversation({
    required this.id,
    required this.helpRequestId,
    required this.participant1,
    required this.participant2,
    required this.messages,
    required this.lastMessageTime,
    this.unreadCount = 0,
  });

  User getOtherParticipant(String currentUserId) {
    return participant1.id == currentUserId ? participant2 : participant1;
  }

  Message? get lastMessage {
    return messages.isNotEmpty ? messages.last : null;
  }

  Conversation copyWith({
    String? id,
    String? helpRequestId,
    User? participant1,
    User? participant2,
    List<Message>? messages,
    DateTime? lastMessageTime,
    int? unreadCount,
  }) {
    return Conversation(
      id: id ?? this.id,
      helpRequestId: helpRequestId ?? this.helpRequestId,
      participant1: participant1 ?? this.participant1,
      participant2: participant2 ?? this.participant2,
      messages: messages ?? this.messages,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'helpRequestId': helpRequestId,
      'participant1': participant1.toJson(),
      'participant2': participant2.toJson(),
      'messages': messages.map((m) => m.toJson()).toList(),
      'lastMessageTime': lastMessageTime.toIso8601String(),
      'unreadCount': unreadCount,
    };
  }

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'] ?? '',
      helpRequestId: json['helpRequestId'] ?? '',
      participant1: User.fromJson(json['participant1'] ?? {}),
      participant2: User.fromJson(json['participant2'] ?? {}),
      messages: (json['messages'] as List<dynamic>?)
          ?.map((m) => Message.fromJson(m))
          .toList() ?? [],
      lastMessageTime: DateTime.tryParse(json['lastMessageTime'] ?? '') ?? DateTime.now(),
      unreadCount: json['unreadCount'] ?? 0,
    );
  }
}