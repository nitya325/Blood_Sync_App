import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class StorageService {
  static const String _usersKey = 'users';
  static const String _hospitalsKey = 'hospitals';
  static const String _donationsKey = 'donations';
  static const String _emergencyRequestsKey = 'emergency_requests';
  static const String _currentUserIdKey = 'current_user_id';

  Future<void> saveString(String key, String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } catch (e) {
      debugPrint('Error saving string: $e');
    }
  }

  Future<String?> getString(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(key);
    } catch (e) {
      debugPrint('Error getting string: $e');
      return null;
    }
  }

  Future<void> saveList(String key, List<Map<String, dynamic>> list) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = jsonEncode(list);
      await prefs.setString(key, jsonString);
    } catch (e) {
      debugPrint('Error saving list: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getList(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(key);
      if (jsonString == null) return [];
      final decoded = jsonDecode(jsonString) as List;
      return decoded.map((e) => e as Map<String, dynamic>).toList();
    } catch (e) {
      debugPrint('Error getting list for key $key: $e');
      return [];
    }
  }

  Future<void> remove(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(key);
    } catch (e) {
      debugPrint('Error removing key: $e');
    }
  }

  Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    } catch (e) {
      debugPrint('Error clearing storage: $e');
    }
  }

  String get usersKey => _usersKey;
  String get hospitalsKey => _hospitalsKey;
  String get donationsKey => _donationsKey;
  String get emergencyRequestsKey => _emergencyRequestsKey;
  String get currentUserIdKey => _currentUserIdKey;
}
