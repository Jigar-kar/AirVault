import '../core/airvault_brand.dart';
import '../core/app_theme.dart';
import 'package:flutter/material.dart';
import '../navigation/app_routes.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.auth, required this.home});
  final AuthService auth;
  final Widget Function(UserProfile) home;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String? _networkError;

  Future<void> _switchAccount() async {
    setState(() => _networkError = null);
    try {
      await widget.auth.logout();
      if (mounted) Navigator.pushReplacementNamed(context, AppRoutes.login);
    } catch (_) {
      if (mounted) {
        setState(() => _networkError = 'Could not sign out. Please try again.');
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    if (_networkError != null) setState(() => _networkError = null);
    final delay = Future<void>.delayed(const Duration(milliseconds: 800));
    UserProfile? profile;
    String? message;
    try {
      profile = await widget.auth.restoreSession();
    } on AuthFailure catch (e) {
      if (e.retryable) {
        if (mounted) setState(() => _networkError = e.message);
        return;
      }
      message = e.message;
    } catch (_) {
      message = 'Could not verify your session. Please sign in again.';
    }
    await delay;
    if (!mounted) return;
    final user = profile;
    if (user != null) {
      final home = widget.home;
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => home(user)));
    } else {
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.login,
        arguments: message,
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppTheme.steel,
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: _networkError != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.wifi_off,
                            color: Colors.white,
                            size: 40,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _networkError!,
                            style: const TextStyle(color: Colors.white),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppTheme.indigo,
                            ),
                            onPressed: _start,
                            child: const Text('Retry'),
                          ),
                          TextButton(
                            onPressed: _switchAccount,
                            child: const Text(
                              'Use another account',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Wordmark(inverse: true),
                        SizedBox(height: 12),
                        Text(
                          'Precision HVAC Spares',
                          style: TextStyle(color: Colors.white70),
                        ),
                        SizedBox(height: 24),
                        CircularProgressIndicator(
                          color: AppTheme.signal,
                          semanticsLabel: 'Checking session',
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    ),
  );
}
