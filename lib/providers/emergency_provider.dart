import 'package:flutter/foundation.dart';
import 'package:bloodsync/models/emergency_request_model.dart';
import 'package:bloodsync/services/emergency_service.dart';

class EmergencyProvider extends ChangeNotifier {
  final EmergencyService _emergencyService = EmergencyService();

  List<EmergencyRequestModel> _activeRequests = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<EmergencyRequestModel> get activeRequests => _activeRequests;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadActiveRequests() async {
    _isLoading = true;
    notifyListeners();

    try {
      _activeRequests = await _emergencyService.getActiveRequests();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to load emergency requests';
      debugPrint('Error loading active requests: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<EmergencyRequestModel?> createEmergencyRequest({
    required String requesterId,
    required String requesterName,
    required String requesterPhone,
    required String bloodGroup,
    required double latitude,
    required double longitude,
    String? locationName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final request = await _emergencyService.createEmergencyRequest(
        requesterId: requesterId,
        requesterName: requesterName,
        requesterPhone: requesterPhone,
        bloodGroup: bloodGroup,
        latitude: latitude,
        longitude: longitude,
        locationName: locationName,
      );

      await loadActiveRequests();
      return request;
    } catch (e) {
      _errorMessage = 'Failed to create emergency request';
      debugPrint('Error creating emergency request: $e');
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<void> resolveRequest(String requestId) async {
    try {
      await _emergencyService.updateRequestStatus(requestId, 'Resolved');
      await loadActiveRequests();
    } catch (e) {
      debugPrint('Error resolving request: $e');
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
