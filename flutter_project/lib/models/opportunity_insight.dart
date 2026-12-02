class OpportunityInsight {
  const OpportunityInsight({
    required this.id,
    required this.key,
    required this.vertical,
    required this.category,
    required this.region,
    required this.score,
    required this.payload,
    required this.createdAt,
    this.postId,
  });

  final String id;
  final String key;
  final String vertical;
  final String category;
  final String region;
  final double score;
  final Map<String, dynamic> payload;
  final String? postId;
  final DateTime createdAt;

  factory OpportunityInsight.fromJson(Map<String, dynamic> json) {
    final rawPayload = json['payload'];
    if (rawPayload is! Map<String, dynamic>) {
      throw const FormatException('Opportunity insight payload is invalid.');
    }
    return OpportunityInsight(
      id: json['id'] as String,
      key: json['key'] as String,
      vertical: json['vertical'] as String,
      category: json['category'] as String,
      region: json['region'] as String,
      score: (json['score'] as num).toDouble(),
      payload: rawPayload,
      postId: json['postId'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
