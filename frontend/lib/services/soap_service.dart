import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class SoapService {
  // SOAP envelope template
  static String _createSoapEnvelope(String body) {
    return '''<?xml version="1.0" encoding="UTF-8"?>
<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">
  <soap:Body>
    $body
  </soap:Body>
</soap:Envelope>''';
  }

  // QR Code Service
  static Future<String> generateQRCode(String partyId) async {
    try {
      final soapBody = '''
        <ns2:generateQRCode xmlns:ns2="http://soap.partysnap.com/">
          <partyId>$partyId</partyId>
        </ns2:generateQRCode>
      ''';

      final response = await http.post(
        Uri.parse(ApiConfig.qrCodeServiceUrl),
        headers: {
          'Content-Type': 'text/xml; charset=utf-8',
          'SOAPAction': 'generateQRCode',
        },
        body: _createSoapEnvelope(soapBody),
      ).timeout(ApiConfig.connectTimeout);

      if (response.statusCode == 200) {
        // Parse SOAP response to extract QR code
        // This is a simplified parser - adjust based on actual SOAP response structure
        final qrCodeMatch = RegExp(r'<qrCode>(.*?)</qrCode>').firstMatch(response.body);
        return qrCodeMatch?.group(1) ?? '';
      } else {
        throw Exception('Failed to generate QR code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error generating QR code: $e');
    }
  }

  static Future<bool> validateQRCode(String qrCode) async {
    try {
      final soapBody = '''
        <ns2:validateQRCode xmlns:ns2="http://soap.partysnap.com/">
          <qrCode>$qrCode</qrCode>
        </ns2:validateQRCode>
      ''';

      final response = await http.post(
        Uri.parse(ApiConfig.qrCodeServiceUrl),
        headers: {
          'Content-Type': 'text/xml; charset=utf-8',
          'SOAPAction': 'validateQRCode',
        },
        body: _createSoapEnvelope(soapBody),
      ).timeout(ApiConfig.connectTimeout);

      if (response.statusCode == 200) {
        final isValidMatch = RegExp(r'<isValid>(.*?)</isValid>').firstMatch(response.body);
        return isValidMatch?.group(1)?.toLowerCase() == 'true';
      } else {
        throw Exception('Failed to validate QR code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error validating QR code: $e');
    }
  }

  // Countdown Sync Service
  static Future<Map<String, dynamic>> syncCountdown(String partyId, int countdownSeconds) async {
    try {
      final soapBody = '''
        <ns2:syncCountdown xmlns:ns2="http://soap.partysnap.com/">
          <partyId>$partyId</partyId>
          <countdownSeconds>$countdownSeconds</countdownSeconds>
        </ns2:syncCountdown>
      ''';

      final response = await http.post(
        Uri.parse(ApiConfig.countdownSyncServiceUrl),
        headers: {
          'Content-Type': 'text/xml; charset=utf-8',
          'SOAPAction': 'syncCountdown',
        },
        body: _createSoapEnvelope(soapBody),
      ).timeout(ApiConfig.connectTimeout);

      if (response.statusCode == 200) {
        // Parse SOAP response
        final countdownMatch = RegExp(r'<countdownSeconds>(.*?)</countdownSeconds>').firstMatch(response.body);
        final syncedMatch = RegExp(r'<synced>(.*?)</synced>').firstMatch(response.body);
        
        return {
          'countdownSeconds': int.tryParse(countdownMatch?.group(1) ?? '0') ?? 0,
          'synced': syncedMatch?.group(1)?.toLowerCase() == 'true',
        };
      } else {
        throw Exception('Failed to sync countdown: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error syncing countdown: $e');
    }
  }

  // Photo Validation Service
  static Future<bool> validatePhoto(String photoId, String partyId) async {
    try {
      final soapBody = '''
        <ns2:validatePhoto xmlns:ns2="http://soap.partysnap.com/">
          <photoId>$photoId</photoId>
          <partyId>$partyId</partyId>
        </ns2:validatePhoto>
      ''';

      final response = await http.post(
        Uri.parse(ApiConfig.photoValidationServiceUrl),
        headers: {
          'Content-Type': 'text/xml; charset=utf-8',
          'SOAPAction': 'validatePhoto',
        },
        body: _createSoapEnvelope(soapBody),
      ).timeout(ApiConfig.connectTimeout);

      if (response.statusCode == 200) {
        final isValidMatch = RegExp(r'<isValid>(.*?)</isValid>').firstMatch(response.body);
        return isValidMatch?.group(1)?.toLowerCase() == 'true';
      } else {
        throw Exception('Failed to validate photo: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error validating photo: $e');
    }
  }
}
