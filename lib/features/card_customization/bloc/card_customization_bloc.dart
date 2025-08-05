import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/models.dart';
import '../services/services.dart';
import 'card_customization_event.dart';
import 'card_customization_state.dart' as bloc_state;

class CardCustomizationBloc
    extends
        Bloc<CardCustomizationEvent, bloc_state.CardCustomizationBlocState> {
  final ImageService _imageService;
  final ApiService _apiService;
  final PredefinedImageService _predefinedImageService;

  CardCustomizationBloc({
    required ImageService imageService,
    required ApiService apiService,
    required PredefinedImageService predefinedImageService,
  }) : _imageService = imageService,
       _apiService = apiService,
       _predefinedImageService = predefinedImageService,
       super(const bloc_state.CardCustomizationInitial()) {
    on<InitializeCard>(_onInitializeCard);
    on<SelectColorBackground>(_onSelectColorBackground);
    on<SelectGradientBackground>(_onSelectGradientBackground);
    on<SelectImageFromGallery>(_onSelectImageFromGallery);
    on<SelectPredefinedImage>(_onSelectPredefinedImage);
    on<UpdateImagePosition>(_onUpdateImagePosition);
    on<UpdateBlurIntensity>(_onUpdateBlurIntensity);
    on<ClearBackground>(_onClearBackground);
    on<SaveCustomization>(_onSaveCustomization);
    on<ClearError>(_onClearError);
    on<ClearSuccess>(_onClearSuccess);
    on<ResetCustomization>(_onResetCustomization);
  }

  CardCustomizationState get _currentCustomizationState {
    final currentState = state;
    if (currentState is bloc_state.CardCustomizationLoaded) {
      return currentState.customizationState;
    } else if (currentState is bloc_state.CardCustomizationSaving) {
      return currentState.customizationState;
    } else if (currentState is bloc_state.CardCustomizationSaved) {
      return currentState.customizationState;
    }
    return const CardCustomizationState();
  }

  Future<void> _onInitializeCard(
    InitializeCard event,
    Emitter<bloc_state.CardCustomizationBlocState> emit,
  ) async {
    try {
      emit(const bloc_state.CardCustomizationLoading());

      final predefinedImages = _predefinedImageService.getPredefinedImages();
      if (predefinedImages.isNotEmpty) {
        final random = Random();
        final randomImage =
            predefinedImages[random.nextInt(predefinedImages.length)];

        final background = randomImage.isNetworkImage
            ? CardBackground.networkImage(networkUrl: randomImage.networkUrl!)
            : CardBackground.assetImage(assetPath: randomImage.assetPath!);
        final customizationState = const CardCustomizationState().copyWith(
          background: background,
        );

        emit(bloc_state.CardCustomizationLoaded(customizationState));
      } else {
        emit(
          bloc_state.CardCustomizationLoaded(const CardCustomizationState()),
        );
      }
    } catch (e) {
      emit(
        bloc_state.CardCustomizationError(
          'Failed to initialize card: ${e.toString()}',
        ),
      );
    }
  }

  void _onSelectColorBackground(
    SelectColorBackground event,
    Emitter<bloc_state.CardCustomizationBlocState> emit,
  ) {
    final currentState = _currentCustomizationState;
    final background = CardBackground.color(event.color);
    final newState = currentState.copyWith(
      background: background,
      clearError: true,
      clearSuccess: true,
    );
    emit(bloc_state.CardCustomizationLoaded(newState));
  }

  void _onSelectGradientBackground(
    SelectGradientBackground event,
    Emitter<bloc_state.CardCustomizationBlocState> emit,
  ) {
    final currentState = _currentCustomizationState;
    final background = CardBackground.gradient(
      colors: event.colors,
      stops: event.stops,
      begin: event.begin,
      end: event.end,
    );
    final newState = currentState.copyWith(
      background: background,
      clearError: true,
      clearSuccess: true,
    );
    emit(bloc_state.CardCustomizationLoaded(newState));
  }

  Future<void> _onSelectImageFromGallery(
    SelectImageFromGallery event,
    Emitter<bloc_state.CardCustomizationBlocState> emit,
  ) async {
    try {
      final imageFile = await _imageService.pickImageFromGallery();
      if (imageFile != null) {
        final currentState = _currentCustomizationState;
        final background = CardBackground.imageFile(imageFile: imageFile);
        final newState = currentState.copyWith(
          background: background,
          clearError: true,
          clearSuccess: true,
        );
        emit(bloc_state.CardCustomizationLoaded(newState));
      }
    } catch (e) {
      emit(
        bloc_state.CardCustomizationError(
          'Failed to select image: ${e.toString()}',
          _currentCustomizationState,
        ),
      );
    }
  }

  void _onSelectPredefinedImage(
    SelectPredefinedImage event,
    Emitter<bloc_state.CardCustomizationBlocState> emit,
  ) {
    final currentState = _currentCustomizationState;
    final background = event.image.isNetworkImage
        ? CardBackground.networkImage(networkUrl: event.image.networkUrl!)
        : CardBackground.assetImage(assetPath: event.image.assetPath!);
    final newState = currentState.copyWith(
      background: background,
      clearError: true,
      clearSuccess: true,
    );
    emit(bloc_state.CardCustomizationLoaded(newState));
  }

  void _onUpdateImagePosition(
    UpdateImagePosition event,
    Emitter<bloc_state.CardCustomizationBlocState> emit,
  ) {
    final currentState = _currentCustomizationState;
    if (currentState.background.type == BackgroundType.image) {
      final updatedBackground = currentState.background.copyWith(
        imageScale: event.scale,
        imageOffset: event.offset,
      );
      final newState = currentState.copyWith(background: updatedBackground);
      emit(bloc_state.CardCustomizationLoaded(newState));
    }
  }

  void _onUpdateBlurIntensity(
    UpdateBlurIntensity event,
    Emitter<bloc_state.CardCustomizationBlocState> emit,
  ) {
    final currentState = _currentCustomizationState;
    final newState = currentState.copyWith(
      blurIntensity: event.intensity.clamp(0.0, 10.0),
      clearError: true,
      clearSuccess: true,
    );
    emit(bloc_state.CardCustomizationLoaded(newState));
  }

  void _onClearBackground(
    ClearBackground event,
    Emitter<bloc_state.CardCustomizationBlocState> emit,
  ) {
    final currentState = _currentCustomizationState;
    final newState = currentState.copyWith(
      background: const CardBackground(),
      clearError: true,
      clearSuccess: true,
    );
    emit(bloc_state.CardCustomizationLoaded(newState));
  }

  Future<void> _onSaveCustomization(
    SaveCustomization event,
    Emitter<bloc_state.CardCustomizationBlocState> emit,
  ) async {
    final currentState = _currentCustomizationState;

    try {
      emit(
        bloc_state.CardCustomizationSaving(
          currentState.copyWith(isSaving: true),
        ),
      );

      final response = await _apiService.saveCustomization(currentState);

      if (response.success) {
        final savedState = currentState.copyWith(
          isSaving: false,
          successMessage: response.message,
          clearError: true,
        );
        emit(bloc_state.CardCustomizationSaved(savedState, response.message));
      } else {
        final errorState = currentState.copyWith(
          isSaving: false,
          errorMessage: response.error ?? 'Failed to save customization',
          clearSuccess: true,
        );
        emit(bloc_state.CardCustomizationLoaded(errorState));
      }
    } catch (e) {
      final errorState = currentState.copyWith(
        isSaving: false,
        errorMessage: 'Failed to save customization: ${e.toString()}',
        clearSuccess: true,
      );
      emit(bloc_state.CardCustomizationLoaded(errorState));
    }
  }

  void _onClearError(
    ClearError event,
    Emitter<bloc_state.CardCustomizationBlocState> emit,
  ) {
    final currentState = _currentCustomizationState;
    final newState = currentState.copyWith(clearError: true);
    emit(bloc_state.CardCustomizationLoaded(newState));
  }

  void _onClearSuccess(
    ClearSuccess event,
    Emitter<bloc_state.CardCustomizationBlocState> emit,
  ) {
    final currentState = _currentCustomizationState;
    final newState = currentState.copyWith(clearSuccess: true);
    emit(bloc_state.CardCustomizationLoaded(newState));
  }

  void _onResetCustomization(
    ResetCustomization event,
    Emitter<bloc_state.CardCustomizationBlocState> emit,
  ) {
    emit(bloc_state.CardCustomizationLoaded(const CardCustomizationState()));
  }
}
