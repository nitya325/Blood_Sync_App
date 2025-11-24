import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:bloodsync/providers/auth_provider.dart';
import 'package:bloodsync/models/hospital_model.dart';
import 'package:bloodsync/models/donation_model.dart';
import 'package:bloodsync/services/hospital_service.dart';
import 'package:bloodsync/services/donation_service.dart';
import 'package:bloodsync/services/location_service.dart';
import 'package:bloodsync/theme.dart';

class DonateBloodScreen extends StatefulWidget {
  const DonateBloodScreen({super.key});

  @override
  State<DonateBloodScreen> createState() => _DonateBloodScreenState();
}

class _DonateBloodScreenState extends State<DonateBloodScreen> {
  final HospitalService _hospitalService = HospitalService();
  final DonationService _donationService = DonationService();
  final LocationService _locationService = LocationService();

  List<HospitalModel> _hospitals = [];
  HospitalModel? _selectedHospital;
  int _units = 1;
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadHospitals();
  }

  Future<void> _loadHospitals() async {
    setState(() => _isLoading = true);

    final hospitals = await _hospitalService.getAllHospitals();
    final position = await _locationService.getCurrentLocation();

    if (position != null) {
      hospitals.sort((a, b) {
        final distA = _locationService.calculateDistance(
            position.latitude, position.longitude, a.latitude, a.longitude);
        final distB = _locationService.calculateDistance(
            position.latitude, position.longitude, b.latitude, b.longitude);
        return distA.compareTo(distB);
      });
    }

    setState(() {
      _hospitals = hospitals;
      _isLoading = false;
    });
  }

  Future<void> _submitDonation() async {
    if (_selectedHospital == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a hospital')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    final donation = DonationModel(
      id: 'd_${DateTime.now().millisecondsSinceEpoch}',
      donorId: user.id,
      donorName: user.name,
      hospitalId: _selectedHospital!.id,
      hospitalName: _selectedHospital!.name,
      bloodGroup: user.bloodGroup,
      units: _units,
      donationDate: DateTime.now(),
      status: 'Completed',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _donationService.addDonation(donation);

    setState(() => _isSubmitting = false);

    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
          child: Padding(
            padding: AppSpacing.paddingLg,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.favorite,
                    size: 64,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Thank You!',
                  style: context.textStyles.headlineSmall?.bold,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Your donation has been recorded. You\'ve helped save lives!',
                  style: context.textStyles.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),
                ElevatedButton(
                  onPressed: () {
                    context.pop();
                    context.pop();
                  },
                  child: const Text('Done'),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Donate Blood'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: AppSpacing.paddingLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: AppSpacing.paddingMd,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.bloodtype,
                    color: Theme.of(context).colorScheme.primary,
                    size: 32,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Text(
                    'Your Blood Group: ${user?.bloodGroup ?? 'N/A'}',
                    style: context.textStyles.titleMedium?.semiBold,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'Select Hospital',
              style: context.textStyles.titleLarge?.semiBold,
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<HospitalModel>(
              initialValue: _selectedHospital,
              decoration: const InputDecoration(
                labelText: 'Hospital',
                prefixIcon: Icon(Icons.local_hospital),
              ),
              items: _hospitals.map((hospital) {
                return DropdownMenuItem(
                  value: hospital,
                  child: Text(
                    hospital.name,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (value) => setState(() => _selectedHospital = value),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'Number of Units',
              style: context.textStyles.titleLarge?.semiBold,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: _units > 1 ? () => setState(() => _units--) : null,
                  icon: const Icon(Icons.remove_circle_outline),
                  iconSize: 48,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.xl),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Text(
                    '$_units',
                    style: context.textStyles.displayMedium?.bold.withColor(
                      Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xl),
                IconButton(
                  onPressed: _units < 5 ? () => setState(() => _units++) : null,
                  icon: const Icon(Icons.add_circle_outline),
                  iconSize: 48,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton.icon(
              onPressed: _isSubmitting ? null : _submitDonation,
              icon: _isSubmitting
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
                  : const Icon(Icons.favorite, color: Colors.white),
              label: Text(
                _isSubmitting ? 'Recording...' : 'Record Donation',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
