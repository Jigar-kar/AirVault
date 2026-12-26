class HealthReport {
  const HealthReport(this.statusCode, this.service);

  final int statusCode;
  final String service;

  factory HealthReport.fromResponse(int? code, Object? data) {
    if (code == null ||
        code < 200 ||
        code >= 300 ||
        data is! Map ||
        data['status'] != 'ok') {
      throw const FormatException('Unexpected health response');
    }
    final service = data['service'];
    return HealthReport(code, service is String ? service : 'AirVault API');
  }
}
