import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/models.dart';

/// Widget that displays a preview of the customized card
class CardPreviewWidget extends StatefulWidget {
  /// Current customization state
  final CardCustomizationState customizationState;

  /// Callback when image position is updated
  final Function(double scale, Offset offset)? onImagePositionChanged;

  /// Whether gesture interactions are enabled
  final bool enableGestures;

  const CardPreviewWidget({
    super.key,
    required this.customizationState,
    this.onImagePositionChanged,
    this.enableGestures = true,
  });

  @override
  State<CardPreviewWidget> createState() => _CardPreviewWidgetState();
}

class _CardPreviewWidgetState extends State<CardPreviewWidget> {
  late double _currentScale;
  late Offset _currentOffset;

  @override
  void initState() {
    super.initState();
    _currentScale = widget.customizationState.background.imageScale;
    _currentOffset = widget.customizationState.background.imageOffset;
  }

  @override
  void didUpdateWidget(CardPreviewWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.customizationState.background !=
        widget.customizationState.background) {
      _currentScale = widget.customizationState.background.imageScale;
      _currentOffset = widget.customizationState.background.imageOffset;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 350,
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // Background layer
            _buildBackground(),

            // Blur overlay
            if (widget.customizationState.blurIntensity > 0)
              _buildBlurOverlay(),

            // Card content overlay
            _buildCardContent(),
          ],
        ),
      ),
    );
  }

  /// Build the background based on current state
  Widget _buildBackground() {
    final background = widget.customizationState.background;

    switch (background.type) {
      case BackgroundType.color:
        return _buildColorBackground(background.color!);

      case BackgroundType.gradient:
        return _buildGradientBackground(background);

      case BackgroundType.image:
        return _buildImageBackground(background);

      case BackgroundType.none:
        return _buildDefaultBackground();
    }
  }

  /// Build solid color background
  Widget _buildColorBackground(Color color) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: color,
    );
  }

  /// Build gradient background
  Widget _buildGradientBackground(CardBackground background) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: background.gradientColors!,
          stops: background.gradientStops,
          begin: background.gradientBegin ?? Alignment.topLeft,
          end: background.gradientEnd ?? Alignment.bottomRight,
        ),
      ),
    );
  }

  /// Build image background with gesture support
  Widget _buildImageBackground(CardBackground background) {
    Widget imageWidget;

    if (background.imageFile != null) {
      imageWidget = Image.file(
        background.imageFile!,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildErrorBackground(),
      );
    } else if (background.networkImageUrl != null) {
      imageWidget = Image.network(
        background.networkImageUrl!,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: double.infinity,
            height: double.infinity,
            color: Colors.grey.shade200,
            child: Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                    : null,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => _buildErrorBackground(),
      );
    } else if (background.assetImagePath != null) {
      imageWidget = Image.asset(
        background.assetImagePath!,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildErrorBackground(),
      );
    } else {
      return _buildDefaultBackground();
    }

    if (!widget.enableGestures) {
      return SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Transform.scale(
          scale: _currentScale,
          child: Transform.translate(
            offset: _currentOffset,
            child: imageWidget,
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: GestureDetector(
        onScaleStart: (details) {
          // Store initial values when gesture starts
        },
        onScaleUpdate: (details) {
          setState(() {
            // Update scale with constraints
            _currentScale = (_currentScale * details.scale).clamp(0.5, 3.0);

            // Update offset with constraints
            final newOffset = _currentOffset + details.focalPointDelta;
            _currentOffset = Offset(
              newOffset.dx.clamp(-100.0, 100.0),
              newOffset.dy.clamp(-100.0, 100.0),
            );
          });
        },
        onScaleEnd: (details) {
          widget.onImagePositionChanged?.call(_currentScale, _currentOffset);
        },
        child: Transform.scale(
          scale: _currentScale,
          child: Transform.translate(
            offset: _currentOffset,
            child: imageWidget,
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultBackground() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade400, Colors.purple.shade400],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }

  /// Build error background when image fails to load
  Widget _buildErrorBackground() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.grey.shade300,
      child: const Icon(Icons.error_outline, color: Colors.grey, size: 48),
    );
  }

  /// Build blur overlay
  Widget _buildBlurOverlay() {
    return BackdropFilter(
      filter: ImageFilter.blur(
        sigmaX: widget.customizationState.blurIntensity,
        sigmaY: widget.customizationState.blurIntensity,
      ),
      child: Container(color: Colors.transparent),
    );
  }

  /// Build card content overlay (chip, number, name, etc.)
  Widget _buildCardContent() {
    return Positioned.fill(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row with chip and contactless icon
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Chip
                Container(
                  width: 40,
                  height: 30,
                  decoration: BoxDecoration(
                    color: Colors.amber.shade600,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade700,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                // Contactless icon
                Icon(
                  Icons.wifi,
                  color: Colors.white.withValues(alpha: 0.9),
                  size: 24,
                ),
              ],
            ),

            const Spacer(),

            // Card number
            Text(
              '•••• •••• •••• 1234',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 18,
                fontWeight: FontWeight.w500,
                letterSpacing: 2,
              ),
            ),

            const SizedBox(height: 16),

            // Bottom row with name and expiry
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CARD HOLDER',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'JOHN DOE',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'EXPIRES',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '12/25',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
