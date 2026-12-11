import 'package:mizan_core/mizan_core.dart';
import 'package:test/test.dart';

void main() {
  test('send moves forward with wall time', () {
    final clock = const Hlc.zero('a').send(1000);
    expect(clock, const Hlc(1000, 0, 'a'));
    expect(clock.send(2000), const Hlc(2000, 0, 'a'));
  });

  test('send increments the counter when wall time stalls or goes back', () {
    const clock = Hlc(5000, 3, 'a');
    expect(clock.send(5000), const Hlc(5000, 4, 'a'));
    expect(clock.send(1000), const Hlc(5000, 4, 'a'));
  });

  test('receive orders after both local and remote clocks', () {
    const local = Hlc(1000, 2, 'a');
    const remote = Hlc(1000, 7, 'b');
    final merged = local.receive(remote, 900);
    expect(merged, const Hlc(1000, 8, 'a'));
    expect(merged.compareTo(local), greaterThan(0));
    expect(merged.compareTo(remote), greaterThan(0));
  });

  test('receive rejects remote clocks far in the future', () {
    const local = Hlc(0, 0, 'a');
    final farFuture = Hlc(Hlc.maxDrift.inMilliseconds + 10, 0, 'b');
    expect(() => local.receive(farFuture, 0), throwsStateError);
  });

  test('string form round-trips and sorts like compareTo', () {
    final clocks = [
      const Hlc(20, 0, 'a'),
      const Hlc(3, 15, 'b'),
      const Hlc(3, 2, 'z'),
      const Hlc(3, 2, 'a'),
    ];
    for (final clock in clocks) {
      expect(Hlc.parse(clock.toString()), clock);
    }
    final byObject = [...clocks]..sort();
    final byString = [...clocks]..sort((x, y) => x.toString().compareTo(y.toString()));
    expect(byString, byObject);
  });
}
