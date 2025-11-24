import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bloodsync/models/hospital_model.dart';
import 'package:bloodsync/services/hospital_service.dart';
import 'package:bloodsync/services/location_service.dart';
import 'package:bloodsync/theme.dart';

class HospitalListScreen extends StatefulWidget {
  const HospitalListScreen({super.key});

  @override
  State<HospitalListScreen> createState() => _HospitalListScreenState();
}

class _HospitalListScreenState extends State<HospitalListScreen> {
  final HospitalService _hospitalService = HospitalService();
  final LocationService _locationService = LocationService();

  List<HospitalModel> _hospitals = [];
  List<HospitalModel> _filteredHospitals = [];
  String? _selectedCity;
  String? _selectedBloodGroup;
  double? _userLat;
  double? _userLon;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final position = await _locationService.getCurrentLocation();
    _userLat = position?.latitude;
    _userLon = position?.longitude;

    _hospitals = await _hospitalService.getAllHospitals();
    _filteredHospitals = _hospitals;

    setState(() => _isLoading = false);
  }

  void _applyFilters() {
    setState(() {
      _filteredHospitals = _hospitals.where((hospital) {
        final cityMatch = _selectedCity == null || hospital.city == _selectedCity;
        final bloodMatch = _selectedBloodGroup == null ||
            (hospital.bloodInventory[_selectedBloodGroup] ?? 0) > 0;
        return cityMatch && bloodMatch;
      }).toList();

      if (_userLat != null && _userLon != null) {
        _filteredHospitals.sort((a, b) {
          final distA = _locationService.calculateDistance(_userLat!, _userLon!, a.latitude, a.longitude);
          final distB = _locationService.calculateDistance(_userLat!, _userLon!, b.latitude, b.longitude);
          return distA.compareTo(distB);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cities = _hospitalService.getCities();
    final bloodGroups = _hospitalService.getBloodGroups();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Hospitals'),
      ),
      body: Column(
        children: [
          Container(
            padding: AppSpacing.paddingMd,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border(
                bottom: BorderSide(
                  color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
                ),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedCity,
                        decoration: const InputDecoration(
                          labelText: 'City',
                          prefixIcon: Icon(Icons.location_city),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        items: [
                          const DropdownMenuItem(value: null, child: Text('All Cities')),
                          ...cities.map((city) => DropdownMenuItem(value: city, child: Text(city))),
                        ],
                        onChanged: (value) {
                          setState(() => _selectedCity = value);
                          _applyFilters();
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedBloodGroup,
                        decoration: const InputDecoration(
                          labelText: 'Blood Group',
                          prefixIcon: Icon(Icons.bloodtype),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        items: [
                          const DropdownMenuItem(value: null, child: Text('All Groups')),
                          ...bloodGroups.map((bg) => DropdownMenuItem(value: bg, child: Text(bg))),
                        ],
                        onChanged: (value) {
                          setState(() => _selectedBloodGroup = value);
                          _applyFilters();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredHospitals.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search_off,
                    size: 64,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'No hospitals found',
                    style: context.textStyles.titleMedium,
                  ),
                ],
              ),
            )
                : ListView.separated(
              padding: AppSpacing.paddingMd,
              itemCount: _filteredHospitals.length,
              separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                final hospital = _filteredHospitals[index];
                final distance = _userLat != null && _userLon != null
                    ? _locationService.calculateDistance(
                    _userLat!, _userLon!, hospital.latitude, hospital.longitude)
                    : null;

                return HospitalCard(
                  hospital: hospital,
                  distance: distance,
                  onTap: () => context.push('/hospital/${hospital.id}'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class HospitalCard extends StatelessWidget {
  final HospitalModel hospital;
  final double? distance;
  final VoidCallback onTap;

  const HospitalCard({
    super.key,
    required this.hospital,
    this.distance,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: AppSpacing.paddingMd,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.local_hospital,
                      color: Theme.of(context).colorScheme.primary,
                      size: 28,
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
                  if (distance != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        LocationService().formatDistance(distance!),
                        style: context.textStyles.bodySmall?.semiBold.withColor(
                          Theme.of(context).colorScheme.secondary,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Icon(Icons.location_on, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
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
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: hospital.bloodInventory.entries
                    .where((e) => e.value > 0)
                    .map((e) => BloodGroupChip(
                  bloodGroup: e.key,
                  units: e.value,
                ))
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BloodGroupChip extends StatelessWidget {
  final String bloodGroup;
  final int units;

  const BloodGroupChip({
    super.key,
    required this.bloodGroup,
    required this.units,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$bloodGroup: $units',
        style: context.textStyles.bodySmall?.semiBold.withColor(
          Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
