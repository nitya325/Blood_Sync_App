import 'package:bloodsync/models/donation_model.dart';
import 'package:bloodsync/services/storage_service.dart';
import 'package:flutter/foundation.dart';

class DonationService {
  final StorageService _storage = StorageService();

  Future<void> initializeSampleData() async {
    final existing = await getAllDonations();
    if (existing.isNotEmpty) return;

    final sampleDonations = _getSampleDonations();
    await _storage.saveList(
      _storage.donationsKey,
      sampleDonations.map((d) => d.toJson()).toList(),
    );
  }

  List<DonationModel> _getSampleDonations() {
    final now = DateTime.now();
    return [
      DonationModel(
        id: 'd1',
        donorId: 'u1',
        donorName: 'John Doe',
        hospitalId: 'h1',
        hospitalName: 'City General Hospital',
        bloodGroup: 'O+',
        units: 1,
        donationDate: now.subtract(const Duration(days: 45)),
        status: 'Completed',
        createdAt: now.subtract(const Duration(days: 45)),
        updatedAt: now.subtract(const Duration(days: 45)),
      ),
      DonationModel(
        id: 'd2',
        donorId: 'u2',
        donorName: 'Sarah Wilson',
        hospitalId: 'h2',
        hospitalName: 'St. Mary Medical Center',
        bloodGroup: 'A+',
        units: 1,
        donationDate: now.subtract(const Duration(days: 30)),
        status: 'Completed',
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: now.subtract(const Duration(days: 30)),
      ),
      DonationModel(
        id: 'd3',
        donorId: 'u1',
        donorName: 'John Doe',
        hospitalId: 'h3',
        hospitalName: 'Metro Community Hospital',
        bloodGroup: 'O+',
        units: 1,
        donationDate: now.subtract(const Duration(days: 120)),
        status: 'Completed',
        createdAt: now.subtract(const Duration(days: 120)),
        updatedAt: now.subtract(const Duration(days: 120)),
      ),
      DonationModel(
        id: 'd4',
        donorId: 'u5',
        donorName: 'Mike Brown',
        hospitalId: 'h1',
        hospitalName: 'City General Hospital',
        bloodGroup: 'O-',
        units: 1,
        donationDate: now.subtract(const Duration(days: 15)),
        status: 'Completed',
        createdAt: now.subtract(const Duration(days: 15)),
        updatedAt: now.subtract(const Duration(days: 15)),
      ),
    ];
  }

  Future<List<DonationModel>> getAllDonations() async {
    try {
      final jsonList = await _storage.getList(_storage.donationsKey);
      return jsonList.map((json) => DonationModel.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error loading donations: $e');
      return [];
    }
  }

  Future<List<DonationModel>> getDonationsByUserId(String userId) async {
    final donations = await getAllDonations();
    final userDonations = donations.where((d) => d.donorId == userId).toList();
    userDonations.sort((a, b) => b.donationDate.compareTo(a.donationDate));
    return userDonations;
  }

  Future<List<DonationModel>> getDonationsByHospitalId(String hospitalId) async {
    final donations = await getAllDonations();
    return donations.where((d) => d.hospitalId == hospitalId).toList();
  }

  Future<void> addDonation(DonationModel donation) async {
    try {
      final donations = await getAllDonations();
      donations.add(donation);
      await _storage.saveList(
        _storage.donationsKey,
        donations.map((d) => d.toJson()).toList(),
      );
    } catch (e) {
      debugPrint('Error adding donation: $e');
    }
  }

  Future<Map<String, int>> getDonationStats(String userId) async {
    final donations = await getDonationsByUserId(userId);
    final totalDonations = donations.length;
    final totalUnits = donations.fold<int>(0, (sum, d) => sum + d.units);
    final lastDonation = donations.isNotEmpty ? donations.first.donationDate : null;
    final daysSinceLastDonation = lastDonation != null
        ? DateTime.now().difference(lastDonation).inDays
        : 0;

    return {
      'totalDonations': totalDonations,
      'totalUnits': totalUnits,
      'daysSinceLastDonation': daysSinceLastDonation,
    };
  }
}
