import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../mosques/domain/entities/mosque.dart';
import '../../data/repositories/inventory_repository.dart';
import '../../domain/entities/inventory_page.dart';
import 'inventory_read_error.dart';

class InventoryHistoryState {
  const InventoryHistoryState({
    this.mosque,
    this.page = 1,
    this.result,
    this.error,
  });

  final Mosque? mosque;
  final int page;
  final InventoryPage? result;
  final String? error;
}

class InventoryHistoryCubit extends Cubit<InventoryHistoryState> {
  InventoryHistoryCubit(this._repository, {Mosque? mosque})
    : super(InventoryHistoryState(mosque: mosque));

  final InventoryRepository _repository;
  int _request = 0;

  Future<void> refresh() => _load(state.mosque, state.page);

  Future<void> openPage(int page) => _load(state.mosque, page);

  Future<void> filterByMosque(Mosque? mosque) => _load(mosque, 1);

  Future<void> _load(Mosque? mosque, int page) async {
    if (isClosed) return;
    final request = ++_request;
    emit(InventoryHistoryState(mosque: mosque, page: page));

    try {
      final result = await _repository.getMyInventory(
        page: page,
        mosqueId: mosque == null ? null : int.parse(mosque.id),
      );
      if (isClosed || request != _request) return;
      emit(InventoryHistoryState(mosque: mosque, page: page, result: result));
    } catch (error) {
      if (isClosed || request != _request) return;
      emit(
        InventoryHistoryState(
          mosque: mosque,
          page: page,
          error: inventoryReadError(error),
        ),
      );
    }
  }
}
