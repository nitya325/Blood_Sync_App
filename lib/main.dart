import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:bloodsync/theme.dart';
import 'package:bloodsync/providers/auth_provider.dart';
import 'package:bloodsync/providers/emergency_provider.dart';
import 'package:bloodsync/screens/login_screen.dart';
import 'package:bloodsync/screens/donor_home_screen.dart';
import 'package:bloodsync/screens/hospital_staff_home_screen.dart';
import 'package:bloodsync/screens/emergency_zap_screen.dart';
import 'package:bloodsync/screens/hospital_list_screen.dart';
import 'package:bloodsync/screens/hospital_detail_screen.dart';
import 'package:bloodsync/screens/donation_history_screen.dart';
import 'package:bloodsync/screens/donate_blood_screen.dart';
import 'package:bloodsync/screens/inventory_management_screen.dart';
import 'package:bloodsync/screens/emergency_alerts_screen.dart';
import 'package:bloodsync/screens/emergency_result_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => EmergencyProvider()),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          return MaterialApp.router(
            title: 'BloodSync',
            debugShowCheckedModeBanner: false,
            theme: lightTheme,
            darkTheme: darkTheme,
            themeMode: ThemeMode.system,
            routerConfig: _createRouter(authProvider),
          );
        },
      ),
    );
  }

  GoRouter _createRouter(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: authProvider.isLoggedIn ? '/home' : '/login',
      redirect: (context, state) {
        final isLoggedIn = authProvider.isLoggedIn;
        final isLoginRoute = state.matchedLocation == '/login';

        if (!isLoggedIn && !isLoginRoute) {
          return '/login';
        }
        if (isLoggedIn && isLoginRoute) {
          return '/home';
        }
        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          name: 'login',
          pageBuilder: (context, state) => NoTransitionPage(
            child: const LoginScreen(),
          ),
        ),
        GoRoute(
          path: '/home',
          name: 'home',
          pageBuilder: (context, state) {
            final isStaff = authProvider.isHospitalStaff;
            return NoTransitionPage(
              child: isStaff ? const HospitalStaffHomeScreen() : const DonorHomeScreen(),
            );
          },
        ),
        GoRoute(
          path: '/zap',
          name: 'zap',
          pageBuilder: (context, state) => const MaterialPage(
            child: EmergencyZapScreen(),
          ),
        ),
        GoRoute(
          path: '/hospitals',
          name: 'hospitals',
          pageBuilder: (context, state) => const MaterialPage(
            child: HospitalListScreen(),
          ),
        ),
        GoRoute(
          path: '/hospital/:id',
          name: 'hospital-detail',
          pageBuilder: (context, state) {
            final id = state.pathParameters['id']!;
            return MaterialPage(
              child: HospitalDetailScreen(hospitalId: id),
            );
          },
        ),
        GoRoute(
          path: '/history',
          name: 'history',
          pageBuilder: (context, state) => const MaterialPage(
            child: DonationHistoryScreen(),
          ),
        ),
        GoRoute(
          path: '/donate',
          name: 'donate',
          pageBuilder: (context, state) => const MaterialPage(
            child: DonateBloodScreen(),
          ),
        ),
        GoRoute(
          path: '/inventory/:id',
          name: 'inventory',
          pageBuilder: (context, state) {
            final id = state.pathParameters['id']!;
            return MaterialPage(
              child: InventoryManagementScreen(hospitalId: id),
            );
          },
        ),
        GoRoute(
          path: '/alerts',
          name: 'alerts',
          pageBuilder: (context, state) => const MaterialPage(
            child: EmergencyAlertsScreen(),
          ),
        ),
        GoRoute(
          path: '/emergency-result/:id',
          name: 'emergency-result',
          pageBuilder: (context, state) {
            final id = state.pathParameters['id']!;
            return MaterialPage(
              child: EmergencyResultScreen(requestId: id),
            );
          },
        ),
      ],
    );
  }
}
