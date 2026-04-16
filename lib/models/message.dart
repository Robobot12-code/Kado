class HelpMessage {
  final String id;
  final String text;
  final DateTime timestamp;
  final bool isAnonymous;

  HelpMessage({
    required this.id,
    required this.text,
    required this.timestamp,
    this.isAnonymous = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'text': text,
      'timestamp': timestamp.toIso8601String(),
      'isAnonymous': isAnonymous,
    };
  }
}
