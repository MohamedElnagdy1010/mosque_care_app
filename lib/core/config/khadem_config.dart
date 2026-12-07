class KhademConfig {
  const KhademConfig._();

  static const _developmentApi =
      'https://wordpress.aait-sa.com/khadm-ele/wp-json/';
  static const _developmentTiles =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const _apiOverride = String.fromEnvironment('KHADEM_API_BASE_URL');
  static const _tilesOverride = String.fromEnvironment('KHADEM_MAP_TILE_URL');
  static const _privacyUrl = String.fromEnvironment(
    'KHADEM_PRIVACY_POLICY_URL',
  );
  static const _providerName = String.fromEnvironment('KHADEM_MAP_ATTRIBUTION');
  static const _providerUrl = String.fromEnvironment(
    'KHADEM_MAP_ATTRIBUTION_URL',
  );

  static const apiBaseUrl = _apiOverride == '' ? _developmentApi : _apiOverride;
  static const mapTileUrl = _tilesOverride == ''
      ? _developmentTiles
      : _tilesOverride;
  static final privacyPolicy = httpsUri(_privacyUrl);

  static final mapAttribution = _providerName.trim();
  static final mapAttributionUrl = httpsUri(_providerUrl);

  static Uri? httpsUri(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.authority.contains('@') ||
        uri.hasFragment) {
      return null;
    }
    return uri;
  }

  static Uri parseApiBase(String value) {
    final uri = httpsUri(value);
    if (uri == null || uri.hasQuery) {
      throw ArgumentError('KHADEM_API_BASE_URL must be a HTTPS base URL.');
    }
    return uri.path.endsWith('/') ? uri : Uri.parse('$uri/');
  }

  static bool _validTileTemplate(String value) =>
      const ['{x}', '{y}', '{z}'].every(value.contains) &&
      httpsUri(value.replaceAll(RegExp(r'\{[xyz]\}'), '1')) != null;

  static List<String> get invalidReleaseSettings => validateReleaseSettings({
    'KHADEM_API_BASE_URL': _apiOverride,
    'KHADEM_PRIVACY_POLICY_URL': _privacyUrl,
    'KHADEM_MAP_TILE_URL': _tilesOverride,
    'KHADEM_MAP_ATTRIBUTION': _providerName,
    'KHADEM_MAP_ATTRIBUTION_URL': _providerUrl,
    'KHADEM_CRASH_DSN': const String.fromEnvironment('KHADEM_CRASH_DSN'),
  });

  static List<String> validateReleaseSettings(Map<String, String> values) {
    final api = httpsUri(values['KHADEM_API_BASE_URL'] ?? '');
    final dsn = values['KHADEM_CRASH_DSN'] ?? '';
    return [
      if (api == null || api.hasQuery) 'KHADEM_API_BASE_URL',
      if (httpsUri(values['KHADEM_PRIVACY_POLICY_URL'] ?? '') == null)
        'KHADEM_PRIVACY_POLICY_URL',
      if (!_validTileTemplate(values['KHADEM_MAP_TILE_URL'] ?? ''))
        'KHADEM_MAP_TILE_URL',
      if ((values['KHADEM_MAP_ATTRIBUTION'] ?? '').trim().isEmpty)
        'KHADEM_MAP_ATTRIBUTION',
      if (httpsUri(values['KHADEM_MAP_ATTRIBUTION_URL'] ?? '') == null)
        'KHADEM_MAP_ATTRIBUTION_URL',
      if (dsn.isNotEmpty && !isValidCrashDsn(dsn)) 'KHADEM_CRASH_DSN',
    ];
  }

  static bool isValidCrashDsn(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        uri.pathSegments.isEmpty) {
      return false;
    }
    final projectId = int.tryParse(uri.pathSegments.last);
    return projectId != null && projectId > 0;
  }
}
