import 'dart:async';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../config/websocket_config.dart';

class WebSocketService {
  WebSocketChannel? _countdownChannel;
  WebSocketChannel? _photoChannel;
  StreamSubscription? _countdownSubscription;
  StreamSubscription? _photoSubscription;

  // Countdown WebSocket
  Stream<int>? connectToCountdown(String partyId, {
    Function()? onConnected,
    Function()? onDisconnected,
    Function(dynamic)? onError,
  }) {
    try {
      final url = WebSocketConfig.countdownWebSocket(partyId);
      _countdownChannel = WebSocketChannel.connect(Uri.parse(url));

      _countdownSubscription = _countdownChannel!.stream.listen(
        (data) {
          // Handle countdown updates
        },
        onError: (error) {
          onError?.call(error);
        },
        onDone: () {
          onDisconnected?.call();
        },
      );

      onConnected?.call();

      // Return stream of countdown values
      return _countdownChannel!.stream.map((data) {
        try {
          final json = data.toString();
          // Parse countdown value from JSON
          // Adjust based on actual WebSocket message format
          return int.tryParse(json) ?? 0;
        } catch (e) {
          return 0;
        }
      });
    } catch (e) {
      onError?.call(e);
      return null;
    }
  }

  void sendCountdownUpdate(String partyId, int countdownSeconds) {
    if (_countdownChannel != null) {
      _countdownChannel!.sink.add(countdownSeconds.toString());
    }
  }

  // Photo Upload WebSocket
  Stream<Map<String, dynamic>>? connectToPhotoUpload(String partyId, {
    Function()? onConnected,
    Function()? onDisconnected,
    Function(dynamic)? onError,
  }) {
    try {
      final url = WebSocketConfig.photoUploadWebSocket(partyId);
      _photoChannel = WebSocketChannel.connect(Uri.parse(url));

      _photoSubscription = _photoChannel!.stream.listen(
        (data) {
          // Handle photo upload updates
        },
        onError: (error) {
          onError?.call(error);
        },
        onDone: () {
          onDisconnected?.call();
        },
      );

      onConnected?.call();

      // Return stream of photo updates
      return _photoChannel!.stream.map((data) {
        try {
          // Parse photo data from JSON
          // Adjust based on actual WebSocket message format
          return {'status': 'uploaded', 'data': data.toString()};
        } catch (e) {
          return {'status': 'error', 'error': e.toString()};
        }
      });
    } catch (e) {
      onError?.call(e);
      return null;
    }
  }

  void sendPhotoUpdate(String partyId, Map<String, dynamic> photoData) {
    if (_photoChannel != null) {
      _photoChannel!.sink.add(photoData.toString());
    }
  }

  // Disconnect methods
  void disconnectCountdown() {
    _countdownSubscription?.cancel();
    _countdownChannel?.sink.close();
    _countdownChannel = null;
  }

  void disconnectPhoto() {
    _photoSubscription?.cancel();
    _photoChannel?.sink.close();
    _photoChannel = null;
  }

  void disconnectAll() {
    disconnectCountdown();
    disconnectPhoto();
  }
}
