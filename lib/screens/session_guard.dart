import 'dart:async';
import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../navigation/app_routes.dart';
import '../services/auth_service.dart';

class SessionGuard extends StatefulWidget {
  const SessionGuard({
    super.key,
    required this.auth,
    required this.profile,
    required this.child,
  });
  final AuthService auth;
  final UserProfile profile;
  final Widget child;

  @override
  State<SessionGuard> createState() => _SessionGuardState();
}

class _SessionGuardState extends State<SessionGuard>
    with WidgetsBindingObserver {
  late final StreamSubscription<void> _changes;
  bool _checking = false;
  bool _paused = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _changes = widget.auth
        .accessChanges(widget.profile)
        .listen((_) => _recheck(), onError: (Object error) => _recheck());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _paused = true;
    }
    if (state == AppLifecycleState.resumed && _paused) _recheck();
  }

  void _recheck() {
    if (!mounted || _checking || ModalRoute.of(context)?.isActive != true) {
      return;
    }
    _checking = true;
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.splash, (_) => false);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _changes.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
