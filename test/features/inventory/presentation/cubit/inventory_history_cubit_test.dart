import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:mosque_care_app/core/network/api_client.dart';
import 'package:mosque_care_app/core/storage/token_storage.dart';
import 'package:mosque_care_app/features/inventory/data/repositories/inventory_repository.dart';
import 'package:mosque_care_app/features/inventory/domain/entities/inventory_page.dart';
import 'package:mosque_care_app/features/inventory/domain/entities/inventory_record.dart';
import 'package:mosque_care_app/features/inventory/presentation/cubit/inventory_history_cubit.dart';
import 'package:mosque_care_app/features/mosques/domain/entities/mosque.dart';

class _PendingInventoryRepository extends InventoryRepository {
  _PendingInventoryRepository() : super(ApiClient(TokenStorage()));

  final unfiltered = Completer<InventoryPage>();
  final filtered = Completer<InventoryPage>();

  @override
  Future<InventoryPage> getMyInventory({
    int page = 1,
    int perPage = 20,
    int? mosqueId,
  }) {
    expect(page, 1);
    if (mosqueId == null) return unfiltered.future;
    expect(mosqueId, 1486);
    return filtered.future;
  }
}

void main() {
  test('an older response cannot overwrite the selected mosque', () async {
    final repository = _PendingInventoryRepository();
    final cubit = InventoryHistoryCubit(repository);
    addTearDown(cubit.close);

    const mosque = Mosque(
      id: '1486',
      name: 'مسجد الاختبار',
      neighborhood: 'الحي',
    );

    final unfilteredLoad = cubit.refresh();
    final filteredLoad = cubit.filterByMosque(mosque);
    repository.filtered.complete(
      InventoryPage(
        items: const [
          InventoryRecord(
            id: 501,
            mosqueId: 1486,
            title: 'مصابيح',
            totalQuantity: 10,
            damagedQuantity: 2,
          ),
        ],
        page: 1,
        perPage: 20,
        total: 1,
      ),
    );
    await filteredLoad;

    repository.unfiltered.complete(
      InventoryPage(items: const [], page: 1, perPage: 20, total: 0),
    );
    await unfilteredLoad;

    expect(cubit.state.mosque, mosque);
    expect(cubit.state.result?.items.single.id, 501);
  });
}
