enum PasswordRecoveryStatus { initial, loading, success, failure }

class PasswordRecoveryState {
  const PasswordRecoveryState({
    this.status = PasswordRecoveryStatus.initial,
    this.message,
  });

  final PasswordRecoveryStatus status;
  final String? message;
}
