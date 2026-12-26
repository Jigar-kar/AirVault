import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../models/health_report.dart';
import '../services/health_service.dart';

class HealthScreen extends StatefulWidget {
  const HealthScreen({
    super.key,
    required this.openConnection,
    required this.logout,
    this.checkHealth,
  });

  final void Function(BuildContext) openConnection;
  final void Function(BuildContext) logout;
  final HealthCheck? checkHealth;

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  HealthService? _service;
  late Future<HealthReport> _result;

  Future<HealthReport> _check() =>
      widget.checkHealth?.call() ?? (_service ??= HealthService()).check();

  @override
  void initState() {
    super.initState();
    _result = _check();
  }

  @override
  void dispose() {
    _service?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Service status'),
      actions: [
        IconButton(
          tooltip: 'Log out',
          onPressed: () => widget.logout(context),
          icon: const Icon(Icons.logout),
        ),
      ],
    ),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: FutureBuilder<HealthReport>(
                  future: _result,
                  builder: (context, snapshot) {
                    final waiting =
                        snapshot.connectionState != ConnectionState.done;
                    final report = snapshot.data;
                    final error = snapshot.error;
                    final code = error is DioException
                        ? error.response?.statusCode
                        : null;
                    final theme = Theme.of(context);
                    return Semantics(
                      liveRegion: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (waiting) ...[
                            const LinearProgressIndicator(),
                            const SizedBox(height: 16),
                            const Text('Checking the server connection...'),
                          ] else if (report != null) ...[
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Icon(
                                Icons.check_circle_outline,
                                color: Color(0xFF206A50),
                                size: 32,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Healthy (${report.statusCode})',
                              style: theme.textTheme.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(report.service),
                          ] else ...[
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Icon(
                                Icons.cloud_off_outlined,
                                color: Color(0xFFAA2929),
                                size: 32,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Server unavailable',
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: theme.colorScheme.error,
                              ),
                            ),
                            Text(
                              error is FormatException
                                  ? 'Unexpected health response'
                                  : code == null
                                  ? 'Could not connect to the service'
                                  : 'Health endpoint returned HTTP $code',
                            ),
                          ],
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: waiting
                                ? null
                                : () => setState(() {
                                    _result = _check();
                                  }),
                            icon: const Icon(Icons.refresh),
                            label: const Text('Check Again'),
                          ),
                          TextButton(
                            onPressed: () => widget.openConnection(context),
                            child: const Text('Connection details'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
