class InventoryRecord {
  const InventoryRecord({
    required this.id,
    required this.mosqueId,
    required this.title,
    required this.totalQuantity,
    required this.damagedQuantity,
    this.mosqueName = '',
    this.notes = '',
    this.createdAt,
    this.photoUrls = const [],
    this.submissionId,
  });

  final int id;
  final int mosqueId;
  final String mosqueName;
  final String title;
  final int totalQuantity;
  final int damagedQuantity;
  final String notes;
  final DateTime? createdAt;
  final List<String> photoUrls;
  final int? submissionId;

  int get healthyQuantity => totalQuantity - damagedQuantity;
}
