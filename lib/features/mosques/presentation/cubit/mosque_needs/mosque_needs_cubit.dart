import '../../../../../core/diagnostics/app_diagnostics.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/mosque_needs_repository.dart';
import 'mosque_needs_state.dart';

class MosqueNeedsCubit extends Cubit<MosqueNeedsState> {
  MosqueNeedsCubit(this.repository) : super(const MosqueNeedsInitial());

  final MosqueNeedsRepository repository;

  int _revision = 0;
  String? _mosqueId;

  Future<void> loadNeeds(String mosqueId) async {
    if (isClosed) return;

    _mosqueId = mosqueId;

    final revision = ++_revision;

    emit(const MosqueNeedsLoading());

    try {
      final result = await repository.getNeeds(mosqueId: mosqueId);

      if (isClosed || revision != _revision) return;

      emit(
        MosqueNeedsLoaded(
          items: result.items,
          total: result.total,
          page: result.page,
          totalPages: result.totalPages,
        ),
      );
    } catch (error) {
      logHandledError('Load mosque needs', error);
      if (isClosed || revision != _revision) return;

      emit(
        const MosqueNeedsError('تعذر تحميل احتياجات المسجد، حاول مرة أخرى.'),
      );
    }
  }

  Future<void> loadMore() async {
    final current = state;
    final mosqueId = _mosqueId;

    if (isClosed ||
        mosqueId == null ||
        current is! MosqueNeedsLoaded ||
        current.isLoadingMore ||
        !current.hasMore) {
      return;
    }

    final revision = _revision;

    emit(current.copyWith(isLoadingMore: true, loadMoreError: false));

    try {
      final nextPage = current.page + 1;

      final result = await repository.getNeeds(
        mosqueId: mosqueId,
        page: nextPage,
      );

      if (isClosed || revision != _revision) return;

      if (result.page != nextPage) {
        throw const FormatException('Invalid needs page');
      }

      final existingIds = current.items
          .map((item) => item['id']?.toString())
          .whereType<String>()
          .toSet();

      final newItems = result.items.where((item) {
        final id = item['id']?.toString();

        return id != null && id.isNotEmpty && existingIds.add(id);
      });

      emit(
        current.copyWith(
          items: List.unmodifiable([...current.items, ...newItems]),
          total: result.total,
          page: result.page,
          totalPages: result.totalPages,
          isLoadingMore: false,
          loadMoreError: false,
        ),
      );
    } catch (error) {
      logHandledError('Load more mosque needs', error);
      if (isClosed || revision != _revision) return;

      emit(current.copyWith(isLoadingMore: false, loadMoreError: true));
    }
  }

  Future<void> refresh() async {
    final mosqueId = _mosqueId;

    if (mosqueId == null || isClosed) return;

    await loadNeeds(mosqueId);
  }
}
