enum BackgroundType { none, color, gradient, image }

extension BackgroundTypeExtension on BackgroundType {
  bool get isColorBased =>
      this == BackgroundType.color || this == BackgroundType.gradient;
  bool get isImageBased => this == BackgroundType.image;
  String get displayName {
    switch (this) {
      case BackgroundType.none:
        return 'None';
      case BackgroundType.color:
        return 'Color';
      case BackgroundType.gradient:
        return 'Gradient';
      case BackgroundType.image:
        return 'Image';
    }
  }
}
