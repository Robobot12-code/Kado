import 'package:flutter/foundation.dart';

class LearningProvider extends ChangeNotifier {
  String content = '';
  List<String> chunks = [];
  int currentIndex = 0;
  String mood = 'focused';
  List<Map<String, dynamic>> quiz = [];

  void setContent(String newContent) {
    content = newContent;
    notifyListeners();
  }

  void setChunks(List<String> newChunks) {
    chunks = newChunks;
    currentIndex = 0;
    notifyListeners();
  }

  void nextChunk() {
    if (currentIndex < chunks.length - 1) {
      currentIndex++;
      notifyListeners();
    }
  }

  void setMood(String newMood) {
    mood = newMood;
    notifyListeners();
  }

  void setQuiz(List<Map<String, dynamic>> q) {
    quiz = q;
    notifyListeners();
  }
}
