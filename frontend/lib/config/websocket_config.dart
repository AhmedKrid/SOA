class WebSocketConfig {
  // WebSocket URLs for real-time communication
  static const String baseWsUrl = 'ws://localhost:8080/partysnap/ws';
  
  // Countdown WebSocket endpoint
  static String countdownWebSocket(String partyId) {
    return '$baseWsUrl/countdown/$partyId';
  }
  
  // Photo Upload WebSocket endpoint
  static String photoUploadWebSocket(String partyId) {
    return '$baseWsUrl/photos/$partyId';
  }
  
  // Reconnection settings
  static const Duration reconnectDelay = Duration(seconds: 3);
  static const int maxReconnectAttempts = 5;
  
  // Ping interval to keep connection alive
  static const Duration pingInterval = Duration(seconds: 30);
}
