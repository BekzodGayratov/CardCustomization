import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/bloc.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';

class CardCustomizationPage extends StatelessWidget {
  const CardCustomizationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => CardCustomizationBloc(
            imageService: ImageService(),
            apiService: ApiService(imageService: ImageService()),
            predefinedImageService: PredefinedImageService(),
          )..add(const InitializeCard()),
        ),
      ],
      child: const CardCustomizationView(),
    );
  }
}

class CardCustomizationView extends StatefulWidget {
  const CardCustomizationView({super.key});

  @override
  State<CardCustomizationView> createState() => _CardCustomizationViewState();
}

class _CardCustomizationViewState extends State<CardCustomizationView> {
  final PredefinedImageService _predefinedImageService =
      PredefinedImageService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          'Customize Your Card',
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          IconButton(
            onPressed: () => _showResetDialog(context),
            icon: const Icon(Icons.refresh),
            tooltip: 'Reset',
          ),
        ],
      ),
      body: BlocConsumer<CardCustomizationBloc, CardCustomizationBlocState>(
        listener: (context, state) {
          if (state is CardCustomizationError) {
            _showErrorSnackBar(context, state.message);
          } else if (state is CardCustomizationSaved) {
            _showSuccessSnackBar(context, state.message);
          }
        },
        builder: (context, state) {
          if (state is CardCustomizationLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final customizationState = _getCustomizationState(state);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Center(
                  child: CardPreviewWidget(
                    customizationState: customizationState,
                    onImagePositionChanged: (scale, offset) {
                      context.read<CardCustomizationBloc>().add(
                        UpdateImagePosition(scale: scale, offset: offset),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 32),

                BackgroundSelectionWidget(
                  currentBackground: customizationState.background,
                  predefinedImages: _predefinedImageService
                      .getPredefinedImages(),
                  onSelectImage: () {
                    context.read<CardCustomizationBloc>().add(
                      const SelectImageFromGallery(),
                    );
                  },
                  onColorSelected: (color) {
                    context.read<CardCustomizationBloc>().add(
                      SelectColorBackground(color),
                    );
                  },
                  onGradientSelected: (colors, begin, end) {
                    context.read<CardCustomizationBloc>().add(
                      SelectGradientBackground(
                        colors: colors,
                        begin: begin,
                        end: end,
                      ),
                    );
                  },
                  onPredefinedImageSelected: (image) {
                    context.read<CardCustomizationBloc>().add(
                      SelectPredefinedImage(image),
                    );
                  },
                ),

                const SizedBox(height: 24),

                _buildBlurSlider(context, customizationState),

                const SizedBox(height: 32),

                _buildSaveButton(context, state),

                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBlurSlider(
    BuildContext context,
    CardCustomizationState customizationState,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Blur Effect: ${customizationState.blurIntensity.toStringAsFixed(1)}',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: Colors.blue,
            inactiveTrackColor: Colors.grey.shade300,
            thumbColor: Colors.blue,
            overlayColor: Colors.blue.withValues(alpha: 0.2),
            trackHeight: 4,
          ),
          child: Slider(
            value: customizationState.blurIntensity,
            min: 0.0,
            max: 10.0,
            divisions: 20,
            onChanged: (value) {
              context.read<CardCustomizationBloc>().add(
                UpdateBlurIntensity(value),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton(
    BuildContext context,
    CardCustomizationBlocState state,
  ) {
    final isLoading = state is CardCustomizationSaving;
    final customizationState = _getCustomizationState(state);
    final hasCustomizations = customizationState.hasCustomizations;

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: hasCustomizations && !isLoading
            ? () {
                context.read<CardCustomizationBloc>().add(
                  const SaveCustomization(),
                );
              }
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Text(
                'Save Card Design',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
      ),
    );
  }

  CardCustomizationState _getCustomizationState(
    CardCustomizationBlocState state,
  ) {
    if (state is CardCustomizationLoaded) {
      return state.customizationState;
    } else if (state is CardCustomizationSaving) {
      return state.customizationState;
    } else if (state is CardCustomizationSaved) {
      return state.customizationState;
    }
    return const CardCustomizationState();
  }

  void _showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Dismiss',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  void _showSuccessSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showResetDialog(BuildContext context) {
    final bloc = context.read<CardCustomizationBloc>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset Customization'),
        content: const Text(
          'Are you sure you want to reset all customizations? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              bloc.add(const ResetCustomization());
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Reset', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
