import 'package:flutter/material.dart';
import 'core/firebase_setup.dart';

import 'core/app_theme.dart';
import 'services/auth_service.dart';
import 'navigation/app_routes.dart';
import 'services/health_service.dart';
import 'services/hive_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.initialize();
  await initializeFirebase();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.checkHealth, this.auth});

  final HealthCheck? checkHealth;
  final AuthService? auth;
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final auth = widget.auth ?? AuthService();

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'AirVault',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.industrial,
    initialRoute: AppRoutes.splash,
    routes: AppRoutes.routes(auth, widget.checkHealth),
  );
}
