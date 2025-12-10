import 'package:flutter/foundation.dart';
import '../models/party.dart';
import '../services/rest_api_service.dart';
import '../services/storage_service.dart';

class PartyProvider with ChangeNotifier {
  Party? _currentParty;
  List<Party> _parties = [];
  bool _isLoading = false;
  String? _error;

  Party? get currentParty => _currentParty;
  List<Party> get parties => _parties;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load parties
  Future<void> loadParties() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _parties = await RestApiService.getParties();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load party by ID
  Future<void> loadPartyById(String partyId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentParty = await RestApiService.getPartyById(partyId);
      await StorageService.savePartyId(partyId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create party
  Future<bool> createParty(Party party) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentParty = await RestApiService.createParty(party);
      await StorageService.savePartyId(_currentParty!.id!);
      await StorageService.saveIsOwner(true);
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

  // Update party
  Future<bool> updateParty(Party party) async {
    if (party.id == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentParty = await RestApiService.updateParty(party.id!, party);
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

  // Delete party
  Future<bool> deleteParty(String partyId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await RestApiService.deleteParty(partyId);
      if (_currentParty?.id == partyId) {
        _currentParty = null;
        await StorageService.removePartyId();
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

  // Set current party
  void setCurrentParty(Party? party) {
    _currentParty = party;
    if (party != null && party.id != null) {
      StorageService.savePartyId(party.id!);
    }
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
