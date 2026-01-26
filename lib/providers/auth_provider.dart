import 'package:flutter/foundation.dart';

// Enum to control the precise state of the UI (e.g., showing specific animations)
enum AuthStatus {
  unauthenticated,
  authenticating,
  authenticated,
  error,
}

class AuthProvider extends ChangeNotifier {
  // Core State
  AuthStatus _status = AuthStatus.unauthenticated;
  String _loadingMessage = "Initializing Secure Protocol...";
  String? _errorMessage;

  // User Data
  String? _userEmail;
  String? _companyName;
  String? _industry;
  String? _businessDescription;
  
  // "AI Compliance" Specific Data (Mocking a security clearance level)
  String _securityClearanceLevel = "Level 1"; 

  // Getters for the UI to consume
  AuthStatus get status => _status;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLoading => _status == AuthStatus.authenticating;
  String get loadingMessage => _loadingMessage;
  String? get errorMessage => _errorMessage;
  
  // User Getters
  String? get userEmail => _userEmail;
  String? get companyName => _companyName;
  String? get industry => _industry;
  String? get businessDescription => _businessDescription;
  String get securityClearanceLevel => _securityClearanceLevel;

  bool get isOnboardingComplete => 
      _companyName != null && _industry != null && _businessDescription != null;

  // ---------------------------------------------------------------------------
  // LOGIN LOGIC (Simulating a Secure Handshake)
  // ---------------------------------------------------------------------------
  Future<bool> login(String email, String password) async {
    _setLoading(true, "Establishing Secure Connection...");
    _errorMessage = null;

    try {
      // 1. Simulate Network Latency
      await Future.delayed(const Duration(milliseconds: 800));
      
      // 2. Simulate AI/Security Check (Update message for UI animation)
      _updateLoadingMessage("Verifying Credentials & Biometrics...");
      await Future.delayed(const Duration(milliseconds: 1000));

      // 3. Validation
      if (email.isNotEmpty && password.isNotEmpty) {
        _updateLoadingMessage("Access Granted. Decrypting Workspace...");
        await Future.delayed(const Duration(milliseconds: 600)); // Short delay to read "Access Granted"

        _status = AuthStatus.authenticated;
        _userEmail = email;
        _securityClearanceLevel = "Level 5 (Admin)"; // Mocking a high-level user
        notifyListeners();
        return true;
      } else {
        throw Exception("Invalid Credentials Provided");
      }
    } catch (e) {
      _setError("Security Mismatch: ${e.toString().replaceAll('Exception: ', '')}");
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // SIGNUP LOGIC
  // ---------------------------------------------------------------------------
  Future<bool> signup(String email, String password, String confirmPassword) async {
    _setLoading(true, "Registering New Agent...");
    _errorMessage = null;

    try {
      await Future.delayed(const Duration(milliseconds: 1500));

      if (email.isNotEmpty && password.isNotEmpty && password == confirmPassword) {
        _status = AuthStatus.authenticated;
        _userEmail = email;
        _securityClearanceLevel = "Level 1 (Provisional)";
        notifyListeners();
        return true;
      } else if (password != confirmPassword) {
        throw Exception("Password Mismatch Detected");
      } else {
        throw Exception("Invalid Entry");
      }
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // ONBOARDING LOGIC
  // ---------------------------------------------------------------------------
  Future<void> completeOnboarding({
    required String companyName,
    required String industry,
    required String businessDescription,
  }) async {
    _setLoading(true, "Configuring AI Models for $industry...");
    
    // Simulate configuring the AI environment for the specific industry
    await Future.delayed(const Duration(seconds: 2));

    _companyName = companyName;
    _industry = industry;
    _businessDescription = businessDescription;
    
    _status = AuthStatus.authenticated; // Ensure we go back to authenticated state
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // LOGOUT
  // ---------------------------------------------------------------------------
  void logout() {
    _status = AuthStatus.unauthenticated;
    _userEmail = null;
    _companyName = null;
    _industry = null;
    _businessDescription = null;
    _errorMessage = null;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // INTERNAL HELPERS
  // ---------------------------------------------------------------------------
  void _setLoading(bool loading, [String? message]) {
    _status = loading ? AuthStatus.authenticating : AuthStatus.unauthenticated;
    if (message != null) _loadingMessage = message;
    notifyListeners();
  }

  void _updateLoadingMessage(String message) {
    _loadingMessage = message;
    notifyListeners();
  }

  void _setError(String error) {
    _status = AuthStatus.error;
    _errorMessage = error;
    notifyListeners();
  }
}