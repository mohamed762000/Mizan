import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// A new time-ordered UUIDv7. Safe to create offline on many devices at once
/// without collisions, and sorts by creation time.
String newId() => _uuid.v7();
