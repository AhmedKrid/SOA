import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../config/app_config.dart';
import '../models/photo.dart';
import 'rest_api_service.dart';

class PhotoService {
  final ImagePicker _imagePicker = ImagePicker();

  // Take photo with camera
  Future<File?> takePhoto() async {
    try {
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: AppConfig.imageQuality,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (photo != null) {
        return File(photo.path);
      }
      return null;
    } catch (e) {
      throw Exception('Error taking photo: $e');
    }
  }

  // Pick photo from gallery
  Future<File?> pickPhotoFromGallery() async {
    try {
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: AppConfig.imageQuality,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (photo != null) {
        return File(photo.path);
      }
      return null;
    } catch (e) {
      throw Exception('Error picking photo: $e');
    }
  }

  // Compress image
  Future<File?> compressImage(File imageFile) async {
    try {
      // Check file size
      final fileSize = await imageFile.length();
      if (fileSize <= AppConfig.maxImageSize) {
        return imageFile; // No compression needed
      }

      // For now, return original file
      // In production, use image compression library like flutter_image_compress
      return imageFile;
    } catch (e) {
      throw Exception('Error compressing image: $e');
    }
  }

  // Create thumbnail
  Future<File?> createThumbnail(File imageFile) async {
    try {
      final directory = await getTemporaryDirectory();
      final thumbnailPath = path.join(
        directory.path,
        'thumbnail_${path.basename(imageFile.path)}',
      );

      // For now, copy original file
      // In production, use image processing library to create actual thumbnail
      await imageFile.copy(thumbnailPath);
      return File(thumbnailPath);
    } catch (e) {
      throw Exception('Error creating thumbnail: $e');
    }
  }

  // Upload photo
  Future<Photo> uploadPhoto({
    required File imageFile,
    required String partyId,
    required String guestId,
    required String guestName,
    String? caption,
  }) async {
    try {
      // Compress image if needed
      final compressedFile = await compressImage(imageFile);
      final imageBytes = await compressedFile!.readAsBytes();

      // Create photo object
      final photo = Photo(
        partyId: partyId,
        guestId: guestId,
        guestName: guestName,
        imageUrl: '', // Will be set by server
        caption: caption,
        takenAt: DateTime.now(),
        uploadedAt: DateTime.now(),
      );

      // Upload via REST API
      return await RestApiService.uploadPhoto(photo, imageBytes);
    } catch (e) {
      throw Exception('Error uploading photo: $e');
    }
  }

  // Delete local photo
  Future<void> deleteLocalPhoto(File imageFile) async {
    try {
      if (await imageFile.exists()) {
        await imageFile.delete();
      }
    } catch (e) {
      throw Exception('Error deleting local photo: $e');
    }
  }
}
