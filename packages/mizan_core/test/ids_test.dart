import 'package:mizan_core/mizan_core.dart';
import 'package:test/test.dart';

void main() {
  test('ids are unique UUIDv7 strings', () {
    final ids = List.generate(1000, (_) => newId());
    expect(ids.toSet().length, ids.length);
    expect(ids.first[14], '7', reason: 'version nibble');
  });
}
