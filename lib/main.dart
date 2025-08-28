import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import 'screens/common/splash_screen.dart';
import 'screens/common/pre_login_dashboard.dart'; // import pre-login dashboard
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://bwtltuhdjrftyrqwlaxd.supabase.co',
    anonKey:
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJ3dGx0dWhkanJmdHlycXdsYXhkIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTYyNzk0NzUsImV4cCI6MjA3MTg1NTQ3NX0.c1LJ9AtweMxKBM3wik866A6NT6v8kS0tB7F4ty7SviA',
  );

  runApp(const CampusConnectApp());
}

class CampusConnectApp extends StatelessWidget {
  const CampusConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final authService = AuthService();
        Future.microtask(() => authService.initialize());
        return authService;
      },
      child: MaterialApp(
        title: 'Campus Connect',
        theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
        debugShowCheckedModeBanner: false,
        home: const SplashScreen(),
        routes: {
          '/prelogin': (context) => const PreLoginDashboard(),
        },
      ),
    );
  }
}
