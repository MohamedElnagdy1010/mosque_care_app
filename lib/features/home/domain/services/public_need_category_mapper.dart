import '../entities/public_need.dart';

class PublicNeedCategoryMapper {
  const PublicNeedCategoryMapper._();

  static const _mapping = <String, (String, String?)>{
    'air_conditioning': ('maintenance', 'hvac'),
    'electrical': ('maintenance', 'electrical'),
    'plumbing': ('maintenance', 'plumbing'),
    'doors_windows': ('maintenance', 'doorsWindows'),
    'renovation': ('maintenance', 'paintingRestoration'),
    'carpets': ('furnishing', null),
    'audio': ('audio', null),
    'cleaning': ('cleaning', null),
  };

  static bool isSupported(String categoryId) {
    return _mapping.containsKey(categoryId);
  }

  static bool matches(PublicNeed need, String categoryId) {
    final mapping = _mapping[categoryId];

    if (mapping == null) return false;

    return need.category == mapping.$1 &&
        (mapping.$2 == null || need.group == mapping.$2);
  }

  static List<PublicNeed> filter(List<PublicNeed> needs, String categoryId) {
    return needs.where((need) => matches(need, categoryId)).toList();
  }

  static int priorityCount(List<PublicNeed> needs, String categoryId) {
    return filter(
      needs,
      categoryId,
    ).where((need) => need.isHighPriority).length;
  }

  static double? progress(List<PublicNeed> needs, String categoryId) {
    final categoryNeeds = filter(
      needs,
      categoryId,
    ).where((need) => need.isActive || need.isCompleted).toList();

    if (categoryNeeds.isEmpty) return null;

    final completed = categoryNeeds.where((need) => need.isCompleted).length;

    return completed / categoryNeeds.length;
  }
}
