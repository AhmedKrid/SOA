import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class ImageHelper {
  // Load image from assets
  static Future<Uint8List> loadImageFromAssets(String assetPath) async {
    final ByteData data = await rootBundle.load(assetPath);
    return data.buffer.asUint8List();
  }

  // Save image to temporary directory
  static Future<File> saveImageToTemp(Uint8List imageBytes, String filename) async {
    final directory = await getTemporaryDirectory();
    final filePath = path.join(directory.path, filename);
    final file = File(filePath);
    await file.writeAsBytes(imageBytes);
    return file;
  }

  // Get file size in MB
  static Future<double> getFileSizeInMB(File file) async {
    final bytes = await file.length();
    return bytes / (1024 * 1024);
  }

  // Check if image is valid
  static bool isValidImageFile(File file) {
    final extension = path.extension(file.path).toLowerCase();
    return ['.jpg', '.jpeg', '.png', '.gif', '.webp'].contains(extension);
  }
}
