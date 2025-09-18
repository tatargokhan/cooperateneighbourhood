import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/providers.dart';
import '../models/models.dart';
import '../widgets/widgets.dart' as widgets;
import '../theme/app_theme.dart';
import 'messages_page.dart';
// import 'create_help_request_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HelpRequestProvider>().loadHelpRequests();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<UserProvider>(
          builder: (context, userProvider, child) {
            final user = userProvider.currentUser;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Merhaba, ${user?.name ?? 'Kullanıcı'}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.normal,
                  ),
                ),
                Text(
                  user?.location ?? 'Konum',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            );
          },
        ),
        actions: [
          Consumer<UserProvider>(
            builder: (context, userProvider, child) {
              final user = userProvider.currentUser;
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Row(
                  children: [
                    const Icon(
                      Icons.star,
                      color: AppColors.secondary,
                      size: 20,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${user?.points ?? 0} puan',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Category Filter Chips
          Consumer<HelpRequestProvider>(
            builder: (context, provider, child) {
              return widgets.CategoryFilterChips(
                selectedCategory: provider.selectedCategory,
                onCategorySelected: provider.setSelectedCategory,
              );
            },
          ),
          const SizedBox(height: 8),
          
          // Help Requests List
          Expanded(
            child: Consumer<HelpRequestProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const widgets.LoadingWidget(
                    message: 'Yardım ilanları yükleniyor...',
                  );
                }

                if (provider.errorMessage != null) {
                  return widgets.ErrorWidget(
                    message: provider.errorMessage!,
                    onRetry: () => provider.loadHelpRequests(),
                  );
                }

                final filteredRequests = provider.filteredHelpRequests;

                if (filteredRequests.isEmpty) {
                  return widgets.EmptyStateWidget(
                    title: 'Henüz yardım ilanı yok',
                    subtitle: provider.selectedCategory != null
                        ? 'Bu kategoride henüz ilan bulunmuyor'
                        : 'İlk ilanı sen oluştur!',
                    icon: Icons.help_outline,
                    action: ElevatedButton(
                      onPressed: () {
                        // Navigator.of(context).push(
                        //   MaterialPageRoute(
                        //     builder: (context) => const CreateHelpRequestPage(),
                        //   ),
                        // );
                      },
                      child: const Text('İlan Oluştur'),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => provider.loadHelpRequests(),
                  child: ListView.builder(
                    itemCount: filteredRequests.length,
                    itemBuilder: (context, index) {
                      final helpRequest = filteredRequests[index];
                      return widgets.HelpRequestCard(
                        helpRequest: helpRequest,
                        onTap: () {
                          _showHelpRequestDetails(context, helpRequest);
                        },
                        onHelpPressed: () {
                          _handleHelpPressed(context, helpRequest);
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
        // Navigator.of(context).push(
        //   MaterialPageRoute(
        //     builder: (context) => const CreateHelpRequestPage(),
        //   ),
        // );
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showHelpRequestDetails(BuildContext context, HelpRequest helpRequest) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _HelpRequestDetailSheet(helpRequest: helpRequest),
    );
  }

  void _handleHelpPressed(BuildContext context, HelpRequest helpRequest) {
    final helpRequestProvider = context.read<HelpRequestProvider>();
    final userProvider = context.read<UserProvider>();
    final messageProvider = context.read<MessageProvider>();
    
    // Increment help count
    helpRequestProvider.incrementHelpCount(helpRequest.id);
    
    // Add points to user
    userProvider.incrementHelpProvidedCount();
    userProvider.updateUserPoints((userProvider.currentUser?.points ?? 0) + 1);
    
    // Create or find conversation and navigate to chat
    _createConversationAndNavigate(context, helpRequest, userProvider.currentUser!, messageProvider);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Yardım talebi gönderildi! Mesajlaşmaya yönlendiriliyorsunuz.'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _createConversationAndNavigate(BuildContext context, HelpRequest helpRequest, User currentUser, MessageProvider messageProvider) {
    // Create or find existing conversation
    final conversationId = 'conv_${helpRequest.id}_${currentUser.id}';
    
    // Create initial help request message
    final initialMessage = Message(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      conversationId: conversationId,
      sender: currentUser,
      content: 'Merhaba! "${helpRequest.title}" konusunda yardım etmek istiyorum.',
      type: MessageType.text,
      createdAt: DateTime.now(),
    );
    
    // Create conversation if it doesn't exist
    final existingConversation = messageProvider.getConversationById(conversationId);
    if (existingConversation == null) {
      final newConversation = Conversation(
        id: conversationId,
        helpRequestId: helpRequest.id,
        participant1: currentUser,
        participant2: helpRequest.requester,
        messages: [initialMessage],
        lastMessageTime: DateTime.now(),
      );
      
      // Add conversation to provider (mock implementation)
      messageProvider.conversations.insert(0, newConversation);
    } else {
      // Add message to existing conversation
      messageProvider.addMessage(conversationId, initialMessage);
    }
    
    // Navigate to chat page
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ChatPage(conversationId: conversationId),
      ),
    );
  }
}

class _HelpRequestDetailSheet extends StatelessWidget {
  final HelpRequest helpRequest;

  const _HelpRequestDetailSheet({required this.helpRequest});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          // User info
          Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: AppColors.primaryLight,
                child: Text(
                  helpRequest.requester.name.isNotEmpty
                      ? helpRequest.requester.name[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      helpRequest.requester.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      helpRequest.requester.location,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Title
          Text(
            helpRequest.title,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          
          // Description
          Text(
            helpRequest.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          
          // Details
          Row(
            children: [
              Icon(
                Icons.category,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                '${helpRequest.category.icon} ${helpRequest.category.displayName}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.location_on,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                helpRequest.location,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.access_time,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                helpRequest.timeAgo,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Kapat'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    // Handle help action
                  },
                  child: const Text('Yardım Et'),
                ),
              ),
            ],
          ),
          SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
        ],
      ),
    );
  }
}