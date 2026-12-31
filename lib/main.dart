import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';

import 'core/app_config.dart';
import 'core/app_theme.dart';
import 'core/firebase_options.dart';
import 'services/dio_service.dart';
import 'services/hive_service.dart';
import 'services/auth_service.dart';
import 'features/auth/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.initialize();
  try {
    await Firebase.initializeApp(
      options: defaultTargetPlatform == TargetPlatform.android
          ? FirebaseOptionsConfig.androidOptions
          : defaultTargetPlatform == TargetPlatform.iOS
              ? FirebaseOptionsConfig.iosOptions
              : FirebaseOptionsConfig.webOptions,
    );
  } catch (_) {
    // Demo mode remains available until FlutterFire configuration is added.
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AirVault',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.industrial,
      home: SplashScreen(authService: AuthService()),
    );
  }
}

class HealthPage extends StatefulWidget {
  const HealthPage({super.key});

  @override
  State<HealthPage> createState() => _HealthPageState();
}

class _HealthPageState extends State<HealthPage> {
  final DioService _dioService = DioService();
  String _status = 'Checking backend...';
  String? _detail;
  bool _isHealthy = false;
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _checkHealth();
  }

  Future<void> _checkHealth() async {
    setState(() {
      _status = 'Checking backend...';
      _detail = null;
      _isHealthy = false;
      _isChecking = true;
    });

    try {
      final response = await _dioService.getHealth();
      if (!mounted) return;

      setState(() {
        _status = 'Healthy (${response.statusCode})';
        _detail = 'Health endpoint responding';
        _isHealthy = true;
        _isChecking = false;
      });
      await HiveService.cache.put('last_health_response', response.data);
    } catch (error) {
      if (!mounted) return;
      final statusCode =
          error is DioException ? error.response?.statusCode : null;
      setState(() {
        _status = 'Backend unavailable';
        _detail = statusCode == null
            ? 'Could not connect to ${AppConfig.apiBaseUrl}'
            : 'Health endpoint returned HTTP $statusCode';
        _isHealthy = false;
        _isChecking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AirVault Services')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        _isChecking
                          ? Icons.sync
                          : _isHealthy
                            ? Icons.check_circle
                            : Icons.warning_amber_rounded,
                        color: _isChecking
                          ? Colors.blueGrey
                          : _isHealthy
                            ? Colors.green.shade700
                            : Colors.orange.shade800,
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _status,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  if (_detail != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _detail!,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    'API: ${AppConfig.apiBaseUrl}/api/v1/health',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _checkHealth,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Check Again'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
