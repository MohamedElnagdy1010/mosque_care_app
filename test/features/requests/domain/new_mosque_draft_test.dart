import 'package:flutter_test/flutter_test.dart';

import 'package:mosque_care_app/features/requests/domain/entities/new_mosque_draft.dart';
import 'package:mosque_care_app/features/requests/domain/entities/request_draft.dart';

void main() {
  const validMosque = NewMosqueDraft(
    name: 'مسجد تجريبي',
    type: 'مسجد',
    district: 'طويق',
    latitude: 24.4686,
    longitude: 46.2736,
    imamName: 'إمام تجريبي',
    imamPhone: '0500000000',
  );

  RequestDraft createRequest({int mosqueId = 0, NewMosqueDraft? newMosque}) {
    return RequestDraft(
      supervisorName: 'مقدم طلب تجريبي',
      supervisorPhone: '0500000000',
      supervisorRole: 'مشرف',
      mosqueId: mosqueId,
      newMosque: newMosque,
      needs: const [
        RequestNeedDraft(
          catalogCategory: 'maintenance_electrical',
          itemKey: 'bulb',
        ),
      ],
    );
  }

  group('NewMosqueDraft Validation', () {
    test('valid mosque passes validation', () {
      expect(validMosque.validate(), isNull);
    });

    test('empty mosque name is rejected', () {
      const mosque = NewMosqueDraft(name: ' ', type: 'مسجد', district: 'طويق');

      expect(mosque.validate(), isNotNull);
    });

    test('invalid mosque type is rejected', () {
      const mosque = NewMosqueDraft(
        name: 'مسجد تجريبي',
        type: 'invalid',
        district: 'طويق',
      );

      expect(mosque.validate(), isNotNull);
    });

    test('empty district is rejected', () {
      const mosque = NewMosqueDraft(
        name: 'مسجد تجريبي',
        type: 'جامع',
        district: '',
      );

      expect(mosque.validate(), isNotNull);
    });

    test('coordinates are optional', () {
      const mosque = NewMosqueDraft(
        name: 'مسجد تجريبي',
        type: 'مسجد',
        district: 'طويق',
      );

      expect(mosque.validate(), isNull);
      expect(mosque.hasCoordinates, isFalse);
      expect(mosque.toApiJson()['mosque_lat'], '');
      expect(mosque.toApiJson()['mosque_lng'], '');
    });

    test('incomplete coordinates are rejected', () {
      const mosque = NewMosqueDraft(
        name: 'مسجد تجريبي',
        type: 'مسجد',
        district: 'طويق',
        latitude: 24.4686,
      );

      expect(mosque.validate(), isNotNull);
    });

    test('out of range coordinates are rejected', () {
      const mosque = NewMosqueDraft(
        name: 'مسجد تجريبي',
        type: 'مسجد',
        district: 'طويق',
        latitude: 100,
        longitude: 46,
      );

      expect(mosque.validate(), isNotNull);
    });

    test('non finite coordinates are rejected', () {
      const mosque = NewMosqueDraft(
        name: 'مسجد تجريبي',
        type: 'مسجد',
        district: 'طويق',
        latitude: double.nan,
        longitude: 46,
      );

      expect(mosque.validate(), isNotNull);
    });

    test('invalid optional phone is rejected', () {
      const mosque = NewMosqueDraft(
        name: 'مسجد تجريبي',
        type: 'مسجد',
        district: 'طويق',
        imamPhone: '12345',
      );

      expect(mosque.validate(), isNotNull);
    });

    test('international Saudi phone is accepted', () {
      const mosque = NewMosqueDraft(
        name: 'مسجد تجريبي',
        type: 'جامع',
        district: 'طويق',
        imamPhone: '+966500000000',
      );

      expect(mosque.validate(), isNull);
    });
  });

  group('RequestDraft Mosque Modes', () {
    test('existing mosque payload remains compatible', () {
      final draft = createRequest(mosqueId: 984);
      final json = draft.toApiJson();

      expect(draft.validate(), isNull);
      expect(json['mosque_mode'], 'existing');
      expect(json['mosque_id'], 984);
      expect(json.containsKey('mosque_name'), isFalse);
    });

    test('new mosque payload includes mosque data', () {
      final draft = createRequest(newMosque: validMosque);
      final json = draft.toApiJson();

      expect(draft.validate(), isNull);
      expect(json['mosque_mode'], 'new');
      expect(json['mosque_name'], validMosque.name);
      expect(json['mosque_type'], validMosque.type);
      expect(json['mosque_district'], validMosque.district);
      expect(json['mosque_lat'], '24.4686');
      expect(json['mosque_lng'], '46.2736');
      expect(json['sheikh_name'], validMosque.imamName);
      expect(json['sheikh_phone'], validMosque.imamPhone);
      expect(json.containsKey('mosque_id'), isFalse);
    });

    test('request without mosque is rejected', () {
      final draft = createRequest();

      expect(draft.validate(), isNotNull);
    });

    test('both mosque modes cannot be selected', () {
      final draft = createRequest(mosqueId: 984, newMosque: validMosque);

      expect(draft.validate(), isNotNull);
    });

    test('withNeeds preserves new mosque after photo update', () {
      final draft = createRequest(newMosque: validMosque);

      final updated = draft.withNeeds([
        draft.needs.first.copyWith(photoId: 123),
      ]);

      expect(updated.newMosque, same(validMosque));
      expect(updated.mosqueMode, 'new');
      expect(updated.needs.first.photoId, 123);
      expect(draft.needs.first.photoId, 0);
      expect(updated.validate(), isNull);
    });

    test('withNeeds preserves existing mosque ID', () {
      final draft = createRequest(mosqueId: 984);

      final updated = draft.withNeeds([
        draft.needs.first.copyWith(photoId: 123),
      ]);

      expect(updated.mosqueId, 984);
      expect(updated.mosqueMode, 'existing');
      expect(updated.newMosque, isNull);
      expect(updated.needs.first.photoId, 123);
    });
  });
}
