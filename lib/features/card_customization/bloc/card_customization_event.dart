import 'package:flutter/material.dart';
import '../models/models.dart';

abstract class CardCustomizationEvent {
  const CardCustomizationEvent();
}

class InitializeCard extends CardCustomizationEvent {
  const InitializeCard();
}

class SelectColorBackground extends CardCustomizationEvent {
  final Color color;

  const SelectColorBackground(this.color);
}

class SelectGradientBackground extends CardCustomizationEvent {
  final List<Color> colors;
  final List<double>? stops;
  final Alignment begin;
  final Alignment end;

  const SelectGradientBackground({
    required this.colors,
    this.stops,
    this.begin = Alignment.topLeft,
    this.end = Alignment.bottomRight,
  });
}

class SelectImageFromGallery extends CardCustomizationEvent {
  const SelectImageFromGallery();
}

class SelectPredefinedImage extends CardCustomizationEvent {
  final PredefinedImage image;

  const SelectPredefinedImage(this.image);
}

class UpdateImagePosition extends CardCustomizationEvent {
  final double? scale;
  final Offset? offset;

  const UpdateImagePosition({this.scale, this.offset});
}

class UpdateBlurIntensity extends CardCustomizationEvent {
  final double intensity;

  const UpdateBlurIntensity(this.intensity);
}

class ClearBackground extends CardCustomizationEvent {
  const ClearBackground();
}

class SaveCustomization extends CardCustomizationEvent {
  const SaveCustomization();
}

class ClearError extends CardCustomizationEvent {
  const ClearError();
}

class ClearSuccess extends CardCustomizationEvent {
  const ClearSuccess();
}

class ResetCustomization extends CardCustomizationEvent {
  const ResetCustomization();
}
