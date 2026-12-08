class BusinessProfile {
  final String id;
  final String name;
  final String currencyCode;
  final String timeZone;
  const BusinessProfile({
    required this.id,
    required this.name,
    required this.currencyCode,
    required this.timeZone,
  });
}

class AiResult {
  final String summary;
  final List<String> findings;
  final List<String> recommendations;
  final DateTime generatedAt;
  const AiResult({
    required this.summary,
    required this.findings,
    required this.recommendations,
    required this.generatedAt,
  });
}
