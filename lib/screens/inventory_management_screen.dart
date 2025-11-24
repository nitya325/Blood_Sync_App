import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bloodsync/models/hospital_model.dart';
import 'package:bloodsync/services/hospital_service.dart';
import 'package:bloodsync/theme.dart';

class InventoryManagementScreen extends StatefulWidget {
  final String hospitalId;

  const InventoryManagementScreen({super.key, required this.hospitalId});

  @override
  State<InventoryManagementScreen> createState() => _InventoryManagementScreenState();
}

class _InventoryManagementScreenState extends State<InventoryManagementScreen> {
  final HospitalService _hospitalService = HospitalService();
  HospitalModel? _hospital;
  Map<String, int> _inventory = {};
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadHospital();
  }

  Future<void> _loadHospital() async {
    setState(() => _isLoading = true);

    final hospital = await _hospitalService.getHospitalById(widget.hospitalId);
    if (hospital != null) {
      setState(() {
        _hospital = hospital;
        _inventory = Map.from(hospital.bloodInventory);
        _isLoading = false;
      });
    }
  }

  Future<void> _saveInventory() async {
    setState(() => _isSaving = true);

    await _hospitalService.updateHospitalInventory(widget.hospitalId, _inventory);

    setState(() => _isSaving = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Inventory updated successfully')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloodGroups = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Inventory'),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _saveInventory,
            child: Text(
              'Save',
              style: TextStyle(
                color: _isSaving ? Theme.of(context).colorScheme.onSurfaceVariant : Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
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
                color: Theme.of(context).colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.local_hospital,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _hospital?.name ?? '',
                          style: context.textStyles.titleMedium?.semiBold,
                        ),
                        Text(
                          'Update blood inventory',
                          style: context.textStyles.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            ...bloodGroups.map((bloodGroup) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: BloodGroupEditor(
                  bloodGroup: bloodGroup,
                  units: _inventory[bloodGroup] ?? 0,
                  onChanged: (value) {
                    setState(() => _inventory[bloodGroup] = value);
                  },
                ),
              );
            }),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton.icon(
              onPressed: _isSaving ? null : _saveInventory,
              icon: _isSaving
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
                  : const Icon(Icons.save, color: Colors.white),
              label: Text(
                _isSaving ? 'Saving...' : 'Save Changes',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BloodGroupEditor extends StatelessWidget {
  final String bloodGroup;
  final int units;
  final ValueChanged<int> onChanged;

  const BloodGroupEditor({
    super.key,
    required this.bloodGroup,
    required this.units,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: AppSpacing.paddingMd,
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: _getBloodGroupColor(bloodGroup, context).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bloodtype,
                    color: _getBloodGroupColor(bloodGroup, context),
                    size: 24,
                  ),
                  Text(
                    bloodGroup,
                    style: context.textStyles.bodyMedium?.bold.withColor(
                      _getBloodGroupColor(bloodGroup, context),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Available Units',
                    style: context.textStyles.bodySmall?.withColor(
                      Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: units > 0 ? () => onChanged(units - 1) : null,
                        icon: const Icon(Icons.remove_circle_outline),
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      Container(
                        width: 60,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            '$units',
                            style: context.textStyles.titleLarge?.bold.withColor(
                              Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: units < 999 ? () => onChanged(units + 1) : null,
                        icon: const Icon(Icons.add_circle_outline),
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getBloodGroupColor(String bloodGroup, BuildContext context) {
    if (bloodGroup.contains('O')) return Theme.of(context).colorScheme.primary;
    if (bloodGroup.contains('A')) return Theme.of(context).colorScheme.secondary;
    if (bloodGroup.contains('B')) return Theme.of(context).colorScheme.tertiary;
    return Theme.of(context).colorScheme.primary;
  }
}
