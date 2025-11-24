import 'package:bloodsync/models/hospital_model.dart';
import 'package:bloodsync/services/storage_service.dart';
import 'package:flutter/foundation.dart';

class HospitalService {
  final StorageService _storage = StorageService();

  Future<void> initializeSampleData() async {
    final existing = await getAllHospitals();
    if (existing.isNotEmpty) return;

    final sampleHospitals = _getSampleHospitals();
    await _storage.saveList(
      _storage.hospitalsKey,
      sampleHospitals.map((h) => h.toJson()).toList(),
    );
  }

  List<HospitalModel> _getSampleHospitals() {
    final now = DateTime.now();
    return [
      HospitalModel(
        id: 'h1',
        name: 'City General Hospital',
        address: '123 Main Street, Downtown',
        city: 'New York',
        latitude: 40.7589,
        longitude: -73.9851,
        phone: '+1-212-555-0101',
        email: 'info@citygeneral.com',
        bloodInventory: {'A+': 45, 'A-': 12, 'B+': 38, 'B-': 8, 'O+': 67, 'O-': 15, 'AB+': 22, 'AB-': 6},
        createdAt: now,
        updatedAt: now,
      ),
      HospitalModel(
        id: 'h2',
        name: 'St. Mary Medical Center',
        address: '456 Oak Avenue, Midtown',
        city: 'New York',
        latitude: 40.7614,
        longitude: -73.9776,
        phone: '+1-212-555-0102',
        email: 'contact@stmary.com',
        bloodInventory: {'A+': 52, 'A-': 18, 'B+': 41, 'B-': 11, 'O+': 73, 'O-': 19, 'AB+': 28, 'AB-': 9},
        createdAt: now,
        updatedAt: now,
      ),
      HospitalModel(
        id: 'h3',
        name: 'Metro Community Hospital',
        address: '789 Park Boulevard, Uptown',
        city: 'New York',
        latitude: 40.7736,
        longitude: -73.9566,
        phone: '+1-212-555-0103',
        email: 'info@metrohealth.com',
        bloodInventory: {'A+': 31, 'A-': 9, 'B+': 27, 'B-': 5, 'O+': 49, 'O-': 11, 'AB+': 16, 'AB-': 4},
        createdAt: now,
        updatedAt: now,
      ),
      HospitalModel(
        id: 'h4',
        name: 'Mercy Hospital',
        address: '321 Elm Street, South District',
        city: 'Los Angeles',
        latitude: 34.0522,
        longitude: -118.2437,
        phone: '+1-213-555-0201',
        email: 'contact@mercy.com',
        bloodInventory: {'A+': 58, 'A-': 21, 'B+': 46, 'B-': 13, 'O+': 81, 'O-': 24, 'AB+': 34, 'AB-': 12},
        createdAt: now,
        updatedAt: now,
      ),
      HospitalModel(
        id: 'h5',
        name: 'Sunrise Medical Center',
        address: '654 Cedar Lane, East Side',
        city: 'Los Angeles',
        latitude: 34.0407,
        longitude: -118.2468,
        phone: '+1-213-555-0202',
        email: 'info@sunrise.com',
        bloodInventory: {'A+': 39, 'A-': 14, 'B+': 33, 'B-': 7, 'O+': 61, 'O-': 17, 'AB+': 24, 'AB-': 8},
        createdAt: now,
        updatedAt: now,
      ),
      HospitalModel(
        id: 'h6',
        name: 'Central Hospital',
        address: '987 Washington Ave, Central',
        city: 'Chicago',
        latitude: 41.8781,
        longitude: -87.6298,
        phone: '+1-312-555-0301',
        email: 'info@centralhospital.com',
        bloodInventory: {'A+': 44, 'A-': 16, 'B+': 37, 'B-': 9, 'O+': 69, 'O-': 20, 'AB+': 26, 'AB-': 10},
        createdAt: now,
        updatedAt: now,
      ),
      HospitalModel(
        id: 'h7',
        name: 'Lakeside Health Center',
        address: '147 Lake Shore Drive, Lakeview',
        city: 'Chicago',
        latitude: 41.9408,
        longitude: -87.6556,
        phone: '+1-312-555-0302',
        email: 'contact@lakeside.com',
        bloodInventory: {'A+': 36, 'A-': 10, 'B+': 29, 'B-': 6, 'O+': 54, 'O-': 13, 'AB+': 19, 'AB-': 5},
        createdAt: now,
        updatedAt: now,
      ),
      HospitalModel(
        id: 'h8',
        name: 'Phoenix Valley Hospital',
        address: '258 Desert Road, Valley Center',
        city: 'Phoenix',
        latitude: 33.4484,
        longitude: -112.0740,
        phone: '+1-602-555-0401',
        email: 'info@phoenixvalley.com',
        bloodInventory: {'A+': 50, 'A-': 19, 'B+': 42, 'B-': 12, 'O+': 76, 'O-': 22, 'AB+': 31, 'AB-': 11},
        createdAt: now,
        updatedAt: now,
      ),
    ];
  }

  Future<List<HospitalModel>> getAllHospitals() async {
    try {
      final jsonList = await _storage.getList(_storage.hospitalsKey);
      return jsonList.map((json) => HospitalModel.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error loading hospitals: $e');
      return [];
    }
  }

  Future<HospitalModel?> getHospitalById(String id) async {
    final hospitals = await getAllHospitals();
    try {
      return hospitals.firstWhere((h) => h.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<List<HospitalModel>> getHospitalsByCity(String city) async {
    final hospitals = await getAllHospitals();
    return hospitals.where((h) => h.city.toLowerCase() == city.toLowerCase()).toList();
  }

  Future<List<HospitalModel>> getHospitalsWithBloodGroup(String bloodGroup) async {
    final hospitals = await getAllHospitals();
    return hospitals.where((h) => (h.bloodInventory[bloodGroup] ?? 0) > 0).toList();
  }

  Future<void> updateHospitalInventory(String hospitalId, Map<String, int> newInventory) async {
    try {
      final hospitals = await getAllHospitals();
      final index = hospitals.indexWhere((h) => h.id == hospitalId);
      if (index == -1) return;

      hospitals[index] = hospitals[index].copyWith(
        bloodInventory: newInventory,
        updatedAt: DateTime.now(),
      );

      await _storage.saveList(
        _storage.hospitalsKey,
        hospitals.map((h) => h.toJson()).toList(),
      );
    } catch (e) {
      debugPrint('Error updating hospital inventory: $e');
    }
  }

  List<String> getCities() => ['New York', 'Los Angeles', 'Chicago', 'Phoenix'];

  List<String> getBloodGroups() => ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];
}
