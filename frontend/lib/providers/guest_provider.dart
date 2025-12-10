import 'package:flutter/foundation.dart';
import '../models/guest.dart';
import '../services/rest_api_service.dart';
import '../services/storage_service.dart';

class GuestProvider with ChangeNotifier {
  Guest? _currentGuest;
  List<Guest> _guests = [];
  bool _isLoading = false;
  String? _error;

  Guest? get currentGuest => _currentGuest;
  List<Guest> get guests => _guests;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load guests for a party
  Future<void> loadGuestsByParty(String partyId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _guests = await RestApiService.getGuestsByParty(partyId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Join party
  Future<bool> joinParty(String partyId, Guest guest) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentGuest = await RestApiService.joinParty(partyId, guest);
      if (_currentGuest?.id != null) {
        await StorageService.saveGuestId(_currentGuest!.id!);
        await StorageService.saveIsOwner(_currentGuest!.isOwner ?? false);
      }
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
    }
  }

  // Set current guest
  void setCurrentGuest(Guest? guest) {
    _currentGuest = guest;
    if (guest != null && guest.id != null) {
      StorageService.saveGuestId(guest.id!);
    }
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
