import 'package:flutter_test/flutter_test.dart';
import 'package:mosque_care_app/features/home/domain/entities/public_need.dart';
import 'package:mosque_care_app/features/home/domain/services/public_need_category_mapper.dart';

PublicNeed createNeed({
  int id = 1,
  String category = 'maintenance',
  String group = 'electrical',
  String status = 'under_review',
  String priority = 'high',
}) {
  return PublicNeed(
    id: id,
    name: 'Test Need',
    mosqueId: 989,
    mosqueName: 'جامع الريف',
    category: category,
    group: group,
    itemKey: 'test',
    status: status,
    priority: priority,
    statusLabel: '',
    priorityLabel: '',
    notes: '',
  );
}

void main() {
  group('PublicNeedCategoryMapper', () {
    test('maps electrical needs correctly', () {
      final need = createNeed();

      expect(PublicNeedCategoryMapper.matches(need, 'electrical'), isTrue);
    });

    test('does not mix electrical and HVAC needs', () {
      final need = createNeed(group: 'hvac');

      expect(PublicNeedCategoryMapper.matches(need, 'electrical'), isFalse);

      expect(
        PublicNeedCategoryMapper.matches(need, 'air_conditioning'),
        isTrue,
      );
    });

    test('excludes completed needs from high priority', () {
      final need = createNeed(status: 'completed');

      expect(need.isHighPriority, isFalse);
    });

    test('includes active high priority needs only', () {
      final needs = [
        createNeed(id: 1),
        createNeed(id: 2, status: 'in_progress'),
        createNeed(id: 3, status: 'completed'),
        createNeed(id: 4, priority: 'medium'),
      ];

      expect(PublicNeedCategoryMapper.priorityCount(needs, 'electrical'), 2);
    });

    test('calculates actual completion progress', () {
      final needs = [
        createNeed(id: 1),
        createNeed(id: 2, status: 'completed'),
        createNeed(id: 3, status: 'completed'),
        createNeed(id: 4),
      ];

      expect(PublicNeedCategoryMapper.progress(needs, 'electrical'), 0.5);
    });

    test('returns null when no needs exist', () {
      expect(PublicNeedCategoryMapper.progress([], 'electrical'), isNull);
    });

    test('returns zero when no needs are completed', () {
      expect(
        PublicNeedCategoryMapper.progress([createNeed()], 'electrical'),
        0.0,
      );
    });

    test('returns one when all needs are completed', () {
      expect(
        PublicNeedCategoryMapper.progress([
          createNeed(status: 'completed'),
        ], 'electrical'),
        1.0,
      );
    });

    test('does not guess unsupported category mappings', () {
      expect(PublicNeedCategoryMapper.isSupported('water'), isFalse);

      expect(PublicNeedCategoryMapper.isSupported('outdoor'), isFalse);
    });
  });
}
