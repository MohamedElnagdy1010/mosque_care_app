import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/inventory_repository.dart';
import '../../domain/entities/inventory_record.dart';
import 'inventory_read_error.dart';

sealed class InventoryDetailsState {
  const InventoryDetailsState();
}

class InventoryDetailsLoading extends InventoryDetailsState {
  const InventoryDetailsLoading();
}

class InventoryDetailsLoaded extends InventoryDetailsState {
  const InventoryDetailsLoaded(this.record);

  final InventoryRecord record;
}

class InventoryDetailsFailed extends InventoryDetailsState {
  const InventoryDetailsFailed(this.message);

  final String message;
}

class InventoryDetailsCubit extends Cubit<InventoryDetailsState> {
  InventoryDetailsCubit(this._repository, this._id)
    : super(const InventoryDetailsLoading());

  final InventoryRepository _repository;
  final int _id;

  Future<void> load() async {
    if (isClosed) return;
    emit(const InventoryDetailsLoading());

    try {
      final record = await _repository.getInventoryDetails(_id);
      if (isClosed) return;
      emit(InventoryDetailsLoaded(record));
    } catch (error) {
      if (isClosed) return;
      emit(InventoryDetailsFailed(inventoryReadError(error)));
    }
  }
}
