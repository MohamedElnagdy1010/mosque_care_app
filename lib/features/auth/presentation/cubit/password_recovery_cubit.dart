import '../../../../core/diagnostics/app_diagnostics.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/auth_repository.dart';
import 'password_recovery_state.dart';

class PasswordRecoveryCubit extends Cubit<PasswordRecoveryState> {
  PasswordRecoveryCubit(this._repository)
    : super(const PasswordRecoveryState());

  final AuthRepository _repository;

  Future<void> forgotPassword(String userLogin) async {
    if (isClosed ||
        state.status == PasswordRecoveryStatus.loading ||
        state.status == PasswordRecoveryStatus.success) {
      return;
    }

    final login = userLogin.trim();

    if (login.isEmpty) {
      emit(
        const PasswordRecoveryState(
          status: PasswordRecoveryStatus.failure,
          message: 'يرجى إدخال اسم المستخدم.',
        ),
      );
      return;
    }

    emit(const PasswordRecoveryState(status: PasswordRecoveryStatus.loading));

    try {
      await _repository.forgotPassword(userLogin: login);

      if (isClosed) return;

      emit(
        const PasswordRecoveryState(
          status: PasswordRecoveryStatus.success,
          message: 'إذا كان الحساب موجودًا، ستصلك رسالة فيها رابط استعادة كلمة المرور.',
        ),
      );
    } catch (error) {
      logHandledError('Send recovery code', error);
      if (isClosed) return;

      emit(
        const PasswordRecoveryState(
          status: PasswordRecoveryStatus.failure,
          message: 'تعذر إرسال الطلب. يرجى المحاولة مرة أخرى لاحقًا.',
        ),
      );
    }
  }
}
