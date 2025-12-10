class AppConfig {
  // App Information
  static const String appName = 'PartySnap';
  static const String appVersion = '1.0.0';
  
  // Storage Keys
  static const String storageKeyPartyId = 'party_id';
  static const String storageKeyGuestId = 'guest_id';
  static const String storageKeyUserId = 'user_id';
  static const String storageKeyIsOwner = 'is_owner';
  
  // Image Settings
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB
  static const int imageQuality = 85;
  static const int thumbnailSize = 200;
  
  // Camera Settings
  static const int countdownDuration = 3; // seconds
  static const double cameraAspectRatio = 4 / 3;
  
  // Pagination
  static const int photosPerPage = 20;
  static const int guestsPerPage = 50;
  
  // Cache Settings
  static const Duration cacheExpiration = Duration(hours: 24);
}
