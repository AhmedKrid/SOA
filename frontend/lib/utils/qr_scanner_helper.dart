import 'package:mobile_scanner/mobile_scanner.dart';

class QRScannerHelper {
  // Validate QR code format
  static bool isValidQRCode(String? qrCode) {
    if (qrCode == null || qrCode.isEmpty) {
      return false;
    }
    // Add your QR code validation logic here
    // For example, check if it's a valid party ID format
    return qrCode.length >= 10; // Minimum length check
  }

  // Extract party ID from QR code
  static String? extractPartyId(String qrCode) {
    if (isValidQRCode(qrCode)) {
      // If QR code contains party ID directly
      return qrCode;
      
      // Or if QR code is a URL, extract ID from it
      // final uri = Uri.tryParse(qrCode);
      // return uri?.queryParameters['partyId'];
    }
    return null;
  }

  // Handle QR code scan result
  static String? processScanResult(BarcodeCapture capture) {
    if (capture.barcodes.isEmpty) {
      return null;
    }

    final barcode = capture.barcodes.first;
    final qrCode = barcode.rawValue;

    if (isValidQRCode(qrCode)) {
      return extractPartyId(qrCode!);
    }

    return null;
  }
}
