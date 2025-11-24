import 'package:bloodsync/models/user_model.dart';
import 'package:bloodsync/services/storage_service.dart';
import 'package:flutter/foundation.dart';

class UserService {
  final StorageService _storage = StorageService();

  Future<void> initializeSampleData() async {
    final existing = await getAllUsers();
    if (existing.isNotEmpty) return;

    final sampleUsers = _getSampleUsers();
    await _storage.saveList(
      _storage.usersKey,
      sampleUsers.map((u) => u.toJson()).toList(),
    );
  }

  List<UserModel> _getSampleUsers() {
    final now = DateTime.now();
    return [
      UserModel(
        id: 'u1',
        email: 'john.doe@email.com',
        name: 'John Doe',
        phone: '+1-555-0101',
        isHospitalStaff: false,
        bloodGroup: 'O+',
        latitude: 40.7589,
        longitude: -73.9851,
        createdAt: now,
        updatedAt: now,
      ),
      UserModel(
        id: 'u2',
        email: 'sarah.wilson@email.com',
        name: 'Sarah Wilson',
        phone: '+1-555-0102',
        isHospitalStaff: false,
        bloodGroup: 'A+',
        latitude: 40.7614,
        longitude: -73.9776,
        createdAt: now,
        updatedAt: now,
      ),
      UserModel(
        id: 'u3',
        email: 'dr.smith@citygeneral.com',
        name: 'Dr. Michael Smith',
        phone: '+1-555-0201',
        isHospitalStaff: true,
        hospitalId: 'h1',
        bloodGroup: 'B+',
        latitude: 40.7589,
        longitude: -73.9851,
        createdAt: now,
        updatedAt: now,
      ),
      UserModel(
        id: 'u4',
        email: 'nurse.emily@stmary.com',
        name: 'Emily Johnson',
        phone: '+1-555-0202',
        isHospitalStaff: true,
        hospitalId: 'h2',
        bloodGroup: 'AB+',
        latitude: 40.7614,
        longitude: -73.9776,
        createdAt: now,
        updatedAt: now,
      ),
      UserModel(
        id: 'u5',
        email: 'mike.brown@email.com',
        name: 'Mike Brown',
        phone: '+1-555-0103',
        isHospitalStaff: false,
        bloodGroup: 'O-',
        latitude: 40.7736,
        longitude: -73.9566,
        createdAt: now,
        updatedAt: now,
      ),
    ];
  }

  Future<List<UserModel>> getAllUsers() async {
    try {
      final jsonList = await _storage.getList(_storage.usersKey);
      return jsonList.map((json) => UserModel.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error loading users: $e');
      return [];
    }
  }

  Future<UserModel?> getUserById(String id) async {
    final users = await getAllUsers();
    try {
      return users.firstWhere((u) => u.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<UserModel?> getUserByEmail(String email) async {
    final users = await getAllUsers();
    try {
      return users.firstWhere((u) => u.email.toLowerCase() == email.toLowerCase());
    } catch (e) {
      return null;
    }
  }

  Future<void> updateUser(UserModel user) async {
    try {
      final users = await getAllUsers();
      final index = users.indexWhere((u) => u.id == user.id);
      if (index == -1) {
        users.add(user);
      } else {
        users[index] = user.copyWith(updatedAt: DateTime.now());
      }
      await _storage.saveList(
        _storage.usersKey,
        users.map((u) => u.toJson()).toList(),
      );
    } catch (e) {
      debugPrint('Error updating user: $e');
    }
  }

  Future<void> createUser(UserModel user) async {
    await updateUser(user);
  }
}
