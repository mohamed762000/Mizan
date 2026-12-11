/// 4-point spacing scale used everywhere instead of ad hoc numbers.
abstract final class Space {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

abstract final class Radii {
  static const card = 20.0;
  static const control = 14.0;
}

/// Width from which layouts switch to the tablet arrangement.
const double kTabletBreakpoint = 840;
