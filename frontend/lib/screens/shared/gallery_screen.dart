import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/photo_provider.dart';
import '../../widgets/photo_grid.dart';
import '../../widgets/loading_indicator.dart';

class GalleryScreen extends StatefulWidget {
  final String partyId;

  const GalleryScreen({super.key, required this.partyId});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  @override
  void initState() {
    super.initState();
    _loadPhotos();
  }

  Future<void> _loadPhotos() async {
    final photoProvider = Provider.of<PhotoProvider>(context, listen: false);
    await photoProvider.loadPhotosByParty(widget.partyId);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PhotoProvider>(
      builder: (context, photoProvider, child) {
        if (photoProvider.isLoading) {
          return const LoadingIndicator(message: 'Loading photos...');
        }

        if (photoProvider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(photoProvider.error!),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _loadPhotos,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _loadPhotos,
          child: PhotoGrid(
            photos: photoProvider.photos,
            onPhotoTap: (photo) {
              // Navigate to photo detail screen if needed
            },
            onPhotoLike: (photo) {
              // Handle like action
            },
          ),
        );
      },
    );
  }
}
