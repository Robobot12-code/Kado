String getMoodFromFocus(int focusScore) {
  if (focusScore > 70) return "focused";
  if (focusScore > 40) return "confused";
  return "tired";
}

List<String> splitIntoChunks(String text) {
  return text
      .split(RegExp(r'(?<=[.!?])\s+'))
      .where((s) => s.trim().isNotEmpty)
      .take(15)
      .toList();
}

List<String> generateAdaptiveChunks(String content, String mood) {
  final baseChunks = splitIntoChunks(content);

  return baseChunks.map((chunk) {
    if (mood == "focused") {
      return "📘 $chunk";
    } else if (mood == "confused") {
      return "🤔 Let's simplify: $chunk\n👉 Example: Think of it like something in real life.";
    } else {
      return "😴 Quick tip: ${chunk.split('.').first}.";
    }
  }).toList();
}

List<Map<String, dynamic>> generateQuiz(String content) {
  return [
    {
      "question": "What is the main idea of the text?",
      "options": ["Concept A", "Concept B", "Concept C"],
      "correct": 0
    },
    {
      "question": "Why is this concept important?",
      "options": ["Reason 1", "Reason 2", "Reason 3"],
      "correct": 1
    }
  ];
}

String formatQuizForEsp(List<Map<String, dynamic>> quiz) {
  return quiz.map((q) {
    return "${q['question']};${q['options'].join(';')};${q['correct']}";
  }).join('|');
}
