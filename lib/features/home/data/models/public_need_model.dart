import '../../domain/entities/public_need.dart';

class PublicNeedModel extends PublicNeed {
  const PublicNeedModel({
    required super.id,
    required super.name,
    required super.mosqueId,
    required super.mosqueName,
    required super.category,
    required super.group,
    required super.itemKey,
    required super.status,
    required super.priority,
    required super.statusLabel,
    required super.priorityLabel,
    required super.notes,
    super.photoUrl,
  });

  factory PublicNeedModel.fromJson(Map<String, dynamic> json) {
    String readString(String key) {
      return json[key]?.toString().trim() ?? '';
    }

    int readId(String key) {
      final value = int.tryParse(readString(key));

      if (value == null || value <= 0) {
        throw FormatException('Invalid need field: $key');
      }

      return value;
    }

    final photo = json['photo'];
    String? photoUrl;

    if (photo is Map) {
      final value = photo['url']?.toString().trim();

      if (value != null && value.isNotEmpty) {
        final uri = Uri.tryParse(value);

        if (uri != null && uri.scheme == 'https' && uri.host.isNotEmpty) {
          photoUrl = value;
        }
      }
    }

    return PublicNeedModel(
      id: readId('id'),
      name: readString('name'),
      mosqueId: readId('mosque_id'),
      mosqueName: readString('mosque_name'),
      category: readString('category'),
      group: readString('group'),
      itemKey: readString('item_key'),
      status: readString('status'),
      priority: readString('admin_priority'),
      statusLabel: readString('status_label'),
      priorityLabel: readString('admin_priority_label'),
      notes: readString('notes'),
      photoUrl: photoUrl,
    );
  }
}
