import 'package:dio/dio.dart';

import '../core/app_config.dart';

class DioService {
  DioService() {
    client = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 10),
        headers: {'Accept': 'application/json'},
      ),
    );
  }
  late final Dio client;

  Future<Response<dynamic>> getHealth() {
    return client.get<dynamic>(AppConfig.healthPath);
  }
}
