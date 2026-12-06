import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mosque_care_app/core/storage/token_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TokenStorage storage;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});

    storage = TokenStorage();
  });

  group('TokenStorage', () {
    test('saves and reads token', () async {
      await storage.saveToken('test-token');

      expect(await storage.readToken(), 'test-token');
    });

    test('deletes current token', () async {
      await storage.saveToken('test-token');

      await storage.deleteToken();

      expect(await storage.readToken(), isNull);
    });

    test('rejects empty token', () async {
      await expectLater(storage.saveToken('   '), throwsArgumentError);
    });

    test('invalidates matching token', () async {
      await storage.saveToken('old-token');

      var notifications = 0;

      final result = await storage.invalidateIfMatches(
        'old-token',
        onInvalidated: () {
          notifications++;
        },
      );

      expect(result, isTrue);
      expect(notifications, 1);
      expect(await storage.readToken(), isNull);
    });

    test('old request cannot delete new token', () async {
      await storage.saveToken('new-token');

      var notifications = 0;

      final result = await storage.invalidateIfMatches(
        'old-token',
        onInvalidated: () {
          notifications++;
        },
      );

      expect(result, isFalse);
      expect(notifications, 0);

      expect(await storage.readToken(), 'new-token');
    });

    test('concurrent failures invalidate only once', () async {
      await storage.saveToken('test-token');

      var notifications = 0;

      final results = await Future.wait(
        List.generate(
          5,
          (_) => storage.invalidateIfMatches(
            'test-token',
            onInvalidated: () {
              notifications++;
            },
          ),
        ),
      );

      expect(results.where((value) => value).length, 1);

      expect(notifications, 1);

      expect(await storage.readToken(), isNull);
    });

    test('new login works after invalidation', () async {
      await storage.saveToken('old-token');

      await storage.invalidateIfMatches('old-token', onInvalidated: () {});

      await storage.saveToken('new-token');

      expect(await storage.readToken(), 'new-token');
    });
  });
}
