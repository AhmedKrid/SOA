import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../../providers/photo_provider.dart';
import '../shared/gallery_screen.dart';

class PhotoPreviewScreen extends StatefulWidget {
  final String imagePath;
  final String partyId;
  final String guestId;
  final String guestName;

  const PhotoPreviewScreen({
    super.key,
    required this.imagePath,
    required this.partyId,
    required this.guestId,
    required this.guestName,
  });

  @override
  State<PhotoPreviewScreen> createState() => _PhotoPreviewScreenState();
}

class _PhotoPreviewScreenState extends State<PhotoPreviewScreen> {
  final _captionController = TextEditingController();
  bool _isUploading = false;

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _uploadPhoto() async {
    setState(() {
      _isUploading = true;
    });

    try {
      final photoProvider = Provider.of<PhotoProvider>(context, listen: false);
      final photo = await photoProvider.uploadPhotoFromFile(
        imageFile: File(widget.imagePath),
        partyId: widget.partyId,
        guestId: widget.guestId,
        guestName: widget.guestName,
        caption: _captionController.text.isNotEmpty
            ? _captionController.text
            : null,
      );

      if (photo != null && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => GalleryScreen(partyId: widget.partyId),
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to upload photo')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Preview Photo'),
        actions: [
          if (_isUploading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: _uploadPhoto,
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Image.file(
              File(widget.imagePath),
              fit: BoxFit.contain,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _captionController,
              decoration: const InputDecoration(
                labelText: 'Add a caption (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }
}

