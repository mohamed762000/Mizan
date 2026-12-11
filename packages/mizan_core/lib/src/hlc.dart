/// Hybrid Logical Clock, used to order edits made on different devices.
///
/// Combines wall-clock milliseconds with a counter, so ordering stays
/// correct even when a device clock is behind or two edits share the same
/// millisecond. The string form sorts the same way as [compareTo].
final class Hlc implements Comparable<Hlc> {
  const Hlc(this.millis, this.counter, this.node)
      : assert(counter >= 0 && counter <= maxCounter);

  /// The zero clock for [node].
  const Hlc.zero(this.node)
      : millis = 0,
        counter = 0;

  static const maxCounter = 0xFFFF;

  /// Remote clocks further ahead than this are rejected as invalid.
  static const maxDrift = Duration(minutes: 5);

  final int millis;
  final int counter;

  /// Identifies the device that produced this timestamp.
  final String node;

  /// Parses the output of [toString].
  factory Hlc.parse(String value) {
    final first = value.indexOf('-');
    final second = value.indexOf('-', first + 1);
    if (first < 0 || second < 0) {
      throw FormatException('Invalid HLC', value);
    }
    return Hlc(
      int.parse(value.substring(0, first)),
      int.parse(value.substring(first + 1, second), radix: 16),
      value.substring(second + 1),
    );
  }

  /// The next timestamp for a local event at wall time [nowMillis].
  Hlc send(int nowMillis) {
    if (nowMillis > millis) return Hlc(nowMillis, 0, node);
    return _bump(millis, counter + 1);
  }

  /// Merges a [remote] timestamp received during sync.
  Hlc receive(Hlc remote, int nowMillis) {
    if (remote.millis - nowMillis > maxDrift.inMilliseconds) {
      throw StateError('Remote clock too far ahead: ${remote.millis} vs $nowMillis');
    }
    final maxMillis = [millis, remote.millis, nowMillis].reduce((a, b) => a > b ? a : b);
    if (maxMillis == millis && maxMillis == remote.millis) {
      return _bump(maxMillis, (counter > remote.counter ? counter : remote.counter) + 1);
    }
    if (maxMillis == millis) return _bump(maxMillis, counter + 1);
    if (maxMillis == remote.millis) return _bump(maxMillis, remote.counter + 1);
    return Hlc(maxMillis, 0, node);
  }

  Hlc _bump(int newMillis, int newCounter) {
    if (newCounter > maxCounter) {
      throw StateError('HLC counter overflow');
    }
    return Hlc(newMillis, newCounter, node);
  }

  @override
  int compareTo(Hlc other) {
    final byMillis = millis.compareTo(other.millis);
    if (byMillis != 0) return byMillis;
    final byCounter = counter.compareTo(other.counter);
    if (byCounter != 0) return byCounter;
    return node.compareTo(other.node);
  }

  @override
  bool operator ==(Object other) =>
      other is Hlc && other.millis == millis && other.counter == counter && other.node == node;

  @override
  int get hashCode => Object.hash(millis, counter, node);

  @override
  String toString() =>
      '${millis.toString().padLeft(15, '0')}-${counter.toRadixString(16).padLeft(4, '0')}-$node';
}
