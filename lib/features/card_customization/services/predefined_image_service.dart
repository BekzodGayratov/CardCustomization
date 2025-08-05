import '../models/models.dart';

class PredefinedImageService {
  static const List<PredefinedImage> _predefinedImages = [
    PredefinedImage(
      networkUrl:
          'https://images.unsplash.com/photo-1557683316-973673baf926?w=400&h=250&fit=crop&crop=center',
      name: 'Blue Gradient',
      description: 'Beautiful blue gradient background',
    ),
    PredefinedImage(
      networkUrl:
          'https://images.unsplash.com/photo-1557682250-33bd709cbe85?w=400&h=250&fit=crop&crop=center',
      name: 'Pink Purple',
      description: 'Pink to purple gradient background',
    ),
    PredefinedImage(
      networkUrl:
          'https://images.unsplash.com/photo-1557682224-5b8590cd9ec5?w=400&h=250&fit=crop&crop=center',
      name: 'Dark Blue',
      description: 'Dark blue textured background',
    ),
    PredefinedImage(
      networkUrl:
          'https://images.unsplash.com/photo-1557682268-e3955ed5d83f?w=400&h=250&fit=crop&crop=center',
      name: 'Green Gradient',
      description: 'Fresh green gradient background',
    ),
  ];

  List<PredefinedImage> getPredefinedImages() {
    return List.unmodifiable(_predefinedImages);
  }

  PredefinedImage? getPredefinedImageByPath(String assetPath) {
    try {
      return _predefinedImages.firstWhere(
        (image) => image.assetPath == assetPath,
      );
    } catch (e) {
      return null;
    }
  }

  PredefinedImage? getPredefinedImageByUrl(String networkUrl) {
    try {
      return _predefinedImages.firstWhere(
        (image) => image.networkUrl == networkUrl,
      );
    } catch (e) {
      return null;
    }
  }

  PredefinedImage? getPredefinedImageBySource(String source) {
    return getPredefinedImageByPath(source) ?? getPredefinedImageByUrl(source);
  }

  bool isPredefinedImage(String assetPath) {
    return _predefinedImages.any((image) => image.assetPath == assetPath);
  }

  bool isPredefinedNetworkImage(String networkUrl) {
    return _predefinedImages.any((image) => image.networkUrl == networkUrl);
  }

  bool isPredefinedImageSource(String source) {
    return isPredefinedImage(source) || isPredefinedNetworkImage(source);
  }

  List<PredefinedImage> getPredefinedImagesByCategory(String category) {
    return getPredefinedImages();
  }

  PredefinedImage? getRandomPredefinedImage() {
    if (_predefinedImages.isEmpty) return null;

    final now = DateTime.now();
    final index = now.millisecondsSinceEpoch % _predefinedImages.length;
    return _predefinedImages[index];
  }
}
