import 'package:flutter/material.dart';

import '../screens/account_screen.dart';
import '../screens/connection_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/health_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/session_guard.dart';
import '../services/auth_service.dart';
import '../services/health_service.dart';

class AppRoutes {
  AppRoutes._();
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const forgot = '/forgot-password';
  static const logout = '/logout';
  static const connection = '/connection';

  static Map<String, WidgetBuilder> routes(
    AuthService auth,
    HealthCheck? checkHealth,
  ) => {
    splash: (_) => SplashScreen(
      auth: auth,
      home: (user) => SessionGuard(
        auth: auth,
        profile: user,
        child: DashboardScreen(
          user: user,
          services: () => HealthScreen(
            checkHealth: checkHealth,
            openConnection: (context) =>
                Navigator.pushNamed(context, connection),
            logout: (context) => Navigator.pushNamed(context, logout),
          ),
        ),
      ),
    ),
    login: (_) => AccountScreen(auth: auth, mode: AccountMode.login),
    register: (_) => AccountScreen(auth: auth, mode: AccountMode.register),
    forgot: (_) => AccountScreen(auth: auth, mode: AccountMode.forgot),
    logout: (_) => AccountScreen(auth: auth, mode: AccountMode.logout),
    connection: (_) => const ConnectionScreen(),
  };
}
