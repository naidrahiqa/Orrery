import 'dart:math';

final Random _secureRandom = Random.secure();

/// Creates an opaque, sortable-enough identifier for local rows.
String newId(String prefix) {
  final int micros = DateTime.now().microsecondsSinceEpoch;
  final String random = List<int>.generate(
    6,
    (_) => _secureRandom.nextInt(256),
  ).map((int b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '$prefix-${micros.toRadixString(36)}-$random';
}
