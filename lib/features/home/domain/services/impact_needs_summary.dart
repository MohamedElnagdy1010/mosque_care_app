import '../entities/public_need.dart';
import 'public_need_category_mapper.dart';

enum ImpactNeedStatus {
  underReview,
  inProgress,
  completed,
  other;

  static ImpactNeedStatus fromApi(String status) => switch (status) {
    'under_review' => underReview,
    'in_progress' => inProgress,
    'completed' => completed,
    _ => other,
  };
}

class ImpactNeedGroup {
  ImpactNeedGroup(this.label, Map<ImpactNeedStatus, int> counts)
    : counts = Map.unmodifiable(counts);

  final String label;
  final Map<ImpactNeedStatus, int> counts;

  int count(ImpactNeedStatus status) => counts[status] ?? 0;
  int get total => counts.values.fold(0, (sum, count) => sum + count);
}

class ImpactNeedsSummary {
  const ImpactNeedsSummary._(this.groups, this.totals, this.largestGroup);

  final List<ImpactNeedGroup> groups;
  final ImpactNeedGroup totals;
  final int largestGroup;

  static const _categories = {
    'air_conditioning': 'التكييف',
    'electrical': 'الكهرباء',
    'plumbing': 'السباكة',
    'audio': 'الصوتيات',
    'carpets': 'الفرش',
    'doors_windows': 'الأبواب والنوافذ',
    'renovation': 'الترميم',
    'cleaning': 'النظافة والتعطير',
  };

  factory ImpactNeedsSummary.fromNeeds(Iterable<PublicNeed> needs) {
    final groups = <String, Map<ImpactNeedStatus, int>>{};
    final totals = <ImpactNeedStatus, int>{};

    for (final need in needs) {
      final label = _labelFor(need);
      final status = ImpactNeedStatus.fromApi(need.status);
      final counts = groups.putIfAbsent(label, () => {});
      counts.update(status, (count) => count + 1, ifAbsent: () => 1);
      totals.update(status, (count) => count + 1, ifAbsent: () => 1);
    }

    final rows =
        groups.entries
            .map((entry) => ImpactNeedGroup(entry.key, entry.value))
            .toList()
          ..sort((a, b) {
            final byTotal = b.total.compareTo(a.total);
            return byTotal == 0 ? a.label.compareTo(b.label) : byTotal;
          });

    return ImpactNeedsSummary._(
      List.unmodifiable(rows),
      ImpactNeedGroup('الإجمالي', totals),
      rows.isEmpty ? 0 : rows.first.total,
    );
  }

  static String _labelFor(PublicNeed need) {
    for (final entry in _categories.entries) {
      if (PublicNeedCategoryMapper.matches(need, entry.key)) {
        return entry.value;
      }
    }
    return switch (need.category) {
      'maintenance' => 'صيانة أخرى',
      'water' => 'المياه',
      'facilities' => 'المرافق',
      _ => 'تصنيفات أخرى',
    };
  }
}
