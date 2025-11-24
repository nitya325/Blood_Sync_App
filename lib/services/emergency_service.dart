import 'package:bloodsync/models/emergency_request_model.dart';
import 'package:bloodsync/models/hospital_model.dart';
import 'package:bloodsync/services/storage_service.dart';
import 'package:bloodsync/services/hospital_service.dart';
import 'package:bloodsync/services/location_service.dart';
import 'package:flutter/foundation.dart';

class EmergencyService {
  final StorageService _storage = StorageService();
  final HospitalService _hospitalService = HospitalService();
  final LocationService _locationService = LocationService();

  Future<List<EmergencyRequestModel>> getAllRequests() async {
    try {
      final jsonList = await _storage.getList(_storage.emergencyRequestsKey);
      return jsonList.map((json) => EmergencyRequestModel.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error loading emergency requests: $e');
      return [];
    }
  }

  Future<List<EmergencyRequestModel>> getActiveRequests() async {
    final requests = await getAllRequests();
    return requests.where((r) => r.status == 'Active').toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  Future<EmergencyRequestModel> createEmergencyRequest({
    required String requesterId,
    required String requesterName,
    required String requesterPhone,
    required String bloodGroup,
    required double latitude,
    required double longitude,
    String? locationName,
  }) async {
    try {
      final nearestHospitals = await _findNearestHospitalsWithBlood(
        bloodGroup: bloodGroup,
        latitude: latitude,
        longitude: longitude,
      );

      final request = EmergencyRequestModel(
        id: 'er_${DateTime.now().millisecondsSinceEpoch}',
        requesterId: requesterId,
        requesterName: requesterName,
        requesterPhone: requesterPhone,
        bloodGroup: bloodGroup,
        latitude: latitude,
        longitude: longitude,
        locationName: locationName,
        timestamp: DateTime.now(),
        status: 'Active',
        nearestHospitals: nearestHospitals,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final requests = await getAllRequests();
      requests.add(request);
      await _storage.saveList(
        _storage.emergencyRequestsKey,
        requests.map((r) => r.toJson()).toList(),
      );

      return request;
    } catch (e) {
      debugPrint('Error creating emergency request: $e');
      rethrow;
    }
  }

  Future<List<HospitalModel>> _findNearestHospitalsWithBlood({
    required String bloodGroup,
    required double latitude,
    required double longitude,
  }) async {
    final hospitals = await _hospitalService.getHospitalsWithBloodGroup(bloodGroup);

    final hospitalsWithDistance = hospitals.map((hospital) {
      final distance = _locationService.calculateDistance(
        latitude,
        longitude,
        hospital.latitude,
        hospital.longitude,
      );
      return {'hospital': hospital, 'distance': distance};
    }).toList();

    hospitalsWithDistance.sort((a, b) =>
        (a['distance'] as double).compareTo(b['distance'] as double)
    );

    return hospitalsWithDistance
        .take(10)
        .map((e) => e['hospital'] as HospitalModel)
        .toList();
  }

  Future<void> updateRequestStatus(String requestId, String status) async {
    try {
      final requests = await getAllRequests();
      final index = requests.indexWhere((r) => r.id == requestId);
      if (index == -1) return;

      requests[index] = requests[index].copyWith(
        status: status,
        updatedAt: DateTime.now(),
      );

      await _storage.saveList(
        _storage.emergencyRequestsKey,
        requests.map((r) => r.toJson()).toList(),
      );
    } catch (e) {
      debugPrint('Error updating request status: $e');
    }
  }
}
