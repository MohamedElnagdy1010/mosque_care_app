import '../../domain/entities/inventory_page.dart';
import '../../domain/entities/inventory_record.dart';

class InventoryRecordModel {
  const InventoryRecordModel._();

  // v1.11 documents the query but has no saved GET response. Use the
  // /requests page structure and the inventory fields shown in the collection.
  static InventoryPage parsePage(
    Map<String, dynamic> json, {
    required int perPage,
  }) {
    final rawItems = json['items'];
    final page = _readInt(json['page']);
    final total = _readInt(json['total']);

    if (rawItems is! List ||
        page == null ||
        page < 1 ||
        total == null ||
        total < rawItems.length ||
        rawItems.length > perPage) {
      throw const FormatException('استجابة سجل التوثيقات غير صالحة.');
    }

    final items = rawItems.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('بيانات أحد التوثيقات غير صالحة.');
      }
      return parseRecord(item);
    }).toList();

    return InventoryPage(
      items: items,
      page: page,
      perPage: perPage,
      total: total,
    );
  }

  static InventoryRecord parseRecord(Map<String, dynamic> json) {
    final id = _readInt(json['id']);
    final mosqueId = _readInt(json['mosque_id']);
    final title = _readText(json['item_title']);
    final total = _readInt(json['qty_total']);
    final damaged = _readInt(json['qty_damaged']);

    if (id == null ||
        id < 1 ||
        mosqueId == null ||
        mosqueId < 1 ||
        title.isEmpty ||
        total == null ||
        total < 1 ||
        damaged == null ||
        damaged < 0 ||
        damaged > total) {
      throw const FormatException('بيانات التوثيق غير صالحة.');
    }

    final submissionId = _readInt(json['submission_id']);
    return InventoryRecord(
      id: id,
      mosqueId: mosqueId,
      mosqueName: _readText(json['mosque_name']),
      title: title,
      totalQuantity: total,
      damagedQuantity: damaged,
      notes: _readText(json['notes']),
      createdAt: DateTime.tryParse(_readText(json['created_at'])),
      photoUrls: _readPhotoUrls(json),
      submissionId: submissionId != null && submissionId > 0
          ? submissionId
          : null,
    );
  }

  static List<String> _readPhotoUrls(Map<String, dynamic> json) {
    final gallery = json['photos'];
    final urls = <String>{};
    if (gallery is List) {
      for (final photo in gallery.whereType<Map>()) {
        final url = _httpsUrl(photo['url']);
        if (url != null) urls.add(url);
      }
    }

    if (urls.isEmpty) {
      final legacy = json['photo'];
      final url =
          _httpsUrl(legacy is Map ? legacy['url'] : null) ??
          _httpsUrl(json['photo_url']);
      if (url != null) urls.add(url);
    }

    return List.unmodifiable(urls);
  }

  static String? _httpsUrl(Object? value) {
    final uri = Uri.tryParse(_readText(value));
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty
        ? uri.toString()
        : null;
  }

  static int? _readInt(Object? value) => int.tryParse(value.toString());

  static String _readText(Object? value) => value is String ? value.trim() : '';
}
