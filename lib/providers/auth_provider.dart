import 'package:flutter/foundation.dart';

class AuthProvider extends ChangeNotifier {
  bool _isAuthenticated = false;
  bool _isOnboardingComplete = false;
  String? _userEmail;
  String? _companyName;
  String? _industry;
  String? _businessDescription;

  bool get isAuthenticated => _isAuthenticated;
  bool get isOnboardingComplete => _isOnboardingComplete;
  String? get userEmail => _userEmail;
  String? get companyName => _companyName;
  String? get industry => _industry;
  String? get businessDescription => _businessDescription;

  // Login
  Future<bool> login(String email, String password) async {
    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));
    
    // For demo purposes, accept any non-empty credentials
    if (email.isNotEmpty && password.isNotEmpty) {
      _isAuthenticated = true;
      _userEmail = email;
      notifyListeners();
      return true;
    }
    return false;
  }

  // Signup
  Future<bool> signup(String email, String password, String confirmPassword) async {
    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));
    
    // For demo purposes, accept any non-empty credentials
    if (email.isNotEmpty && password.isNotEmpty && password == confirmPassword) {
      _isAuthenticated = true;
      _userEmail = email;
      notifyListeners();
      return true;
    }
    return false;
  }

  // Complete onboarding
  void completeOnboarding({
    required String companyName,
    required String industry,
    required String businessDescription,
  }) {
    _companyName = companyName;
    _industry = industry;
    _businessDescription = businessDescription;
    _isOnboardingComplete = true;
    notifyListeners();
  }

  // Logout
  void logout() {
    _isAuthenticated = false;
    _isOnboardingComplete = false;
    _userEmail = null;
    _companyName = null;
    _industry = null;
    _businessDescription = null;
    notifyListeners();
  }
}
