import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The domain layer is plain Dart: it can be read, tested and reused without
/// Flutter, a database or a platform channel.
void main() {
  test('domain code imports nothing from Flutter, storage or platform', () {
    final allowed = RegExp(
      "^import '(dart:(core|math|async|collection)|package:(collection|meta)/|package:habits/domain/)",
    );
    final offenders = <String>[];
    for (final file in Directory('lib/domain').listSync(recursive: true).whereType<File>()) {
      for (final line in file.readAsLinesSync().where((l) => l.startsWith('import '))) {
        if (!allowed.hasMatch(line)) offenders.add('${file.path}: $line');
      }
    }
    expect(offenders, isEmpty);
  });
}
