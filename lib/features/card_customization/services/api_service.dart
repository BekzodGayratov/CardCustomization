import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import '../models/models.dart';
import 'image_service.dart';

class ApiService {
  final ImageService _imageService;
  static const String _baseUrl = 'https://api.example.com';
  static const Duration _timeout = Duration(seconds: 30);

  ApiService({required ImageService imageService})
    : _imageService = imageService;

  Future<SaveCardResponse> saveCustomization(
    CardCustomizationState customizationState,
  ) async {
    try {
      final request = _createSaveRequest(customizationState);
      return await _mockSaveCustomization(request);
    } catch (e) {
      return SaveCardResponse(
        success: false,
        message: 'Failed to save customization',
        error: e.toString(),
      );
    }
  }

  SaveCardRequest _createSaveRequest(CardCustomizationState state) {
    final background = state.background;

    return SaveCardRequest(
      backgroundType: background.type.name,
      backgroundColor: background.color != null
          ? _colorToHex(background.color!)
          : null,
      gradientColors: background.gradientColors?.map(_colorToHex).toList(),
      gradientStops: background.gradientStops,
      gradientBegin: background.gradientBegin?.toString(),
      gradientEnd: background.gradientEnd?.toString(),
      imageFile: background.imageFile,
      assetImagePath: background.assetImagePath,
      networkImageUrl: background.networkImageUrl,
      imageScale: background.imageScale != 1.0 ? background.imageScale : null,
      imageOffsetX: background.imageOffset.dx != 0.0
          ? background.imageOffset.dx
          : null,
      imageOffsetY: background.imageOffset.dy != 0.0
          ? background.imageOffset.dy
          : null,
      blurIntensity: state.blurIntensity,
      timestamp: DateTime.now(),
    );
  }

  Future<SaveCardResponse> _mockSaveCustomization(
    SaveCardRequest request,
  ) async {
    await Future.delayed(const Duration(seconds: 2));
    final random = DateTime.now().millisecondsSinceEpoch % 10;

    if (random < 8) {
      return SaveCardResponse(
        success: true,
        message: 'Card customization saved successfully!',
        customizationId: 'mock_${DateTime.now().millisecondsSinceEpoch}',
      );
    } else {
      return const SaveCardResponse(
        success: false,
        message: 'Failed to save customization',
        error: 'Mock server error for demonstration',
      );
    }
  }

  String _colorToHex(Color color) {
    return '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
  }

  Future<bool> testConnection() async {
    try {
      final uri = Uri.parse('$_baseUrl/health');
      final response = await http.get(uri).timeout(_timeout);
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
