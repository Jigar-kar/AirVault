import 'package:flutter/foundation.dart';

import '../models/health_report.dart';
import 'dio_service.dart';
import 'hive_service.dart';

typedef HealthCheck = Future<HealthReport> Function();

class HealthService {
  final _api = DioService();

  Future<HealthReport> check() async {
    final response = await _api.getHealth();
    final report = HealthReport.fromResponse(
      response.statusCode,
      response.data,
    );
    try {
      await HiveService.cache.put('last_health_response', response.data);
    } catch (error) {
      debugPrint('Unable to cache health response: $error');
    }
    return report;
  }

  void dispose() => _api.client.close(force: true);
}
