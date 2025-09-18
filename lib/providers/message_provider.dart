import 'package:flutter/foundation.dart';
import '../models/models.dart';

class MessageProvider with ChangeNotifier {
  List<Conversation> _conversations = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Conversation> get conversations => _conversations;
  set conversations(List<Conversation> conversations) {
    _conversations = conversations;
    notifyListeners();
  }
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get totalUnreadCount {
    return _conversations.fold(0, (sum, conv) => sum + conv.unreadCount);
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  void addMessage(String conversationId, Message message) {
    final conversationIndex = _conversations.indexWhere((c) => c.id == conversationId);
    if (conversationIndex != -1) {
      final conversation = _conversations[conversationIndex];
      final updatedMessages = [...conversation.messages, message];
      _conversations[conversationIndex] = conversation.copyWith(
        messages: updatedMessages,
        lastMessageTime: message.createdAt,
      );
      
      // Move conversation to top
      final updatedConversation = _conversations.removeAt(conversationIndex);
      _conversations.insert(0, updatedConversation);
      
      notifyListeners();
    }
  }

  void markConversationAsRead(String conversationId) {
    final conversationIndex = _conversations.indexWhere((c) => c.id == conversationId);
    if (conversationIndex != -1) {
      _conversations[conversationIndex] = _conversations[conversationIndex].copyWith(
        unreadCount: 0,
      );
      notifyListeners();
    }
  }

  Future<void> loadConversations(String currentUserId) async {
    setLoading(true);
    try {
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));
      
      // Mock users
      final mockUser1 = User(
        id: 'user_2',
        name: 'Mehmet Demir',
        phone: '0532***4567',
        location: 'Kadıköy, İstanbul',
        avatarUrl: '',
      );

      final mockUser2 = User(
        id: 'user_3',
        name: 'Zeynep Yılmaz',
        phone: '0541***8901',
        location: 'Kadıköy, İstanbul',
        avatarUrl: '',
      );

      final currentUser = User(
        id: currentUserId,
        name: 'Ayşe Kaya',
        phone: '0532***4567',
        location: 'Kadıköy, İstanbul',
        avatarUrl: '',
      );

      // Mock conversations
      _conversations = [
        Conversation(
          id: 'conv_1',
          helpRequestId: 'help_2',
          participant1: currentUser,
          participant2: mockUser1,
          messages: [
            Message(
              id: 'msg_1',
              conversationId: 'conv_1',
              sender: mockUser1,
              content: 'Matematik ödev yardımı',
              type: MessageType.text,
              createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
            ),
            Message(
              id: 'msg_2',
              conversationId: 'conv_1',
              sender: mockUser1,
              content: 'Teşekkür ederim, çok yardımcı oldunuz!',
              type: MessageType.text,
              createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
            ),
          ],
          lastMessageTime: DateTime.now().subtract(const Duration(minutes: 10)),
        ),
        Conversation(
          id: 'conv_2',
          helpRequestId: 'help_3',
          participant1: currentUser,
          participant2: mockUser2,
          messages: [
            Message(
              id: 'msg_3',
              conversationId: 'conv_2',
              sender: mockUser2,
              content: 'Paket teslimi',
              type: MessageType.text,
              createdAt: DateTime.now().subtract(const Duration(days: 1)),
            ),
            Message(
              id: 'msg_4',
              conversationId: 'conv_2',
              sender: mockUser2,
              content: 'Yarın 14:00\'te uygun musunuz?',
              type: MessageType.text,
              createdAt: DateTime.now().subtract(const Duration(hours: 2)),
            ),
          ],
          lastMessageTime: DateTime.now().subtract(const Duration(hours: 2)),
          unreadCount: 1,
        ),
      ];
      
      setError(null);
    } catch (e) {
      setError('Mesajlar yüklenirken hata oluştu: $e');
    } finally {
      setLoading(false);
    }
  }

  Future<void> sendMessage({
    required String conversationId,
    required String content,
    required User sender,
    MessageType type = MessageType.text,
  }) async {
    try {
      final message = Message(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        conversationId: conversationId,
        sender: sender,
        content: content,
        type: type,
        createdAt: DateTime.now(),
      );
      
      addMessage(conversationId, message);
    } catch (e) {
      setError('Mesaj gönderilirken hata oluştu: $e');
    }
  }

  Conversation? getConversationById(String conversationId) {
    try {
      return _conversations.firstWhere((c) => c.id == conversationId);
    } catch (e) {
      return null;
    }
  }
}