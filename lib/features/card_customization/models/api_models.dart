import 'dart:io';

class SaveCardRequest {
  final String backgroundType;
  final String? backgroundColor;
  final List<String>? gradientColors;
  final List<double>? gradientStops;
  final String? gradientBegin;
  final String? gradientEnd;
  final File? imageFile;
  final String? assetImagePath;
  final String? networkImageUrl;
  final double? imageScale;
  final double? imageOffsetX;
  final double? imageOffsetY;
  final double blurIntensity;
  final DateTime timestamp;

  const SaveCardRequest({
    required this.backgroundType,
    this.backgroundColor,
    this.gradientColors,
    this.gradientStops,
    this.gradientBegin,
    this.gradientEnd,
    this.imageFile,
    this.assetImagePath,
    this.networkImageUrl,
    this.imageScale,
    this.imageOffsetX,
    this.imageOffsetY,
    required this.blurIntensity,
    required this.timestamp,
  });

  Map<String, dynamic> toFormData() {
    final Map<String, dynamic> data = {
      'background_type': backgroundType,
      'blur_intensity': blurIntensity.toString(),
      'timestamp': timestamp.toIso8601String(),
    };

    if (backgroundColor != null) {
      data['background_color'] = backgroundColor;
    }

    if (gradientColors != null) {
      data['gradient_colors'] = gradientColors!.join(',');
    }

    if (gradientStops != null) {
      data['gradient_stops'] = gradientStops!
          .map((e) => e.toString())
          .join(',');
    }

    if (gradientBegin != null) {
      data['gradient_begin'] = gradientBegin;
    }

    if (gradientEnd != null) {
      data['gradient_end'] = gradientEnd;
    }

    if (assetImagePath != null) {
      data['asset_image_path'] = assetImagePath;
    }

    if (networkImageUrl != null) {
      data['network_image_url'] = networkImageUrl;
    }

    if (imageScale != null) {
      data['image_scale'] = imageScale.toString();
    }

    if (imageOffsetX != null) {
      data['image_offset_x'] = imageOffsetX.toString();
    }

    if (imageOffsetY != null) {
      data['image_offset_y'] = imageOffsetY.toString();
    }

    return data;
  }
}

class SaveCardResponse {
  final bool success;
  final String message;
  final String? customizationId;
  final String? error;

  const SaveCardResponse({
    required this.success,
    required this.message,
    this.customizationId,
    this.error,
  });

  factory SaveCardResponse.fromJson(Map<String, dynamic> json) {
    return SaveCardResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      customizationId: json['customization_id'] as String?,
      error: json['error'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      if (customizationId != null) 'customization_id': customizationId,
      if (error != null) 'error': error,
    };
  }
}

class PredefinedImage {
  final String? assetPath;
  final String? networkUrl;
  final String name;
  final String? description;

  const PredefinedImage({
    this.assetPath,
    this.networkUrl,
    required this.name,
    this.description,
  }) : assert(
         assetPath != null || networkUrl != null,
         'Either assetPath or networkUrl must be provided',
       );

  bool get isNetworkImage => networkUrl != null;
  bool get isAssetImage => assetPath != null;
  String get imageSource => assetPath ?? networkUrl!;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is PredefinedImage &&
        other.assetPath == assetPath &&
        other.networkUrl == networkUrl &&
        other.name == name &&
        other.description == description;
  }

  @override
  int get hashCode {
    return Object.hash(assetPath, networkUrl, name, description);
  }
}
