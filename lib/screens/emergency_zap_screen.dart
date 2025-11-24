import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:bloodsync/providers/auth_provider.dart';
import 'package:bloodsync/providers/emergency_provider.dart';
import 'package:bloodsync/services/location_service.dart';
import 'package:bloodsync/theme.dart';

class EmergencyZapScreen extends StatefulWidget {
  const EmergencyZapScreen({super.key});

  @override
  State<EmergencyZapScreen> createState() => _EmergencyZapScreenState();
}

class _EmergencyZapScreenState extends State<EmergencyZapScreen> {
  final LocationService _locationService = LocationService();
  String? _selectedBloodGroup;
  bool _isLoading = false;

  Future<void> _sendEmergencyRequest() async {
    if (_selectedBloodGroup == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a blood group')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final position = await _locationService.getCurrentLocation();

    if (position == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to get location. Please enable location services.')),
        );
        setState(() => _isLoading = false);
      }
      return;
    }

    final user = context.read<AuthProvider>().currentUser;
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User not logged in')),
        );
        setState(() => _isLoading = false);
      }
      return;
    }

    final request = await context.read<EmergencyProvider>().createEmergencyRequest(
      requesterId: user.id,
      requesterName: user.name,
      requesterPhone: user.phone,
      bloodGroup: _selectedBloodGroup!,
      latitude: position.latitude,
      longitude: position.longitude,
    );

    setState(() => _isLoading = false);

    if (request != null && mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => EmergencySuccessDialog(
          bloodGroup: _selectedBloodGroup!,
          hospitalCount: request.nearestHospitals.length,
          onViewHospitals: () {
            context.pop();
            context.push('/emergency-result/${request.id}');
          },
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to send emergency request')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloodGroups = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Request'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.paddingLg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: AppSpacing.paddingLg,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 48,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Emergency Alert',
                            style: context.textStyles.titleLarge?.bold.withColor(
                              Theme.of(context).colorScheme.error,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'This will notify all users and show nearby hospitals',
                            style: context.textStyles.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Select Required Blood Group',
                style: context.textStyles.titleLarge?.semiBold,
              ),
              const SizedBox(height: AppSpacing.md),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                  childAspectRatio: 1.2,
                ),
                itemCount: bloodGroups.length,
                itemBuilder: (context, index) {
                  final bloodGroup = bloodGroups[index];
                  final isSelected = _selectedBloodGroup == bloodGroup;

                  return InkWell(
                    onTap: () => setState(() => _selectedBloodGroup = bloodGroup),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(
                          color: isSelected
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.bloodtype,
                            color: isSelected
                                ? Colors.white
                                : Theme.of(context).colorScheme.primary,
                            size: 32,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            bloodGroup,
                            style: context.textStyles.titleMedium?.bold.withColor(
                              isSelected
                                  ? Colors.white
                                  : Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xl),
              Container(
                padding: AppSpacing.paddingMd,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.tertiaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Theme.of(context).colorScheme.tertiary,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        'Your location will be used to find nearby hospitals with the required blood group.',
                        style: context.textStyles.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _sendEmergencyRequest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.tertiary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                ),
                icon: _isLoading
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
                    : const Icon(Icons.flash_on, color: Colors.white),
                label: Text(
                  _isLoading ? 'Sending...' : 'Send Emergency Alert',
                  style: context.textStyles.titleMedium?.semiBold.withColor(Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EmergencySuccessDialog extends StatelessWidget {
  final String bloodGroup;
  final int hospitalCount;
  final VoidCallback onViewHospitals;

  const EmergencySuccessDialog({
    super.key,
    required this.bloodGroup,
    required this.hospitalCount,
    required this.onViewHospitals,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: Padding(
        padding: AppSpacing.paddingLg,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.tertiaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle,
                size: 64,
                color: Theme.of(context).colorScheme.tertiary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Alert Sent Successfully!',
              style: context.textStyles.headlineSmall?.bold,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Emergency request for $bloodGroup blood has been sent to all users.',
              style: context.textStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Found $hospitalCount nearby hospitals with $bloodGroup blood.',
              style: context.textStyles.bodyMedium?.semiBold.withColor(
                Theme.of(context).colorScheme.primary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: onViewHospitals,
              child: const Text('View Hospitals'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: () => context.pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }
}
