import 'inventory_record.dart';

class InventoryPage {
  InventoryPage({
    required List<InventoryRecord> items,
    required this.page,
    required this.perPage,
    required this.total,
  }) : items = List.unmodifiable(items);

  final List<InventoryRecord> items;
  final int page;
  final int perPage;
  final int total;

  bool get hasNext => page * perPage < total;
}
