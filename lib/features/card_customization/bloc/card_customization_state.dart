import '../models/models.dart';

abstract class CardCustomizationBlocState {
  const CardCustomizationBlocState();
}

class CardCustomizationInitial extends CardCustomizationBlocState {
  const CardCustomizationInitial();
}

class CardCustomizationLoading extends CardCustomizationBlocState {
  const CardCustomizationLoading();
}

class CardCustomizationLoaded extends CardCustomizationBlocState {
  final CardCustomizationState customizationState;

  const CardCustomizationLoaded(this.customizationState);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is CardCustomizationLoaded &&
        other.customizationState == customizationState;
  }

  @override
  int get hashCode => customizationState.hashCode;
}

class CardCustomizationError extends CardCustomizationBlocState {
  final String message;
  final CardCustomizationState? previousState;

  const CardCustomizationError(this.message, [this.previousState]);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is CardCustomizationError &&
        other.message == message &&
        other.previousState == previousState;
  }

  @override
  int get hashCode => Object.hash(message, previousState);
}

class CardCustomizationSaving extends CardCustomizationBlocState {
  final CardCustomizationState customizationState;

  const CardCustomizationSaving(this.customizationState);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is CardCustomizationSaving &&
        other.customizationState == customizationState;
  }

  @override
  int get hashCode => customizationState.hashCode;
}

class CardCustomizationSaved extends CardCustomizationBlocState {
  final CardCustomizationState customizationState;
  final String message;

  const CardCustomizationSaved(this.customizationState, this.message);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is CardCustomizationSaved &&
        other.customizationState == customizationState &&
        other.message == message;
  }

  @override
  int get hashCode => Object.hash(customizationState, message);
}
