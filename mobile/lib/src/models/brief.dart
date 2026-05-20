class Brief {
  final DateTime date;
  final DateTime generatedAt;
  final String briefText;
  final String verdict;

  const Brief({
    required this.date,
    required this.generatedAt,
    required this.briefText,
    required this.verdict,
  });

  factory Brief.fromJson(Map<String, dynamic> json) {
    return Brief(
      date: DateTime.parse(json['date'] as String),
      generatedAt: DateTime.parse(json['generated_at'] as String),
      briefText: json['brief_text'] as String,
      verdict: json['verdict'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String().substring(0, 10),
      'generated_at': generatedAt.toUtc().toIso8601String(),
      'brief_text': briefText,
      'verdict': verdict,
    };
  }

  String get dateKey => date.toIso8601String().substring(0, 10);
}

