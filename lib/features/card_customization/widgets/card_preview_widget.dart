import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/models.dart';

class CardPreviewWidget extends StatefulWidget {
  final CardCustomizationState customizationState;
  final Function(double scale, Offset offset)? onImagePositionChanged;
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
            _buildBackground(),
            if (widget.customizationState.blurIntensity > 0)
              _buildBlurOverlay(),
            _buildCardContent(),
          ],
        ),
      ),
    );
  }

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

  Widget _buildColorBackground(Color color) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: color,
    );
  }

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
        onScaleStart: (details) {},
        onScaleUpdate: (details) {
          setState(() {
            _currentScale = (_currentScale * details.scale).clamp(0.5, 3.0);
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

  Widget _buildErrorBackground() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.grey.shade300,
      child: const Icon(Icons.error_outline, color: Colors.grey, size: 48),
    );
  }

  Widget _buildBlurOverlay() {
    return BackdropFilter(
      filter: ImageFilter.blur(
        sigmaX: widget.customizationState.blurIntensity,
        sigmaY: widget.customizationState.blurIntensity,
      ),
      child: Container(color: Colors.transparent),
    );
  }

  Widget _buildCardContent() {
    return Positioned.fill(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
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
                Icon(
                  Icons.wifi,
                  color: Colors.white.withValues(alpha: 0.9),
                  size: 24,
                ),
              ],
            ),

            const Spacer(),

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
