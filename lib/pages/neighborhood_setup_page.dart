import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/providers.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import 'dart:math';

class NeighborhoodSetupPage extends StatefulWidget {
  final bool isJoining;

  const NeighborhoodSetupPage({
    super.key,
    required this.isJoining,
  });

  @override
  State<NeighborhoodSetupPage> createState() => _NeighborhoodSetupPageState();
}

class _NeighborhoodSetupPageState extends State<NeighborhoodSetupPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isJoining ? 'Mahalleye Katıl' : 'Mahalle Kur'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Header Icon and Title
              Icon(
                widget.isJoining ? Icons.group_add : Icons.add_location,
                size: 80,
                color: AppColors.primary,
              ),
              const SizedBox(height: 24),
              Text(
                widget.isJoining 
                    ? 'Mevcut Bir Mahalleye Katıl'
                    : 'Yeni Mahalle Oluştur',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                widget.isJoining
                    ? 'Mahalle kodunu girerek komşularınızla bağlantı kurun'
                    : 'Komşularınızın katılabileceği bir mahalle oluşturun',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              
              // Form Fields
              if (widget.isJoining) ...[
                // Join Neighborhood - Code Input
                TextFormField(
                  controller: _codeController,
                  decoration: const InputDecoration(
                    labelText: 'Mahalle Kodu',
                    hintText: 'ABC123',
                    prefixIcon: Icon(Icons.qr_code),
                  ),
                  textCapitalization: TextCapitalization.characters,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Mahalle kodu gerekli';
                    }
                    if (value.trim().length != 6) {
                      return 'Mahalle kodu 6 karakter olmalı';
                    }
                    return null;
                  },
                ),
              ] else ...[
                // Create Neighborhood - Name Input
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Mahalle Adı',
                    hintText: 'Güzel Mahalle',
                    prefixIcon: Icon(Icons.location_city),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Mahalle adı gerekli';
                    }
                    if (value.trim().length < 3) {
                      return 'Mahalle adı en az 3 karakter olmalı';
                    }
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 32),
              
              // Action Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleAction,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(widget.isJoining ? 'Katıl' : 'Oluştur'),
                ),
              ),
              const SizedBox(height: 16),
              
              // Info Card
              Card(
                color: AppColors.surfaceVariant,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.isJoining
                            ? 'Mahalle Kodunu Nereden Bulabilirim?'
                            : 'Mahalle Kodu Nasıl Çalışır?',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.isJoining
                            ? 'Mahalle kodunu komşularınızdan alabilir veya mahalle kurucusundan öğrenebilirsiniz.'
                            : 'Mahalle oluşturduğunuzda size özel bir kod verilecek. Bu kodu komşularınızla paylaşarak onların da katılmasını sağlayabilirsiniz.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleAction() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final userProvider = context.read<UserProvider>();
      final currentUser = userProvider.currentUser;
      
      if (currentUser == null) {
        throw Exception('Kullanıcı bilgisi bulunamadı');
      }

      // Simulate network delay
      await Future.delayed(const Duration(seconds: 2));

      if (widget.isJoining) {
        // Join existing neighborhood
        await _joinNeighborhood(currentUser);
      } else {
        // Create new neighborhood
        await _createNeighborhood(currentUser);
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isJoining 
                  ? 'Mahalleye başarıyla katıldınız!'
                  : 'Mahalle başarıyla oluşturuldu!',
            ),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _joinNeighborhood(User currentUser) async {
    final code = _codeController.text.trim().toUpperCase();
    
    // Since there's no database, accept any 6-character code and assign to default neighborhood
    if (code.length != 6) {
      throw Exception('Geçersiz mahalle kodu');
    }

    final userProvider = context.read<UserProvider>();
    final updatedUser = currentUser.copyWith(
      neighborhoodId: 'default_neighborhood',
      neighborhoodName: 'Varsayılan Mahalle',
      isNeighborhoodCreator: false,
    );
    
    userProvider.setCurrentUser(updatedUser);
  }

  Future<void> _createNeighborhood(User currentUser) async {
    final name = _nameController.text.trim();
    
    // Generate random neighborhood code
    final code = _generateNeighborhoodCode();
    
    final userProvider = context.read<UserProvider>();
    // Since there's no database, everyone gets assigned to the same default neighborhood
    final updatedUser = currentUser.copyWith(
      neighborhoodId: 'default_neighborhood',
      neighborhoodName: name.isNotEmpty ? name : 'Varsayılan Mahalle',
      isNeighborhoodCreator: true,
    );
    
    userProvider.setCurrentUser(updatedUser);

    // Show the generated code to user
    if (mounted) {
      _showGeneratedCode(code);
    }
  }

  String _generateNeighborhoodCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    return String.fromCharCodes(
      Iterable.generate(
        6,
        (_) => chars.codeUnitAt(random.nextInt(chars.length)),
      ),
    );
  }

  void _showGeneratedCode(String code) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Mahalle Oluşturuldu!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle,
              color: AppColors.success,
              size: 64,
            ),
            const SizedBox(height: 16),
            const Text('Mahalle kodunuz:'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                code,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Bu kodu komşularınızla paylaşarak onların da katılmasını sağlayabilirsiniz.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }
}