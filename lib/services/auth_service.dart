import 'package:bloodsync/models/user_model.dart';
import 'package:bloodsync/services/storage_service.dart';
import 'package:bloodsync/services/user_service.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  final StorageService _storage = StorageService();
  final UserService _userService = UserService();

  Future<UserModel?> login(String email, String password) async {
    try {
      final user = await _userService.getUserByEmail(email);
      if (user != null) {
        await _storage.saveString(_storage.currentUserIdKey, user.id);
        return user;
      }
      return null;
    } catch (e) {
      debugPrint('Error during login: $e');
      return null;
    }
  }

  Future<UserModel?> getCurrentUser() async {
    try {
      final userId = await _storage.getString(_storage.currentUserIdKey);
      if (userId == null) return null;
      return await _userService.getUserById(userId);
    } catch (e) {
      debugPrint('Error getting current user: $e');
      return null;
    }
  }

  Future<bool> isLoggedIn() async {
    final userId = await _storage.getString(_storage.currentUserIdKey);
    return userId != null;
  }

  Future<void> logout() async {
    await _storage.remove(_storage.currentUserIdKey);
  }
}
