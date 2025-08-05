import 'card_background.dart';

class CardCustomizationState {
  final CardBackground background;
  final double blurIntensity;
  final bool isSaving;
  final String? errorMessage;
  final String? successMessage;

  const CardCustomizationState({
    this.background = const CardBackground(),
    this.blurIntensity = 0.0,
    this.isSaving = false,
    this.errorMessage,
    this.successMessage,
  });

  CardCustomizationState copyWith({
    CardBackground? background,
    double? blurIntensity,
    bool? isSaving,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return CardCustomizationState(
      background: background ?? this.background,
      blurIntensity: blurIntensity ?? this.blurIntensity,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess
          ? null
          : (successMessage ?? this.successMessage),
    );
  }

  bool get hasCustomizations {
    return background.hasContent || blurIntensity > 0.0;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is CardCustomizationState &&
        other.background == background &&
        other.blurIntensity == blurIntensity &&
        other.isSaving == isSaving &&
        other.errorMessage == errorMessage &&
        other.successMessage == successMessage;
  }

  @override
  int get hashCode {
    return Object.hash(
      background,
      blurIntensity,
      isSaving,
      errorMessage,
      successMessage,
    );
  }
}
