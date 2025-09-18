import 'package:flutter/foundation.dart';
import 'package:flutter/foundation.dart';
import '../models/models.dart';

class HelpRequestProvider with ChangeNotifier {
  List<HelpRequest> _helpRequests = [];
  List<HelpRequest> _userHelpRequests = [];
  bool _isLoading = false;
  String? _errorMessage;
  HelpCategory? _selectedCategory;

  List<HelpRequest> get helpRequests => _helpRequests;
  List<HelpRequest> get userHelpRequests => _userHelpRequests;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  HelpCategory? get selectedCategory => _selectedCategory;

  List<HelpRequest> get filteredHelpRequests {
    if (_selectedCategory == null) {
      return _helpRequests.where((request) => request.isActive).toList();
    }
    return _helpRequests
        .where((request) => request.isActive && request.category == _selectedCategory)
        .toList();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  void setSelectedCategory(HelpCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void clearCategoryFilter() {
    _selectedCategory = null;
    notifyListeners();
  }

  void addHelpRequest(HelpRequest request) {
    _helpRequests.insert(0, request);
    notifyListeners();
  }

  void updateHelpRequest(HelpRequest updatedRequest) {
    final index = _helpRequests.indexWhere((r) => r.id == updatedRequest.id);
    if (index != -1) {
      _helpRequests[index] = updatedRequest;
    }
    
    // Also update in user help requests if it exists there
    final userIndex = _userHelpRequests.indexWhere((r) => r.id == updatedRequest.id);
    if (userIndex != -1) {
      _userHelpRequests[userIndex] = updatedRequest;
    }
    
    notifyListeners();
  }

  void deleteHelpRequest(String requestId) {
    _helpRequests.removeWhere((r) => r.id == requestId);
    _userHelpRequests.removeWhere((r) => r.id == requestId);
    notifyListeners();
  }

  void incrementHelpCount(String requestId) {
    final index = _helpRequests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      _helpRequests[index] = _helpRequests[index].copyWith(
        helpCount: _helpRequests[index].helpCount + 1,
      );
      notifyListeners();
    }
  }

  Future<void> loadHelpRequests() async {
    setLoading(true);
    try {
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));
      
      // Mock data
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

      _helpRequests = [
        HelpRequest(
          id: 'help_1',
          title: 'Matkap lazım',
          description: 'Bir saatliğine delik açmam gerek, kimde varsa ödünç alabilir miyim?',
          category: HelpCategory.household,
          requester: mockUser1,
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
          location: 'Moda',
          helpCount: 3,
        ),
        HelpRequest(
          id: 'help_2',
          title: 'Matematik ödev yardımı',
          description: '8. sınıf matematik, 30 dakika sürer. Çocuğum takıldı birkaç soruda.',
          category: HelpCategory.course,
          requester: mockUser2,
          createdAt: DateTime.now().subtract(const Duration(hours: 5)),
          location: 'Fenerbahçe',
          helpCount: 1,
        ),
        HelpRequest(
          id: 'help_3',
          title: 'Kargo paketi alabilecek var mı?',
          description: 'Yarın evde olmayacağım, kapıda da yok. Paket komşuya bırakılabilir.',
          category: HelpCategory.package,
          requester: mockUser1,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          location: 'Caferağa',
          helpCount: 2,
        ),
      ];
      
      setError(null);
    } catch (e) {
      setError('Yardım ilanları yüklenirken hata oluştu: $e');
    } finally {
      setLoading(false);
    }
  }

  Future<void> loadUserHelpRequests(String userId) async {
    setLoading(true);
    try {
      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 500));
      
      // If main help requests are not loaded, load them first
      if (_helpRequests.isEmpty) {
        await loadHelpRequests();
      }
      
      // Add some mock user help requests for current user
      if (userId == 'user_1') {
        final currentUser = User(
          id: 'user_1',
          name: 'Ayşe Kaya',
          phone: '0532***1234',
          location: 'Kadıköy, İstanbul',
          avatarUrl: '',
        );
        
        final userMockRequests = [
          HelpRequest(
            id: 'help_user_1',
            title: 'Matkap lazim',
            description: 'Bir saatliğine delik açmam gerek, kimde varsa ödünç alabilir miyim?',
            category: HelpCategory.household,
            requester: currentUser,
            createdAt: DateTime.now().subtract(const Duration(hours: 2)),
            location: 'Moda',
            helpCount: 3,
            isActive: true,
          ),
          HelpRequest(
            id: 'help_user_2',
            title: 'Matematik ödev yardımı',
            description: '8. sınıf matematik, 30 dakika sürer. Çocuğum takıldı birkaç soruda.',
            category: HelpCategory.course,
            requester: currentUser,
            createdAt: DateTime.now().subtract(const Duration(hours: 5)),
            location: 'Fenerbahçe',
            helpCount: 1,
            isActive: false,
          ),
        ];
        
        _userHelpRequests = userMockRequests;
      } else {
        _userHelpRequests = _helpRequests.where((r) => r.requester.id == userId).toList();
      }
      
      setError(null);
    } catch (e) {
      setError('Kullanıcı ilanları yüklenirken hata oluştu: $e');
    } finally {
      setLoading(false);
    }
  }

  Future<void> createHelpRequest({
    required String title,
    required String description,
    required HelpCategory category,
    required User requester,
    required String location,
  }) async {
    setLoading(true);
    try {
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));
      
      final newRequest = HelpRequest(
        id: 'help_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        description: description,
        category: category,
        requester: requester,
        createdAt: DateTime.now(),
        location: location,
      );
      
      addHelpRequest(newRequest);
      setError(null);
    } catch (e) {
      setError('İlan oluşturulurken hata oluştu: $e');
    } finally {
      setLoading(false);
    }
  }
}