import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../utils/qr_scanner_helper.dart';
import '../../utils/permission_helper.dart';
import 'join_party_screen.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _hasPermission = false;
  String? _scannedCode;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    final hasPermission = await PermissionHelper.requestCameraPermission();
    setState(() {
      _hasPermission = hasPermission;
    });
  }

  void _handleScan(String? qrCode) {
    if (qrCode == null || _scannedCode == qrCode) return;

    _scannedCode = qrCode;
    final partyId = QRScannerHelper.extractPartyId(qrCode);

    if (partyId != null) {
      _controller.stop();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => JoinPartyScreen(partyId: partyId),
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasPermission) {
      return Scaffold(
        appBar: AppBar(title: const Text('Scan QR Code')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.camera_alt, size: 64),
              const SizedBox(height: 16),
              const Text('Camera permission required'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _checkPermission,
                child: const Text('Grant Permission'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan QR Code'),
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: (capture) {
              final qrCode = QRScannerHelper.processScanResult(capture);
              _handleScan(qrCode);
            },
          ),
          // Overlay with instructions
          Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              color: Colors.black54,
              child: const Text(
                'Point your camera at the QR code',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
