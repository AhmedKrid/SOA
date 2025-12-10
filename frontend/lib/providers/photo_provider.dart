import 'package:flutter/foundation.dart';
import '../models/photo.dart';
import '../services/rest_api_service.dart';
import '../services/photo_service.dart';
import 'dart:io';

class PhotoProvider with ChangeNotifier {
  List<Photo> _photos = [];
  bool _isLoading = false;
  String? _error;
  final PhotoService _photoService = PhotoService();

  List<Photo> get photos => _photos;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load photos for a party
  Future<void> loadPhotosByParty(String partyId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _photos = await RestApiService.getPhotosByParty(partyId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Take and upload photo
  Future<Photo?> takeAndUploadPhoto({
    required String partyId,
    required String guestId,
    required String guestName,
    String? caption,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final imageFile = await _photoService.takePhoto();
      if (imageFile == null) {
        _isLoading = false;
        notifyListeners();
        return null;
      }

      final photo = await _photoService.uploadPhoto(
        imageFile: imageFile,
        partyId: partyId,
        guestId: guestId,
        guestName: guestName,
        caption: caption,
      );

      _photos.insert(0, photo);
      _error = null;
      notifyListeners();
      return photo;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    } finally {
      _isLoading = false;
    }
  }

  // Upload photo from file
  Future<Photo?> uploadPhotoFromFile({
    required File imageFile,
    required String partyId,
    required String guestId,
    required String guestName,
    String? caption,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final photo = await _photoService.uploadPhoto(
        imageFile: imageFile,
        partyId: partyId,
        guestId: guestId,
        guestName: guestName,
        caption: caption,
      );

      _photos.insert(0, photo);
      _error = null;
      notifyListeners();
      return photo;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    } finally {
      _isLoading = false;
    }
  }

  // Generate caption using AI
  Future<String?> generateCaption(String imageUrl) async {
    try {
      final caption = await RestApiService.generateCaption(imageUrl);
      return caption;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
