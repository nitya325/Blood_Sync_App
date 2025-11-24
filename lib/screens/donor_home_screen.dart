import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:bloodsync/providers/auth_provider.dart';
import 'package:bloodsync/services/donation_service.dart';
import 'package:bloodsync/theme.dart';

class DonorHomeScreen extends StatefulWidget {
  const DonorHomeScreen({super.key});

  @override
  State<DonorHomeScreen> createState() => _DonorHomeScreenState();
}

class _DonorHomeScreenState extends State<DonorHomeScreen> with SingleTickerProviderStateMixin {
  final DonationService _donationService = DonationService();
  Map<String, int>? _stats;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _loadStats();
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

  Future<void> _loadStats() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) {
      final stats = await _donationService.getDonationStats(user.id);
      setState(() => _stats = stats);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('BloodSync'),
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
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.person, color: Colors.white, size: 32),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome back,',
                                style: context.textStyles.bodyMedium?.withColor(Colors.white.withValues(alpha: 0.9)),
                              ),
                              Text(
                                user?.name ?? 'User',
                                style: context.textStyles.headlineSmall?.bold.withColor(Colors.white),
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
                          const Icon(Icons.bloodtype, color: Colors.white, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            'Blood Group: ${user?.bloodGroup ?? 'N/A'}',
                            style: context.textStyles.bodyMedium?.semiBold.withColor(Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              if (_stats != null) ...[
                Row(
                  children: [
                    Expanded(child: StatCard(
                      icon: Icons.favorite,
                      label: 'Donations',
                      value: '${_stats!['totalDonations']}',
                      color: Theme.of(context).colorScheme.primary,
                    )),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: StatCard(
                      icon: Icons.water_drop,
                      label: 'Units',
                      value: '${_stats!['totalUnits']}',
                      color: Theme.of(context).colorScheme.secondary,
                    )),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                StatCard(
                  icon: Icons.calendar_today,
                  label: 'Days Since Last Donation',
                  value: _stats!['totalDonations'] == 0
                      ? 'No donations yet'
                      : '${_stats!['daysSinceLastDonation']} days',
                  color: Theme.of(context).colorScheme.tertiary,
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
              ActionCard(
                icon: Icons.local_hospital,
                title: 'Donate Blood',
                subtitle: 'Find nearby hospitals',
                color: Theme.of(context).colorScheme.primary,
                onTap: () => context.push('/donate'),
              ),
              const SizedBox(height: AppSpacing.md),
              ActionCard(
                icon: Icons.history,
                title: 'Donation History',
                subtitle: 'View your past donations',
                color: Theme.of(context).colorScheme.secondary,
                onTap: () => context.push('/history'),
              ),
              const SizedBox(height: AppSpacing.md),
              ActionCard(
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

class StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: AppSpacing.sm),
          Text(
            value,
            style: context.textStyles.titleLarge?.bold,
            textAlign: TextAlign.center,
          ),
          Text(
            label,
            style: context.textStyles.bodySmall?.withColor(
              Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const ActionCard({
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
