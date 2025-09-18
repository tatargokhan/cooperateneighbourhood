import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/providers.dart';
import '../models/models.dart';
import '../widgets/widgets.dart' as widgets;
import '../theme/app_theme.dart';

class MyPostsPage extends StatefulWidget {
  const MyPostsPage({super.key});

  @override
  State<MyPostsPage> createState() => _MyPostsPageState();
}

class _MyPostsPageState extends State<MyPostsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userProvider = context.read<UserProvider>();
      if (userProvider.currentUser != null) {
        context.read<HelpRequestProvider>().loadUserHelpRequests(userProvider.currentUser!.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('İlanlarım'),
      ),
      body: Consumer<HelpRequestProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const widgets.LoadingWidget(
              message: 'İlanlarınız yükleniyor...',
            );
          }

          if (provider.errorMessage != null) {
            return widgets.ErrorWidget(
              message: provider.errorMessage!,
              onRetry: () {
                final userProvider = context.read<UserProvider>();
                if (userProvider.currentUser != null) {
                  provider.loadUserHelpRequests(userProvider.currentUser!.id);
                }
              },
            );
          }

          final userHelpRequests = provider.userHelpRequests;

          if (userHelpRequests.isEmpty) {
            return widgets.EmptyStateWidget(
              title: 'Henüz ilan oluşturmadınız',
              subtitle: 'İlk ilanınızı oluşturun ve komşularınızdan yardım isteyin',
              icon: Icons.post_add,
              action: ElevatedButton(
                onPressed: () {
                  // TODO: Navigate to create help request page
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Yeni ilan oluşturma özelliği yakında eklenecek'),
                    ),
                  );
                },
                child: const Text('İlan Oluştur'),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () {
              final userProvider = context.read<UserProvider>();
              if (userProvider.currentUser != null) {
                return provider.loadUserHelpRequests(userProvider.currentUser!.id);
              }
              return Future.value();
            },
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: userHelpRequests.length,
              itemBuilder: (context, index) {
                final helpRequest = userHelpRequests[index];
                return _MyPostCard(
                  helpRequest: helpRequest,
                  onEdit: () => _editHelpRequest(helpRequest),
                  onDelete: () => _deleteHelpRequest(helpRequest),
                  onToggleStatus: () => _toggleHelpRequestStatus(helpRequest),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Navigate to create help request page
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Yeni ilan oluşturma özelliği yakında eklenecek'),
            ),
          );
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _editHelpRequest(HelpRequest helpRequest) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _EditHelpRequestSheet(helpRequest: helpRequest),
    );
  }

  void _deleteHelpRequest(HelpRequest helpRequest) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('İlanı Sil'),
        content: const Text('Bu ilanı silmek istediğinizden emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<HelpRequestProvider>().deleteHelpRequest(helpRequest.id);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('İlan silindi'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
            ),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }

  void _toggleHelpRequestStatus(HelpRequest helpRequest) {
    final provider = context.read<HelpRequestProvider>();
    final updatedRequest = helpRequest.copyWith(
      isActive: !helpRequest.isActive,
    );
    provider.updateHelpRequest(updatedRequest);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          helpRequest.isActive ? 'İlan pasif hale getirildi' : 'İlan aktif hale getirildi',
        ),
        backgroundColor: AppColors.success,
      ),
    );
  }
}

class _MyPostCard extends StatelessWidget {
  final HelpRequest helpRequest;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleStatus;

  const _MyPostCard({
    required this.helpRequest,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleStatus,
  });

  Color get _categoryColor {
    switch (helpRequest.category) {
      case HelpCategory.household:
        return AppColors.householdColor;
      case HelpCategory.course:
        return AppColors.courseColor;
      case HelpCategory.transportation:
        return AppColors.transportationColor;
      case HelpCategory.package:
        return AppColors.packageColor;
      case HelpCategory.other:
        return AppColors.otherColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with category and status
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _categoryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _categoryColor.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        helpRequest.category.icon,
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        helpRequest.category.displayName,
                        style: TextStyle(
                          color: _categoryColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: helpRequest.isActive
                        ? AppColors.success.withOpacity(0.1)
                        : AppColors.textHint.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    helpRequest.isActive ? 'Aktif' : 'Pasif',
                    style: TextStyle(
                      color: helpRequest.isActive ? AppColors.success : AppColors.textHint,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Title
            Text(
              helpRequest.title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            
            // Description
            Text(
              helpRequest.description,
              style: Theme.of(context).textTheme.bodyMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            
            // Footer with stats and actions
            Row(
              children: [
                Icon(
                  Icons.access_time,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  helpRequest.timeAgo,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(width: 16),
                if (helpRequest.helpCount > 0) ...[
                  Icon(
                    Icons.favorite,
                    size: 16,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${helpRequest.helpCount}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const Spacer(),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        onEdit();
                        break;
                      case 'toggle':
                        onToggleStatus();
                        break;
                      case 'delete':
                        onDelete();
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 20),
                          SizedBox(width: 8),
                          Text('Düzenle'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'toggle',
                      child: Row(
                        children: [
                          Icon(
                            helpRequest.isActive ? Icons.pause : Icons.play_arrow,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(helpRequest.isActive ? 'Pasifleştir' : 'Aktifleştir'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 20, color: AppColors.error),
                          SizedBox(width: 8),
                          Text('Sil', style: TextStyle(color: AppColors.error)),
                        ],
                      ),
                    ),
                  ],
                  child: const Icon(Icons.more_vert),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EditHelpRequestSheet extends StatefulWidget {
  final HelpRequest helpRequest;

  const _EditHelpRequestSheet({required this.helpRequest});

  @override
  State<_EditHelpRequestSheet> createState() => _EditHelpRequestSheetState();
}

class _EditHelpRequestSheetState extends State<_EditHelpRequestSheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late HelpCategory _selectedCategory;

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.helpRequest.title;
    _descriptionController.text = widget.helpRequest.description;
    _selectedCategory = widget.helpRequest.category;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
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
          
          Text(
            'İlanı Düzenle',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 24),
          
          Form(
            key: _formKey,
            child: Column(
              children: [
                // Title
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Başlık',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Başlık gerekli';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // Description
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Açıklama',
                  ),
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Açıklama gerekli';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // Category Selection
                DropdownButtonFormField<HelpCategory>(
                  initialValue: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                  ),
                  items: HelpCategory.values.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Row(
                        children: [
                          Text(category.icon),
                          const SizedBox(width: 8),
                          Text(category.displayName),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedCategory = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 24),
                
                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('İptal'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _saveChanges,
                        child: const Text('Kaydet'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _saveChanges() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final updatedRequest = widget.helpRequest.copyWith(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _selectedCategory,
    );

    context.read<HelpRequestProvider>().updateHelpRequest(updatedRequest);
    
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('İlan güncellendi'),
        backgroundColor: AppColors.success,
      ),
    );
  }
}