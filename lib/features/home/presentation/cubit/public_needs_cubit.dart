import '../../../../core/diagnostics/app_diagnostics.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/public_needs_repository.dart';
import 'public_needs_state.dart';

class PublicNeedsCubit extends Cubit<PublicNeedsState> {
  PublicNeedsCubit(this._repository) : super(const PublicNeedsState());

  final PublicNeedsRepository _repository;

  Future<void> loadNeeds() async {
    if (isClosed || state.status == PublicNeedsStatus.loading) {
      return;
    }

    final previousNeeds = state.needs;

    emit(
      PublicNeedsState(status: PublicNeedsStatus.loading, needs: previousNeeds),
    );

    try {
      final needs = await _repository.getAllNeeds();

      if (isClosed) return;

      emit(PublicNeedsState(status: PublicNeedsStatus.success, needs: needs));
    } catch (error) {
      logHandledError('Load public needs', error);
      if (isClosed) return;

      emit(
        PublicNeedsState(
          status: PublicNeedsStatus.failure,
          needs: previousNeeds,
          errorMessage: 'تعذر تحميل الاحتياجات.',
        ),
      );
    }
  }

  Future<void> refresh() => loadNeeds();
}
