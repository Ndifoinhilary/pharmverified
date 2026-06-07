import '../../domain/entities/verification_result_entity.dart';

enum VerificationLoadState { idle, loading, success, failure }

class VerificationState {
  final VerificationLoadState loadState;
  final VerificationResultEntity? result;
  final String? errorMessage;

  const VerificationState({
    this.loadState = VerificationLoadState.idle,
    this.result,
    this.errorMessage,
  });

  bool get isIdle => loadState == VerificationLoadState.idle;
  bool get isLoading => loadState == VerificationLoadState.loading;
  bool get hasResult =>
      loadState == VerificationLoadState.success && result != null;
  bool get hasError => loadState == VerificationLoadState.failure;

  VerificationState copyWith({
    VerificationLoadState? loadState,
    VerificationResultEntity? result,
    String? errorMessage,
  }) {
    return VerificationState(
      loadState: loadState ?? this.loadState,
      result: result ?? this.result,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  VerificationState reset() => const VerificationState();
}
