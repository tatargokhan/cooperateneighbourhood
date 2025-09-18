import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/providers.dart';
import '../widgets/widgets.dart' as widgets;
import '../theme/app_theme.dart';

class MessagesPage extends StatefulWidget {
  const MessagesPage({super.key});

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userProvider = context.read<UserProvider>();
      if (userProvider.currentUser != null) {
        context.read<MessageProvider>().loadConversations(userProvider.currentUser!.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mesajlarım'),
      ),
      body: Consumer<MessageProvider>(
        builder: (context, messageProvider, child) {
          if (messageProvider.isLoading) {
            return const widgets.LoadingWidget(
              message: 'Mesajlar yükleniyor...',
            );
          }

          if (messageProvider.errorMessage != null) {
            return widgets.ErrorWidget(
              message: messageProvider.errorMessage!,
              onRetry: () {
                final userProvider = context.read<UserProvider>();
                if (userProvider.currentUser != null) {
                  messageProvider.loadConversations(userProvider.currentUser!.id);
                }
              },
            );
          }

          final conversations = messageProvider.conversations;

          if (conversations.isEmpty) {
            return const widgets.EmptyStateWidget(
              title: 'Henüz mesajınız yok',
              subtitle: 'Bir yardım ilanına yardım ettiğinizde burada mesajlar görünecek',
              icon: Icons.message_outlined,
            );
          }

          return ListView.separated(
            itemCount: conversations.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final conversation = conversations[index];
              final currentUserId = context.read<UserProvider>().currentUser?.id ?? '';
              
              return widgets.ConversationTile(
                conversation: conversation,
                currentUserId: currentUserId,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ChatPage(
                        conversationId: conversation.id,
                      ),
                    ),
                  );
                  
                  // Mark as read
                  messageProvider.markConversationAsRead(conversation.id);
                },
              );
            },
          );
        },
      ),
    );
  }
}

class ChatPage extends StatefulWidget {
  final String conversationId;

  const ChatPage({
    super.key,
    required this.conversationId,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<MessageProvider>(
          builder: (context, messageProvider, child) {
            final conversation = messageProvider.getConversationById(widget.conversationId);
            if (conversation == null) {
              return const Text('Sohbet');
            }
            
            final currentUserId = context.read<UserProvider>().currentUser?.id ?? '';
            final otherUser = conversation.getOtherParticipant(currentUserId);
            
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  otherUser.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  otherUser.location,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            );
          },
        ),
      ),
      body: Column(
        children: [
          // Messages List
          Expanded(
            child: Consumer<MessageProvider>(
              builder: (context, messageProvider, child) {
                final conversation = messageProvider.getConversationById(widget.conversationId);
                if (conversation == null) {
                  return const Center(
                    child: Text('Sohbet bulunamadı'),
                  );
                }

                final messages = conversation.messages;
                final currentUserId = context.read<UserProvider>().currentUser?.id ?? '';

                if (messages.isEmpty) {
                  return const Center(
                    child: Text('Henüz mesaj yok'),
                  );
                }

                _scrollToBottom();

                return ListView.builder(
                  controller: _scrollController,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final isMe = message.sender.id == currentUserId;
                    
                    return widgets.MessageBubble(
                      message: message,
                      isMe: isMe,
                    );
                  },
                );
              },
            ),
          ),
          
          // Message Input
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: AppColors.border),
              ),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: const InputDecoration(
                        hintText: 'Mesajınızı yazın...',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                      ),
                      maxLines: null,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _sendMessage,
                    icon: const Icon(
                      Icons.send,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _sendMessage() {
    final content = _messageController.text.trim();
    if (content.isEmpty) return;

    final userProvider = context.read<UserProvider>();
    final messageProvider = context.read<MessageProvider>();
    
    if (userProvider.currentUser != null) {
      messageProvider.sendMessage(
        conversationId: widget.conversationId,
        content: content,
        sender: userProvider.currentUser!,
      );
      
      _messageController.clear();
      _scrollToBottom();
    }
  }
}