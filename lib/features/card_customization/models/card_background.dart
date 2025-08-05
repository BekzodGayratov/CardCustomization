import 'dart:io';
import 'package:flutter/material.dart';

import 'background_type.dart';

class CardBackground {
  final BackgroundType type;
  final Color? color;
  final List<Color>? gradientColors;
  final List<double>? gradientStops;
  final Alignment? gradientBegin;
  final Alignment? gradientEnd;
  final File? imageFile;
  final String? assetImagePath;
  final String? networkImageUrl;
  final double imageScale;
  final Offset imageOffset;

  const CardBackground({
    this.type = BackgroundType.none,
    this.color,
    this.gradientColors,
    this.gradientStops,
    this.gradientBegin,
    this.gradientEnd,
    this.imageFile,
    this.assetImagePath,
    this.networkImageUrl,
    this.imageScale = 1.0,
    this.imageOffset = Offset.zero,
  });

  factory CardBackground.color(Color color) {
    return CardBackground(type: BackgroundType.color, color: color);
  }

  factory CardBackground.gradient({
    required List<Color> colors,
    List<double>? stops,
    Alignment begin = Alignment.topLeft,
    Alignment end = Alignment.bottomRight,
  }) {
    return CardBackground(
      type: BackgroundType.gradient,
      gradientColors: colors,
      gradientStops: stops,
      gradientBegin: begin,
      gradientEnd: end,
    );
  }

  factory CardBackground.imageFile({
    required File imageFile,
    double scale = 1.0,
    Offset offset = Offset.zero,
  }) {
    return CardBackground(
      type: BackgroundType.image,
      imageFile: imageFile,
      imageScale: scale,
      imageOffset: offset,
    );
  }

  factory CardBackground.assetImage({
    required String assetPath,
    double scale = 1.0,
    Offset offset = Offset.zero,
  }) {
    return CardBackground(
      type: BackgroundType.image,
      assetImagePath: assetPath,
      imageScale: scale,
      imageOffset: offset,
    );
  }

  factory CardBackground.networkImage({
    required String networkUrl,
    double scale = 1.0,
    Offset offset = Offset.zero,
  }) {
    return CardBackground(
      type: BackgroundType.image,
      networkImageUrl: networkUrl,
      imageScale: scale,
      imageOffset: offset,
    );
  }

  CardBackground copyWith({
    BackgroundType? type,
    Color? color,
    List<Color>? gradientColors,
    List<double>? gradientStops,
    Alignment? gradientBegin,
    Alignment? gradientEnd,
    File? imageFile,
    String? assetImagePath,
    String? networkImageUrl,
    double? imageScale,
    Offset? imageOffset,
  }) {
    return CardBackground(
      type: type ?? this.type,
      color: color ?? this.color,
      gradientColors: gradientColors ?? this.gradientColors,
      gradientStops: gradientStops ?? this.gradientStops,
      gradientBegin: gradientBegin ?? this.gradientBegin,
      gradientEnd: gradientEnd ?? this.gradientEnd,
      imageFile: imageFile ?? this.imageFile,
      assetImagePath: assetImagePath ?? this.assetImagePath,
      networkImageUrl: networkImageUrl ?? this.networkImageUrl,
      imageScale: imageScale ?? this.imageScale,
      imageOffset: imageOffset ?? this.imageOffset,
    );
  }

  bool get hasContent => type != BackgroundType.none;
  bool get hasImage =>
      type == BackgroundType.image &&
      (imageFile != null || assetImagePath != null || networkImageUrl != null);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is CardBackground &&
        other.type == type &&
        other.color == color &&
        _listEquals(other.gradientColors, gradientColors) &&
        _listEquals(other.gradientStops, gradientStops) &&
        other.gradientBegin == gradientBegin &&
        other.gradientEnd == gradientEnd &&
        other.imageFile == imageFile &&
        other.assetImagePath == assetImagePath &&
        other.networkImageUrl == networkImageUrl &&
        other.imageScale == imageScale &&
        other.imageOffset == imageOffset;
  }

  @override
  int get hashCode {
    return Object.hash(
      type,
      color,
      gradientColors,
      gradientStops,
      gradientBegin,
      gradientEnd,
      imageFile,
      assetImagePath,
      networkImageUrl,
      imageScale,
      imageOffset,
    );
  }

  bool _listEquals<T>(List<T>? a, List<T>? b) {
    if (a == null) return b == null;
    if (b == null || a.length != b.length) return false;
    for (int index = 0; index < a.length; index += 1) {
      if (a[index] != b[index]) return false;
    }
    return true;
  }
}
