import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/mascot_state.dart';
import '../models/message.dart';
import '../services/mock_api_service.dart';

class AppStateProvider with ChangeNotifier {
  final MockApiService _apiService = MockApiService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _currentUser;
  String? get currentUser => _currentUser;

  MascotState _mascotState = MascotState.happy;
  MascotState get mascotState => _mascotState;

  double _focusScore = 0.8; // 0.0 to 1.0
  double get focusScore => _focusScore;
  
  int _engagementPercentage = 100;
  int get engagementPercentage => _engagementPercentage;

  bool _isStudySessionActive = false;
  bool get isStudySessionActive => _isStudySessionActive;

  Timer? _sessionTimer;
  final Random _random = Random();
  
  final List<HelpMessage> _messageHistory = [];
  List<HelpMessage> get messageHistory => _messageHistory;
  
  List<double> _focusHistory = [];
  List<double> get focusHistory => _focusHistory;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    bool success = await _apiService.login(email, password);
    if (success) {
      _currentUser = email;
      _mascotState = MascotState.happy;
    }
    _isLoading = false;
    notifyListeners();
    return success;
  }

  void startStudySession() {
    _isStudySessionActive = true;
    _focusScore = 1.0;
    _engagementPercentage = 100;
    _mascotState = MascotState.encouraging;
    notifyListeners();

    _sessionTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _simulateFocusChanges();
    });
  }

  void stopStudySession() {
    _isStudySessionActive = false;
    _sessionTimer?.cancel();
    _mascotState = MascotState.happy;
    // Save final focus to history
    _focusHistory.add(_focusScore);
    notifyListeners();
  }

  void _simulateFocusChanges() {
    // Randomly decrease or slightly increase focus
    double change = (_random.nextDouble() * 0.15) - 0.10; // -0.10 to +0.05
    _focusScore = (_focusScore + change).clamp(0.0, 1.0);
    _engagementPercentage = (_focusScore * 100).toInt();

    // Determine Mascot State based on focus
    if (_focusScore > 0.75) {
      _mascotState = MascotState.happy;
    } else if (_focusScore > 0.45 && _focusScore <= 0.75) {
      _mascotState = _random.nextBool() ? MascotState.encouraging : MascotState.confused;
    } else {
      _mascotState = MascotState.sleepy;
    }

    notifyListeners();
  }

  Future<void> sendHelpMessage(String text, bool anonymous) async {
    final message = HelpMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      timestamp: DateTime.now(),
      isAnonymous: anonymous,
    );
    _messageHistory.add(message);
    notifyListeners();
    await _apiService.sendHelpMessage(message);
    
    // Boost focus slightly when asking for help to simulate positive feedback
    if (_isStudySessionActive) {
      _focusScore = (_focusScore + 0.2).clamp(0.0, 1.0);
      _engagementPercentage = (_focusScore * 100).toInt();
      _mascotState = MascotState.happy;
      notifyListeners();
    }
  }

  Future<void> loadDashboardData() async {
    if (_focusHistory.isEmpty) {
      _focusHistory = await _apiService.fetchFocusHistory();
      notifyListeners();
    }
  }

  void setMascotState(MascotState state) {
    _mascotState = state;
    notifyListeners();
  }
}
