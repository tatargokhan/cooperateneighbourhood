import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class UserProvider with ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get isAuthenticated => _currentUser != null;

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  void setCurrentUser(User user) {
    _currentUser = user;
    _errorMessage = null;
    notifyListeners();
  }

  void updateUserPoints(int newPoints) {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(points: newPoints);
      notifyListeners();
    }
  }

  void incrementHelpRequestsCount() {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(
        helpRequestsCount: _currentUser!.helpRequestsCount + 1,
      );
      notifyListeners();
    }
  }

  void incrementHelpProvidedCount() {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(
        helpProvidedCount: _currentUser!.helpProvidedCount + 1,
      );
      notifyListeners();
    }
  }

  void incrementThanksCount() {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(
        thanksCount: _currentUser!.thanksCount + 1,
      );
      notifyListeners();
    }
  }

  void logout() {
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }

  // Mock login function
  Future<void> login(String phone) async {
    setLoading(true);
    try {
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));
      
      // Try to get saved user data
      final prefs = await SharedPreferences.getInstance();
      final savedName = prefs.getString('user_name');
      
      // Mock user data
      final user = User(
        id: 'user_1',
        name: savedName ?? 'Ayşe Kaya',
        phone: phone,
        location: 'Kadıköy, İstanbul',
        avatarUrl: '',
        points: 42,
        helpRequestsCount: 1,
        helpProvidedCount: 12,
        thanksCount: 8,
        neighborhoodId: null,
        neighborhoodName: null,
        isNeighborhoodCreator: false,
      );
      
      setCurrentUser(user);
    } catch (e) {
      setError('Giriş yapılırken hata oluştu: $e');
    } finally {
      setLoading(false);
    }
  }

  // Login with complete user data
  Future<void> loginWithUserData({
    required String phone,
    required String name,
  }) async {
    setLoading(true);
    try {
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));
      
      // Mock user data with provided information
      final user = User(
        id: 'user_1',
        name: name,
        phone: phone,
        location: 'Kadıköy, İstanbul',
        avatarUrl: '',
        points: 42,
        helpRequestsCount: 1,
        helpProvidedCount: 12,
        thanksCount: 8,
        neighborhoodId: null,
        neighborhoodName: null,
        isNeighborhoodCreator: false,
      );
      
      setCurrentUser(user);
    } catch (e) {
      setError('Giriş yapılırken hata oluştu: $e');
    } finally {
      setLoading(false);
    }
  }

  // Check if user setup is completed
  Future<bool> isUserSetupCompleted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool('user_setup_completed') ?? false;
    } catch (e) {
      return false;
    }
  }

  // Load user from SharedPreferences
  Future<void> loadUserFromPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final phone = prefs.getString('user_phone');
      final name = prefs.getString('user_name');
      
      if (phone != null && name != null) {
        await loginWithUserData(phone: phone, name: name);
      }
    } catch (e) {
      setError('Kullanıcı bilgileri yüklenirken hata oluştu: $e');
    }
  }
}