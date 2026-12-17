import 'dart:convert';
import 'dart:io';

import 'package:mosque_care_app/core/config/khadem_config.dart';

void main(List<String> arguments) {
  if (arguments.length != 1) {
    stderr.writeln('Usage: dart tool/check_release_config.dart <config.json>');
    exitCode = 64;
    return;
  }

  final Object? decoded;
  try {
    decoded = jsonDecode(File(arguments.single).readAsStringSync());
  } on FormatException {
    stderr.writeln('Release config must contain valid JSON.');
    exitCode = 65;
    return;
  } on FileSystemException {
    stderr.writeln('Could not read the release config file.');
    exitCode = 66;
    return;
  }

  if (decoded is! Map<String, dynamic> ||
      decoded.values.any((value) => value is! String)) {
    stderr.writeln('Release config must be a JSON object with string values.');
    exitCode = 65;
    return;
  }

  final invalid = KhademConfig.validateReleaseSettings(
    decoded.cast<String, String>(),
  );
  if (invalid.isNotEmpty) {
    stderr.writeln('Missing or invalid release fields: ${invalid.join(', ')}.');
    exitCode = 65;
    return;
  }

  stdout.writeln('Release configuration format is valid.');
}
