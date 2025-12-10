import 'package:flutter/foundation.dart';
import 'dart:async';
import '../services/websocket_service.dart';
import '../services/rest_api_service.dart';
import '../config/app_config.dart';

class CountdownProvider with ChangeNotifier {
  int _countdownSeconds = 0;
  bool _isActive = false;
  bool _isConnected = false;
  String? _error;
  Timer? _countdownTimer;
  StreamSubscription<int>? _countdownSubscription;
  final WebSocketService _webSocketService = WebSocketService();

  int get countdownSeconds => _countdownSeconds;
  bool get isActive => _isActive;
  bool get isConnected => _isConnected;
  String? get error => _error;
  bool get canTakePhoto => _countdownSeconds == 0 && _isActive;

  // Connect to countdown WebSocket
  Future<void> connectToCountdown(String partyId) async {
    try {
      _countdownSubscription = _webSocketService.connectToCountdown(
        partyId,
        onConnected: () {
          _isConnected = true;
          notifyListeners();
        },
        onDisconnected: () {
          _isConnected = false;
          notifyListeners();
        },
        onError: (error) {
          _error = error.toString();
          notifyListeners();
        },
      )?.listen((countdown) {
        _countdownSeconds = countdown;
        _isActive = countdown > 0;
        notifyListeners();
      });

      // Also fetch initial countdown from REST API
      await loadCountdown(partyId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Load countdown from REST API
  Future<void> loadCountdown(String partyId) async {
    try {
      final data = await RestApiService.getCountdown(partyId);
      _countdownSeconds = data['countdownSeconds'] ?? 0;
      _isActive = _countdownSeconds > 0;
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Start local countdown (for camera screen)
  void startLocalCountdown({Function()? onComplete}) {
    _countdownSeconds = AppConfig.countdownDuration;
    _isActive = true;
    notifyListeners();

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _countdownSeconds--;
      notifyListeners();

      if (_countdownSeconds <= 0) {
        timer.cancel();
        _isActive = false;
        onComplete?.call();
        notifyListeners();
      }
    });
  }

  // Stop countdown
  void stopCountdown() {
    _countdownTimer?.cancel();
    _countdownSeconds = 0;
    _isActive = false;
    notifyListeners();
  }

  // Disconnect WebSocket
  void disconnect() {
    _countdownSubscription?.cancel();
    _webSocketService.disconnectCountdown();
    _isConnected = false;
    stopCountdown();
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    disconnect();
    _countdownTimer?.cancel();
    super.dispose();
  }
}
