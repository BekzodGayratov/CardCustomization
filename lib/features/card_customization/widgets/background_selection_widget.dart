import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import '../models/models.dart';

class BackgroundSelectionWidget extends StatefulWidget {
  final CardBackground currentBackground;
  final VoidCallback? onSelectImage;
  final Function(Color color)? onColorSelected;
  final Function(List<Color> colors, Alignment begin, Alignment end)?
  onGradientSelected;
  final List<PredefinedImage> predefinedImages;
  final Function(PredefinedImage image)? onPredefinedImageSelected;

  const BackgroundSelectionWidget({
    super.key,
    required this.currentBackground,
    this.onSelectImage,
    this.onColorSelected,
    this.onGradientSelected,
    required this.predefinedImages,
    this.onPredefinedImageSelected,
  });

  @override
  State<BackgroundSelectionWidget> createState() =>
      _BackgroundSelectionWidgetState();
}

class _BackgroundSelectionWidgetState extends State<BackgroundSelectionWidget> {
  Color _selectedColor = Colors.blue;
  List<Color> _gradientColors = [Colors.blue, Colors.purple];
  Alignment _gradientBegin = Alignment.topLeft;
  Alignment _gradientEnd = Alignment.bottomRight;

  @override
  void initState() {
    super.initState();
    _initializeFromCurrentBackground();
  }

  void _initializeFromCurrentBackground() {
    final background = widget.currentBackground;

    if (background.type == BackgroundType.color && background.color != null) {
      _selectedColor = background.color!;
    } else if (background.type == BackgroundType.gradient &&
        background.gradientColors != null) {
      _gradientColors = List.from(background.gradientColors!);
      _gradientBegin = background.gradientBegin ?? Alignment.topLeft;
      _gradientEnd = background.gradientEnd ?? Alignment.bottomRight;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBackgroundTypeButtons(),

        const SizedBox(height: 24),

        if (widget.predefinedImages.isNotEmpty) ...[
          _buildPredefinedImagesSection(),
        ],
      ],
    );
  }

  Widget _buildBackgroundTypeButtons() {
    return Row(
      children: [
        Expanded(
          child: _buildTypeButton(
            icon: Icons.image,
            label: 'Choose Image',
            isSelected: widget.currentBackground.type == BackgroundType.image,
            onTap: widget.onSelectImage,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildTypeButton(
            icon: Icons.palette,
            label: 'Choose Color',
            isSelected: widget.currentBackground.type == BackgroundType.color,
            onTap: _showColorPicker,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildTypeButton(
            icon: Icons.gradient,
            label: 'Gradient',
            isSelected:
                widget.currentBackground.type == BackgroundType.gradient,
            onTap: _showGradientPicker,
          ),
        ),
      ],
    );
  }

  Widget _buildTypeButton({
    required IconData icon,
    required String label,
    required bool isSelected,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.shade50 : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.blue : Colors.grey.shade600,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.blue : Colors.grey.shade600,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPredefinedImagesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Default Backgrounds',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 80,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: widget.predefinedImages.length,
            itemBuilder: (context, index) {
              final image = widget.predefinedImages[index];
              final isSelected = _isImageSelected(image);

              return Padding(
                padding: EdgeInsets.only(
                  right: index < widget.predefinedImages.length - 1 ? 12 : 0,
                ),
                child: GestureDetector(
                  onTap: () => widget.onPredefinedImageSelected?.call(image),
                  child: Container(
                    width: 120,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? Colors.blue : Colors.grey.shade300,
                        width: isSelected ? 3 : 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: _buildImageWidget(image),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showColorPicker() {
    showDialog(
      context: context,
      builder: (context) {
        Color tempColor = _selectedColor;

        return AlertDialog(
          title: const Text('Choose Color'),
          contentPadding: const EdgeInsets.all(16),
          content: SizedBox(
            width: 280,
            height: 350,
            child: ClipRect(
              child: OverflowBox(
                maxWidth: 280,
                maxHeight: 350,
                child: SingleChildScrollView(
                  child: ColorPicker(
                    pickerColor: _selectedColor,
                    onColorChanged: (color) {
                      tempColor = color;
                    },
                    pickerAreaHeightPercent: 0.7,
                    enableAlpha: false,
                    displayThumbColor: false,
                    labelTypes: const [],
                    portraitOnly: true,
                    hexInputBar: false,
                  ),
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedColor = tempColor;
                });
                widget.onColorSelected?.call(tempColor);
                Navigator.of(context).pop();
              },
              child: const Text('Select'),
            ),
          ],
        );
      },
    );
  }

  void _showGradientPicker() {
    showDialog(
      context: context,
      builder: (context) {
        List<Color> tempColors = List.from(_gradientColors);
        Alignment tempBegin = _gradientBegin;
        Alignment tempEnd = _gradientEnd;

        return AlertDialog(
          title: const Text('Choose Gradient'),
          contentPadding: const EdgeInsets.all(16),
          content: SizedBox(
            width: 280,
            height: 500,
            child: ClipRect(
              child: OverflowBox(
                maxWidth: 280,
                maxHeight: 500,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Start Color'),
                      ColorPicker(
                        pickerColor: tempColors[0],
                        onColorChanged: (color) {
                          tempColors[0] = color;
                        },
                        pickerAreaHeightPercent: 0.5,
                        enableAlpha: false,
                        displayThumbColor: false,
                        labelTypes: const [],
                        portraitOnly: true,
                        hexInputBar: false,
                      ),
                      const SizedBox(height: 16),

                      const Text('End Color'),
                      ColorPicker(
                        pickerColor: tempColors[1],
                        onColorChanged: (color) {
                          tempColors[1] = color;
                        },
                        pickerAreaHeightPercent: 0.5,
                        enableAlpha: false,
                        displayThumbColor: false,
                        labelTypes: const [],
                        portraitOnly: true,
                        hexInputBar: false,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _gradientColors = tempColors;
                  _gradientBegin = tempBegin;
                  _gradientEnd = tempEnd;
                });
                widget.onGradientSelected?.call(tempColors, tempBegin, tempEnd);
                Navigator.of(context).pop();
              },
              child: const Text('Select'),
            ),
          ],
        );
      },
    );
  }

  bool _isImageSelected(PredefinedImage image) {
    if (image.isNetworkImage) {
      return widget.currentBackground.networkImageUrl == image.networkUrl;
    } else {
      return widget.currentBackground.assetImagePath == image.assetPath;
    }
  }

  Widget _buildImageWidget(PredefinedImage image) {
    if (image.isNetworkImage) {
      return Image.network(
        image.networkUrl!,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            color: Colors.grey.shade200,
            child: Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                    : null,
                strokeWidth: 2,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey.shade200,
            child: const Icon(Icons.image_not_supported, color: Colors.grey),
          );
        },
      );
    } else {
      return Image.asset(
        image.assetPath!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey.shade200,
            child: const Icon(Icons.image_not_supported, color: Colors.grey),
          );
        },
      );
    }
  }
}
