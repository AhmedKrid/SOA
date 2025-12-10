class ApiConfig {
  // Base URL for REST API (JAX-RS)
  static const String baseUrl = 'http://localhost:8080/partysnap/api';
  
  // REST Endpoints
  static const String partiesEndpoint = '$baseUrl/parties';
  static const String guestsEndpoint = '$baseUrl/guests';
  static const String photosEndpoint = '$baseUrl/photos';
  static const String aiEndpoint = '$baseUrl/ai';
  static const String countdownEndpoint = '$baseUrl/countdown';
  
  // SOAP Endpoints (JAX-WS)
  static const String soapBaseUrl = 'http://localhost:8080/partysnap/soap';
  static const String qrCodeServiceUrl = '$soapBaseUrl/QRCodeService';
  static const String countdownSyncServiceUrl = '$soapBaseUrl/CountdownSyncService';
  static const String photoValidationServiceUrl = '$soapBaseUrl/PhotoValidationService';
  
  // Timeout settings
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  
  // Headers
  static Map<String, String> get defaultHeaders => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}
