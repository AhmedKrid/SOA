import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:provider/provider.dart';
import '../../providers/countdown_provider.dart';
import '../../widgets/camera_overlay.dart';
import 'photo_preview_screen.dart';

class CameraScreen extends StatefulWidget {
  final String partyId;
  final String guestId;
  final String guestName;

  const CameraScreen({
    super.key,
    required this.partyId,
    required this.guestId,
    required this.guestName,
  });

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isInitialized = false;
  bool _isTakingPhoto = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras != null && _cameras!.isNotEmpty) {
        _controller = CameraController(
          _cameras![0],
          ResolutionPreset.high,
        );
        await _controller!.initialize();
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error initializing camera: $e')),
        );
      }
    }
  }

  Future<void> _takePhoto() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    if (_isTakingPhoto) return;

    setState(() {
      _isTakingPhoto = true;
    });

    try {
      // Start countdown
      final countdownProvider = Provider.of<CountdownProvider>(context, listen: false);
      countdownProvider.startLocalCountdown(onComplete: () async {
        // Take photo after countdown
        final image = await _controller!.takePicture();
        
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PhotoPreviewScreen(
                imagePath: image.path,
                partyId: widget.partyId,
                guestId: widget.guestId,
                guestName: widget.guestName,
              ),
            ),
          );
        }

        setState(() {
          _isTakingPhoto = false;
        });
      });
    } catch (e) {
      setState(() {
        _isTakingPhoto = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error taking photo: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized || _controller == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: Consumer<CountdownProvider>(
        builder: (context, countdownProvider, child) {
          return CameraOverlay(
            countdownSeconds: countdownProvider.countdownSeconds,
            showCountdown: countdownProvider.isActive,
            child: CameraPreview(_controller!),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _isTakingPhoto ? null : _takePhoto,
        child: const Icon(Icons.camera),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
