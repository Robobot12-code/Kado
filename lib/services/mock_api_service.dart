import 'package:flutter/foundation.dart';
import '../models/message.dart';

class MockApiService {
  // Simulate a network delay
  Future<void> _delay([int milliseconds = 800]) async {
    await Future.delayed(Duration(milliseconds: milliseconds));
  }

  Future<bool> login(String email, String password) async {
    await _delay(1000);
    // Any login works for simulation
    return email.isNotEmpty && password.isNotEmpty;
  }

  Future<bool> sendHelpMessage(HelpMessage message) async {
    await _delay();
    debugPrint('Message sent to teacher: \${message.text} (Anonymous: \${message.isAnonymous})');
    return true; // Simulate success
  }

  Future<List<double>> fetchFocusHistory() async {
    await _delay(500);
    // Returns some mock focus data (0.0 to 1.0)
    return [0.8, 0.9, 0.6, 0.5, 0.7, 0.85, 0.9, 0.95];
  }
}
