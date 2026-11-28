/// How firmly the phone must be shaken before the torch toggles.
///
/// The presets change only the primary and reversal amplitude gates inside
/// [ShakeThresholds]; every false-positive guard stays shared.
enum ShakeSensitivity {
  low,
  medium,
  high;

  static ShakeSensitivity fromIndex(int? index) {
    if (index == null || index < 0 || index >= values.length) {
      return ShakeSensitivity.medium;
    }
    return values[index];
  }
}