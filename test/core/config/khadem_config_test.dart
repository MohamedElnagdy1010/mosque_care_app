import 'package:flutter_test/flutter_test.dart';
import 'package:mosque_care_app/core/config/khadem_config.dart';

void main() {
  const settings = {
    'KHADEM_API_BASE_URL': 'https://api.example.com/wp-json',
    'KHADEM_PRIVACY_POLICY_URL': 'https://example.com/privacy',
    'KHADEM_MAP_TILE_URL': 'https://maps.example.com/{z}/{x}/{y}.png',
    'KHADEM_MAP_ATTRIBUTION': 'Map provider',
    'KHADEM_MAP_ATTRIBUTION_URL': 'https://maps.example.com/attribution',
  };

  test('accepts a complete release configuration without crash reporting', () {
    expect(KhademConfig.validateReleaseSettings(settings), isEmpty);
    expect(
      KhademConfig.parseApiBase(settings['KHADEM_API_BASE_URL']!).toString(),
      'https://api.example.com/wp-json/',
    );
  });

  test('rejects missing configuration and unsecured URLs', () {
    expect(KhademConfig.validateReleaseSettings({}), hasLength(5));
    expect(
      KhademConfig.validateReleaseSettings({
        ...settings,
        'KHADEM_API_BASE_URL': 'https://api.example.com/wp-json?token=abc',
        'KHADEM_PRIVACY_POLICY_URL': 'http://example.com/privacy',
        'KHADEM_MAP_TILE_URL': 'https://maps.example.com/{x}/{y}.png',
        'KHADEM_CRASH_DSN': 'https://example.com/no-project',
      }),
      [
        'KHADEM_API_BASE_URL',
        'KHADEM_PRIVACY_POLICY_URL',
        'KHADEM_MAP_TILE_URL',
        'KHADEM_CRASH_DSN',
      ],
    );
  });
}
