import 'package:flutter/material.dart';
import 'package:bloodsync/models/hospital_model.dart';
import 'package:bloodsync/services/hospital_service.dart';
import 'package:bloodsync/services/location_service.dart';
import 'package:bloodsync/theme.dart';

class HospitalDetailScreen extends StatefulWidget {
  final String hospitalId;

  const HospitalDetailScreen({super.key, required this.hospitalId});

  @override
  State<HospitalDetailScreen> createState() => _HospitalDetailScreenState();
}

class _HospitalDetailScreenState extends State<HospitalDetailScreen> {
  final HospitalService _hospitalService = HospitalService();
  final LocationService _locationService = LocationService();
  HospitalModel? _hospital;
  double? _distance;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHospital();
  }

  Future<void> _loadHospital() async {
    setState(() => _isLoading = true);

    final hospital = await _hospitalService.getHospitalById(widget.hospitalId);
    final position = await _locationService.getCurrentLocation();

    double? distance;
    if (hospital != null && position != null) {
      distance = _locationService.calculateDistance(
        position.latitude,
        position.longitude,
        hospital.latitude,
        hospital.longitude,
      );
    }

    setState(() {
      _hospital = hospital;
      _distance = distance;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hospital Details'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _hospital == null
          ? const Center(child: Text('Hospital not found'))
          : SingleChildScrollView(
        padding: AppSpacing.paddingLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: AppSpacing.paddingLg,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.secondary,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.local_hospital,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          _hospital!.name,
                          style: context.textStyles.headlineSmall?.bold.withColor(Colors.white),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (_distance != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.location_on, color: Colors.white, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            '${_locationService.formatDistance(_distance!)} away',
                            style: context.textStyles.bodyMedium?.semiBold.withColor(Colors.white),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            InfoCard(
              icon: Icons.location_on,
              title: 'Address',
              content: _hospital!.address,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.md),
            InfoCard(
              icon: Icons.location_city,
              title: 'City',
              content: _hospital!.city,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(height: AppSpacing.md),
            InfoCard(
              icon: Icons.phone,
              title: 'Phone',
              content: _hospital!.phone,
              color: Theme.of(context).colorScheme.tertiary,
            ),
            const SizedBox(height: AppSpacing.md),
            InfoCard(
              icon: Icons.email,
              title: 'Email',
              content: _hospital!.email,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'Blood Inventory',
              style: context.textStyles.titleLarge?.semiBold,
            ),
            const SizedBox(height: AppSpacing.md),
            BloodInventoryDisplay(inventory: _hospital!.bloodInventory),
          ],
        ),
      ),
    );
  }
}

class InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;
  final Color color;

  const InfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.content,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: AppSpacing.paddingMd,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: context.textStyles.bodySmall?.withColor(
                      Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    content,
                    style: context.textStyles.bodyLarge,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BloodInventoryDisplay extends StatelessWidget {
  final Map<String, int> inventory;

  const BloodInventoryDisplay({super.key, required this.inventory});

  @override
  Widget build(BuildContext context) {
    final bloodGroups = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: AppSpacing.sm,
        mainAxisSpacing: AppSpacing.sm,
        childAspectRatio: 1,
      ),
      itemCount: bloodGroups.length,
      itemBuilder: (context, index) {
        final bloodGroup = bloodGroups[index];
        final units = inventory[bloodGroup] ?? 0;
        final isAvailable = units > 0;

        return Container(
          decoration: BoxDecoration(
            color: isAvailable
                ? _getBloodGroupColor(bloodGroup, context).withValues(alpha: 0.1)
                : Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: isAvailable
                  ? _getBloodGroupColor(bloodGroup, context).withValues(alpha: 0.3)
                  : Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                bloodGroup,
                style: context.textStyles.titleMedium?.bold.withColor(
                  isAvailable
                      ? _getBloodGroupColor(bloodGroup, context)
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$units',
                style: context.textStyles.headlineSmall?.bold.withColor(
                  isAvailable
                      ? _getBloodGroupColor(bloodGroup, context)
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                'units',
                style: context.textStyles.bodySmall?.withColor(
                  Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getBloodGroupColor(String bloodGroup, BuildContext context) {
    if (bloodGroup.contains('O')) return Theme.of(context).colorScheme.primary;
    if (bloodGroup.contains('A')) return Theme.of(context).colorScheme.secondary;
    if (bloodGroup.contains('B')) return Theme.of(context).colorScheme.tertiary;
    return Theme.of(context).colorScheme.primary;
  }
}
