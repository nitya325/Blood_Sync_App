import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bloodsync/models/emergency_request_model.dart';
import 'package:bloodsync/services/emergency_service.dart';
import 'package:bloodsync/services/location_service.dart';
import 'package:bloodsync/theme.dart';

class EmergencyResultScreen extends StatefulWidget {
  final String requestId;

  const EmergencyResultScreen({super.key, required this.requestId});

  @override
  State<EmergencyResultScreen> createState() => _EmergencyResultScreenState();
}

class _EmergencyResultScreenState extends State<EmergencyResultScreen> {
  final EmergencyService _emergencyService = EmergencyService();
  final LocationService _locationService = LocationService();
  EmergencyRequestModel? _request;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRequest();
  }

  Future<void> _loadRequest() async {
    setState(() => _isLoading = true);

    final requests = await _emergencyService.getAllRequests();
    final request = requests.where((r) => r.id == widget.requestId).firstOrNull;

    setState(() {
      _request = request;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Response'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _request == null
          ? const Center(child: Text('Request not found'))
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
                    Theme.of(context).colorScheme.tertiary,
                    Theme.of(context).colorScheme.primary,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.flash_on,
                    size: 64,
                    color: Colors.white,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Emergency Alert Active',
                    style: context.textStyles.headlineMedium?.bold.withColor(Colors.white),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Blood Group: ${_request!.bloodGroup}',
                    style: context.textStyles.titleLarge?.bold.withColor(Colors.white),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Requester: ${_request!.requesterName}',
                      style: context.textStyles.bodyMedium?.withColor(Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'Nearby Hospitals (${_request!.nearestHospitals.length})',
              style: context.textStyles.titleLarge?.semiBold,
            ),
            const SizedBox(height: AppSpacing.md),
            if (_request!.nearestHospitals.isEmpty)
              Center(
                child: Padding(
                  padding: AppSpacing.paddingXl,
                  child: Column(
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'No hospitals found with ${_request!.bloodGroup} blood',
                        style: context.textStyles.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else
              ...List.generate(_request!.nearestHospitals.length, (index) {
                final hospital = _request!.nearestHospitals[index];
                final distance = _locationService.calculateDistance(
                  _request!.latitude,
                  _request!.longitude,
                  hospital.latitude,
                  hospital.longitude,
                );

                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Card(
                    child: InkWell(
                      onTap: () => context.push('/hospital/${hospital.id}'),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      child: Padding(
                        padding: AppSpacing.paddingMd,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.primaryContainer,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${index + 1}',
                                      style: context.textStyles.titleLarge?.bold.withColor(
                                        Theme.of(context).colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        hospital.name,
                                        style: context.textStyles.titleMedium?.semiBold,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        hospital.city,
                                        style: context.textStyles.bodySmall?.withColor(
                                          Theme.of(context).colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.secondaryContainer,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    _locationService.formatDistance(distance),
                                    style: context.textStyles.bodyMedium?.semiBold.withColor(
                                      Theme.of(context).colorScheme.secondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on,
                                  size: 16,
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    hospital.address,
                                    style: context.textStyles.bodySmall,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              children: [
                                Icon(
                                  Icons.bloodtype,
                                  size: 16,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${_request!.bloodGroup}: ${hospital.bloodInventory[_request!.bloodGroup] ?? 0} units',
                                  style: context.textStyles.bodyMedium?.semiBold.withColor(
                                    Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                                const Spacer(),
                                Icon(
                                  Icons.phone,
                                  size: 16,
                                  color: Theme.of(context).colorScheme.tertiary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  hospital.phone,
                                  style: context.textStyles.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
