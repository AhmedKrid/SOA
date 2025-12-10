import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

class StorageService {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Party ID
  static Future<bool> savePartyId(String partyId) async {
    return await _prefs?.setString(AppConfig.storageKeyPartyId, partyId) ?? false;
  }

  static String? getPartyId() {
    return _prefs?.getString(AppConfig.storageKeyPartyId);
  }

  static Future<bool> removePartyId() async {
    return await _prefs?.remove(AppConfig.storageKeyPartyId) ?? false;
  }

  // Guest ID
  static Future<bool> saveGuestId(String guestId) async {
    return await _prefs?.setString(AppConfig.storageKeyGuestId, guestId) ?? false;
  }

  static String? getGuestId() {
    return _prefs?.getString(AppConfig.storageKeyGuestId);
  }

  static Future<bool> removeGuestId() async {
    return await _prefs?.remove(AppConfig.storageKeyGuestId) ?? false;
  }

  // User ID
  static Future<bool> saveUserId(String userId) async {
    return await _prefs?.setString(AppConfig.storageKeyUserId, userId) ?? false;
  }

  static String? getUserId() {
    return _prefs?.getString(AppConfig.storageKeyUserId);
  }

  // Is Owner
  static Future<bool> saveIsOwner(bool isOwner) async {
    return await _prefs?.setBool(AppConfig.storageKeyIsOwner, isOwner) ?? false;
  }

  static bool getIsOwner() {
    return _prefs?.getBool(AppConfig.storageKeyIsOwner) ?? false;
  }

  // Generic methods
  static Future<bool> saveString(String key, String value) async {
    return await _prefs?.setString(key, value) ?? false;
  }

  static String? getString(String key) {
    return _prefs?.getString(key);
  }

  static Future<bool> saveBool(String key, bool value) async {
    return await _prefs?.setBool(key, value) ?? false;
  }

  static bool getBool(String key, {bool defaultValue = false}) {
    return _prefs?.getBool(key) ?? defaultValue;
  }

  // Clear all data
  static Future<bool> clearAll() async {
    return await _prefs?.clear() ?? false;
  }
}
