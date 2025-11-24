import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:bloodsync/providers/auth_provider.dart';
import 'package:bloodsync/models/hospital_model.dart';
import 'package:bloodsync/services/hospital_service.dart';
import 'package:bloodsync/services/donation_service.dart';
import 'package:bloodsync/theme.dart';

class HospitalStaffHomeScreen extends StatefulWidget {
  const HospitalStaffHomeScreen({super.key});

  @override
  State<HospitalStaffHomeScreen> createState() => _HospitalStaffHomeScreenState();
}

class _HospitalStaffHomeScreenState extends State<HospitalStaffHomeScreen> with SingleTickerProviderStateMixin {
  final HospitalService _hospitalService = HospitalService();
  final DonationService _donationService = DonationService();
  HospitalModel? _hospital;
  Map<String, int>? _stats;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _loadData();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user?.hospitalId != null) {
      final hospital = await _hospitalService.getHospitalById(user!.hospitalId!);
      final stats = await _donationService.getDonationStats(user.id);
      setState(() {
        _hospital = hospital;
        _stats = stats;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('BloodSync Staff'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push('/alerts'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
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
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.secondary,
                      Theme.of(context).colorScheme.primary,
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
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.local_hospital, color: Colors.white, size: 32),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.name ?? 'Staff Member',
                                style: context.textStyles.headlineSmall?.bold.withColor(Colors.white),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                _hospital?.name ?? 'Hospital',
                                style: context.textStyles.bodyMedium?.withColor(Colors.white.withValues(alpha: 0.9)),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.verified_user, color: Colors.white, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            'Hospital Staff',
                            style: context.textStyles.bodyMedium?.semiBold.withColor(Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              if (_hospital != null) ...[
                Text(
                  'Blood Inventory',
                  style: context.textStyles.titleLarge?.semiBold,
                ),
                const SizedBox(height: AppSpacing.md),
                BloodInventoryGrid(inventory: _hospital!.bloodInventory),
                const SizedBox(height: AppSpacing.lg),
                ElevatedButton.icon(
                  onPressed: () async {
                    await context.push('/inventory/${_hospital!.id}');
                    _loadData();
                  },
                  icon: const Icon(Icons.edit, color: Colors.white),
                  label: const Text('Manage Inventory'),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
              Center(
                child: AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    final scale = 1.0 + (_pulseController.value * 0.1);
                    return Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              Theme.of(context).colorScheme.tertiary,
                              Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.5),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.3),
                              blurRadius: 30,
                              spreadRadius: 10,
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => context.push('/zap'),
                            customBorder: const CircleBorder(),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.flash_on, size: 64, color: Colors.white),
                                const SizedBox(height: 8),
                                Text(
                                  'ZAP',
                                  style: context.textStyles.headlineMedium?.bold.withColor(Colors.white),
                                ),
                                Text(
                                  'Emergency',
                                  style: context.textStyles.bodyMedium?.withColor(Colors.white.withValues(alpha: 0.9)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              StaffActionCard(
                icon: Icons.local_hospital,
                title: 'Donate Blood',
                subtitle: 'Record your donation',
                color: Theme.of(context).colorScheme.primary,
                onTap: () => context.push('/donate'),
              ),
              const SizedBox(height: AppSpacing.md),
              StaffActionCard(
                icon: Icons.history,
                title: 'Donation History',
                subtitle: 'View your donations',
                color: Theme.of(context).colorScheme.secondary,
                onTap: () => context.push('/history'),
              ),
              const SizedBox(height: AppSpacing.md),
              StaffActionCard(
                icon: Icons.search,
                title: 'Find Hospitals',
                subtitle: 'Search by city & blood group',
                color: Theme.of(context).colorScheme.tertiary,
                onTap: () => context.push('/hospitals'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BloodInventoryGrid extends StatelessWidget {
  final Map<String, int> inventory;

  const BloodInventoryGrid({super.key, required this.inventory});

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

        return Container(
          decoration: BoxDecoration(
            color: _getBloodGroupColor(bloodGroup, context).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: _getBloodGroupColor(bloodGroup, context).withValues(alpha: 0.3),
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                bloodGroup,
                style: context.textStyles.titleMedium?.bold.withColor(
                  _getBloodGroupColor(bloodGroup, context),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$units',
                style: context.textStyles.headlineSmall?.bold.withColor(
                  _getBloodGroupColor(bloodGroup, context),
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

class StaffActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const StaffActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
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
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.textStyles.titleMedium?.semiBold),
                    Text(
                      subtitle,
                      style: context.textStyles.bodySmall?.withColor(
                        Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
