import 'package:flutter/foundation.dart';
import 'package:bloodsync/models/user_model.dart';
import 'package:bloodsync/services/auth_service.dart';
import 'package:bloodsync/services/user_service.dart';
import 'package:bloodsync/services/hospital_service.dart';
import 'package:bloodsync/services/donation_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final UserService _userService = UserService();
  final HospitalService _hospitalService = HospitalService();
  final DonationService _donationService = DonationService();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isInitialized = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;
  bool get isHospitalStaff => _currentUser?.isHospitalStaff ?? false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    _isLoading = true;
    notifyListeners();

    try {
      await _userService.initializeSampleData();
      await _hospitalService.initializeSampleData();
      await _donationService.initializeSampleData();

      _currentUser = await _authService.getCurrentUser();
      _isInitialized = true;
    } catch (e) {
      debugPrint('Error initializing auth provider: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authService.login(email, password);
      if (user != null) {
        _currentUser = user;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Invalid email or password';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Login failed: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _currentUser = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
