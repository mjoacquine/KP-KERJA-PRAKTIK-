import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'firebase_options.dart';

// Import Providers
import 'providers/auth_provider.dart';
import 'providers/patient_provider.dart';
import 'providers/soap_provider.dart';
import 'providers/report_provider.dart';

// Import Screens
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/patient_list_screen.dart';
import 'screens/soap_patient_selection_screen.dart';
import 'screens/referral_list_screen.dart';
import 'screens/report_screen.dart';
import 'screens/user_management_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (error, stackTrace) {
    debugPrint('Firebase initialization failed: $error\n$stackTrace');
    runApp(FirebaseStartupErrorApp(error: error));
    return;
  }

  await initializeDateFormatting('id_ID', null);

  runApp(const MyApp());
}

class FirebaseStartupErrorApp extends StatelessWidget {
  final Object error;

  const FirebaseStartupErrorApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Konfigurasi Firebase',
      home: Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Firebase belum berhasil diinisialisasi',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Pastikan lib/firebase_options.dart sudah dibuat untuk '
                    'platform aplikasi ini menggunakan FlutterFire CLI, lalu '
                    'jalankan kembali aplikasi.',
                  ),
                  const SizedBox(height: 16),
                  SelectableText('$error'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => PatientProvider()),
        ChangeNotifierProvider(create: (_) => SoapProvider()),
        ChangeNotifierProvider(create: (_) => ReportProvider()),
      ],
      child: MaterialApp(
        title: 'Sistem Rekam Medis - Fasyankes dr. Irwan',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.teal,
          scaffoldBackgroundColor: const Color(0xFFF8FAFC),
          fontFamily: 'Roboto',
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF0D9488),
            primary: const Color(0xFF0D9488),
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const LoginScreen(),
          '/dashboard-dokter': (context) => const DashboardScreen(),
          '/dashboard-perawat': (context) => const DashboardScreen(),
          '/patients': (context) => const PatientListScreen(),
          '/soap-form': (context) => SoapPatientSelectionScreen(
            onOpenPatients: () => Navigator.pushNamed(context, '/patients'),
          ),
          '/referrals': (context) => const ReferralListScreen(),
          '/reports': (context) {
            final role = context
                .read<AuthProvider>()
                .currentUser
                ?.role
                .toLowerCase();
            return role == 'dokter'
                ? const ReportScreen()
                : const DashboardScreen();
          },
          '/user-management': (context) => const UserManagementScreen(),
        },
      ),
    );
  }
}
