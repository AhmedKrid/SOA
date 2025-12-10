import 'package:flutter/material.dart';
import 'photo_card.dart';
import '../models/photo.dart';

class PhotoGrid extends StatelessWidget {
  final List<Photo> photos;
  final Function(Photo)? onPhotoTap;
  final Function(Photo)? onPhotoLike;
  final int crossAxisCount;

  const PhotoGrid({
    super.key,
    required this.photos,
    this.onPhotoTap,
    this.onPhotoLike,
    this.crossAxisCount = 2,
  });

  @override
  Widget build(BuildContext context) {
    if (photos.isEmpty) {
      return const Center(
        child: Text('No photos yet'),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.75,
      ),
      itemCount: photos.length,
      itemBuilder: (context, index) {
        final photo = photos[index];
        return PhotoCard(
          photo: photo,
          onTap: () => onPhotoTap?.call(photo),
          onLike: () => onPhotoLike?.call(photo),
        );
      },
    );
  }
}

